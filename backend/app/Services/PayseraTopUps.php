<?php

namespace App\Services;

use App\Contracts\WalletCredit;
use App\Models\WalletTopUp;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class PayseraTopUps
{
    /** Languages of the Paysera payment page that the app also has. */
    private const LANGUAGES = ['en', 'ru', 'es', 'de', 'fr'];

    public function __construct(
        private PayseraClient $paysera,
        private WalletCredit $wallet,
    ) {}

    /** @return array{0: WalletTopUp, 1: string} the top-up and its payment page */
    public function start(string $userId, ?string $email, int $amount, string $language): array
    {
        $topUp = WalletTopUp::create([
            'user_id' => $userId,
            'amount' => $amount,
            'currency' => config('paysera.currency'),
            'status' => 'pending',
            'is_test' => config('paysera.test_mode'),
        ]);

        $orderId = $this->paysera->createOrder([
            'redirect_urls' => [
                'success_url' => route('paysera.return'),
                'failure_url' => route('paysera.return', ['failed' => 1]),
                'callback_url' => route('paysera.webhook'),
            ],
            'purchase' => [
                'reference' => $topUp->id,
                'amount' => $amount,
                'currency' => $topUp->currency,
            ],
        ], $topUp->id);

        // Saved before the link exists, so a payment can always be matched.
        $topUp->update(['paysera_order_id' => $orderId]);

        $url = $this->paysera->createPaymentLink([
            'order_id' => $orderId,
            'name' => 'Wallet top-up',
            'lifetime' => 3600,
            'experience' => [
                'language' => in_array($language, self::LANGUAGES, true) ? $language : 'en',
            ],
            'purchase' => ['amount' => $amount],
            ...($email ? ['payer_information' => ['email' => $email]] : []),
        ]);

        return [$topUp, $url];
    }

    /**
     * Reads the order from Paysera and, if it is paid, credits the wallet.
     * Safe to call many times: a top-up is credited once.
     */
    public function sync(WalletTopUp $topUp): WalletTopUp
    {
        if ($topUp->status === 'paid' || ! $topUp->paysera_order_id) {
            return $topUp;
        }

        $order = $this->paysera->order($topUp->paysera_order_id);

        return match ($order['status'] ?? null) {
            'paid' => $this->markPaid($topUp, $order),
            'canceled', 'cancelled' => tap($topUp)->update(['status' => 'cancelled']),
            default => $topUp,
        };
    }

    private function markPaid(WalletTopUp $topUp, array $order): WalletTopUp
    {
        if (
            ($order['reference'] ?? null) !== $topUp->id
            || ($order['amount'] ?? null) !== $topUp->amount
            || ($order['currency'] ?? null) !== $topUp->currency
        ) {
            throw new RuntimeException("Paysera order does not match top-up {$topUp->id}.");
        }

        return DB::transaction(function () use ($topUp) {
            // The webhook and the app can get here at the same moment.
            $locked = WalletTopUp::whereKey($topUp->id)->lockForUpdate()->firstOrFail();
            if ($locked->status !== 'paid') {
                $locked->update(['status' => 'paid', 'paid_at' => now()]);
                $this->wallet->credit($locked);
            }

            return $locked;
        });
    }
}
