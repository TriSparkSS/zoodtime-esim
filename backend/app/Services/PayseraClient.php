<?php

namespace App\Services;

use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/** Paysera Checkout Modern API. Test Mode uses the same address. */
class PayseraClient
{
    private const URL = 'https://api.paysera.com';

    public function createOrder(array $order, string $idempotencyKey): string
    {
        return $this->api()
            ->withHeaders(['Idempotency-Key' => $idempotencyKey])
            ->post('/merchant-order/integration/v1/orders', $order)
            ->throw()
            ->json('order_id');
    }

    /** @return string address of the page where the user pays */
    public function createPaymentLink(array $link): string
    {
        return $this->api()
            ->post('/checkout-payment-link/integration/v1/payment-links', $link)
            ->throw()
            ->json('payment_URL');
    }

    public function order(string $id): array
    {
        return $this->api()
            ->get("/merchant-order/integration/v1/orders/{$id}")
            ->throw()
            ->json();
    }

    private function api(): PendingRequest
    {
        return Http::baseUrl(self::URL)
            ->withToken($this->token())
            ->acceptJson()
            ->connectTimeout(3)
            ->timeout(8);
    }

    private function token(): string
    {
        if ($token = Cache::get('paysera.token')) {
            return $token;
        }

        $response = Http::asForm()
            ->connectTimeout(3)
            ->timeout(8)
            ->post(self::URL.'/auth/realms/Paysera/protocol/openid-connect/token', [
                'grant_type' => 'client_credentials',
                'client_id' => config('paysera.client_id'),
                'client_secret' => config('paysera.client_secret'),
            ])
            ->throw();

        $token = $response->json('access_token');
        $seconds = (int) $response->json('expires_in', 300) - 60;
        if ($seconds > 0) {
            Cache::put('paysera.token', $token, $seconds);
        }

        return $token;
    }
}
