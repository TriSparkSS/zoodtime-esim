<?php

namespace App\Http\Controllers;

use App\Models\WalletTopUp;
use App\Services\PayseraTopUps;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Cache;
use Throwable;

class WalletTopUpController extends Controller
{
    public function __construct(private PayseraTopUps $topUps) {}

    /** App: start a top-up. */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();
        if (! $this->available($user->email)) {
            return $this->fail('Card payments will be available soon.', 503);
        }

        $data = $request->validate([
            'amount' => [
                'required',
                'decimal:0,2',
                'min:'.config('paysera.min_amount') / 100,
                'max:'.config('paysera.max_amount') / 100,
                'numeric',
            ],
            'language' => ['nullable', 'string', 'max:5'],
        ]);

        try {
            [$topUp, $url] = $this->topUps->start(
                (string) $user->getAuthIdentifier(),
                $user->email,
                (int) round($data['amount'] * 100),
                $data['language'] ?? 'en',
            );
        } catch (Throwable $e) {
            report($e);

            return $this->fail('Payment could not be started. Please try again.', 502);
        }

        return $this->ok($topUp, $url);
    }

    /** App: is it paid yet? */
    public function show(Request $request, string $id): JsonResponse
    {
        $topUp = WalletTopUp::where('user_id', (string) $request->user()->getAuthIdentifier())
            ->findOrFail($id);

        // Asks Paysera too, in case the webhook is late. At most every 5 seconds.
        if ($topUp->status === 'pending' && Cache::add("paysera.sync.{$topUp->id}", 1, 5)) {
            try {
                $topUp = $this->topUps->sync($topUp);
            } catch (Throwable $e) {
                report($e);
            }
        }

        return $this->ok($topUp);
    }

    /** Paysera: something changed on an order. */
    public function webhook(Request $request): Response
    {
        $secret = (string) config('paysera.client_secret');
        if ($secret === '') {
            return response('Not configured', 503);
        }

        $expected = hash_hmac('sha256', $request->getContent(), $secret);
        if (! hash_equals($expected, (string) $request->header('X-Paysera-Signature'))) {
            return response('Invalid signature', 401);
        }

        $orderId = $request->json('order.paysera_order_id');
        $topUp = is_string($orderId)
            ? WalletTopUp::where('paysera_order_id', $orderId)->first()
            : null;

        // An exception here returns 500, and Paysera sends the webhook again.
        if ($topUp) {
            $this->topUps->sync($topUp);
        }

        return response('OK');
    }

    /** Browser: shown after the payment. It proves nothing about the payment. */
    public function finished(Request $request): Response
    {
        $title = $request->boolean('failed') ? 'Payment not completed' : 'Thank you';

        return response(<<<HTML
            <!doctype html>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <title>{$title}</title>
            <body style="font-family:system-ui;text-align:center;padding:20vh 24px">
            <h1>{$title}</h1>
            <p>Close this page to go back to the app.</p>
            HTML);
    }

    private function available(?string $email): bool
    {
        if (! config('paysera.client_id') || ! config('paysera.client_secret')) {
            return false;
        }

        return ! config('paysera.test_mode')
            || in_array(strtolower((string) $email), config('paysera.testers'), true);
    }

    private function ok(WalletTopUp $topUp, ?string $url = null): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => 'OK',
            'data' => [
                'id' => $topUp->id,
                'status' => $topUp->status,
                'payment_url' => $url,
            ],
            'errors' => (object) [],
        ]);
    }

    private function fail(string $message, int $status): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $message,
            'data' => null,
            'errors' => (object) [],
        ], $status);
    }
}
