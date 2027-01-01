# Paysera wallet top-ups: instructions for the backend developer

Add this code to the Laravel project behind `https://esim.codovision.tech`.
The Flutter app already calls these endpoints; no app change is needed.

**What it does**

1. The app asks the server for a top-up.
2. The server creates a Paysera order and payment link and returns the link.
3. The user picks a payment method and pays on Paysera's page.
4. Paysera calls the webhook. The server reads the order from Paysera and, if it
   is paid, adds the money to the wallet **once**.

The app never adds the money itself.

## Files

| File | Purpose |
|---|---|
| `routes/paysera.php` | The 4 routes |
| `config/paysera.php` | Settings, limits, test mode |
| `app/Providers/PayseraServiceProvider.php` | Loads the routes, connects the wallet |
| `app/Http/Controllers/WalletTopUpController.php` | Endpoints and webhook |
| `app/Services/PayseraTopUps.php` | Starts top-ups, confirms and credits them |
| `app/Services/PayseraClient.php` | Paysera API calls |
| `app/Contracts/WalletCredit.php` | Interface to your wallet code |
| `app/Models/WalletTopUp.php` + migration | Table `wallet_top_ups` |
| `env.example` | Lines for `.env` |

## Step 1. Copy the files

Copy `app/`, `config/`, `database/` and `routes/` into the Laravel project,
keeping the folders. All files are new, so nothing should be overwritten.

## Step 2. Register the provider and set the login check

`bootstrap/providers.php` (Laravel 10 or older: `providers` in `config/app.php`):

```php
App\Providers\PayseraServiceProvider::class,
```

In `config/paysera.php`, set `user_middleware` to the middleware that the
existing `GET /api/user/wallet` route uses. `auth:sanctum` is a guess.

## Step 3. Connect your wallet (required)

Create `app/Services/AppWalletCredit.php`. This is an **example**: replace the
table and column names with yours, or call your existing wallet service.

```php
<?php

namespace App\Services;

use App\Contracts\WalletCredit;
use App\Models\WalletTopUp;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class AppWalletCredit implements WalletCredit
{
    public function credit(WalletTopUp $topUp): void
    {
        $amount = $topUp->amount / 100; // 1000 -> 10.00

        $updated = DB::table('wallets')
            ->where('user_id', $topUp->user_id)
            ->increment('balance', $amount);
        if ($updated !== 1) {
            throw new RuntimeException("No wallet for user {$topUp->user_id}.");
        }

        DB::table('wallet_transactions')->insert([
            'user_id' => $topUp->user_id,
            'transaction_id' => 'topup-'.$topUp->id,
            'type' => 'credit',
            'category' => 'top_up',
            'description' => 'Wallet top-up',
            'amount' => $amount,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
```

Then uncomment the `bind` line in `PayseraServiceProvider`. It already runs in a
database transaction and once per top-up. Throw an exception if it fails.
The wallet tables must use the same database connection as `wallet_top_ups`.

## Step 4. Settings

Add the lines from `env.example` to `.env`. Copy the Client ID exactly: it
really does start with `platfrom-`. Keep the secret on the server only.

```
php artisan migrate
php artisan optimize:clear
```

`APP_URL` must be the public HTTPS address, because Paysera calls
`https://esim.codovision.tech/api/webhooks/paysera`. The address is sent with
each order. If a firewall or Cloudflare is in front, let this path through.

## Step 5. Test

1. In Paysera: Checkout → your project → ⋮ → **Enable Test Mode**.
2. Put your app login email in `PAYSERA_TESTERS`.
3. In the app: Balance → **+** → amount → **Continue to payment**.
4. Pay with the payment simulator, or a test card from the
   [Paysera test mode page](https://developers.paysera.com/guides/checkout-modern/getting-started/test-mode).

Check that:

- [ ] a successful payment adds the exact amount, with one transaction
- [ ] a refused payment (cardholder name `DECLINED`) adds nothing
- [ ] an account that is not in `PAYSERA_TESTERS` gets "Card payments will be available soon."
- [ ] re-sending the webhook from the Paysera portal does not add money again

## Step 6. Before going live

- [ ] **Close the free-money hole.** If `POST /api/user/wallet` accepts
      `direction: credit` from app users, anyone logged in can add balance
      without paying. Refuse it:

      ```php
      abort_if($request->input('direction') === 'credit', 403);
      ```

      Two older app features still use it and will stop working: eSIM checkout
      without enough balance (it takes no real payment today) and the $1
      referral bonus (the server should add that bonus itself).
- [ ] Turn off Test Mode in Paysera **and** set `PAYSERA_TEST_MODE=false`, together.
- [ ] Refunds and chargebacks are not taken back from the wallet. Handle them by hand.

## API used by the app

Both need the user's `Authorization: Bearer <token>`.

**`POST /api/user/wallet/top-ups`**: body `{"amount": "10.00", "language": "en"}`

```json
{"success": true, "message": "OK", "errors": {},
 "data": {"id": "<uuid>", "status": "pending", "payment_url": "https://..."}}
```

**`GET /api/user/wallet/top-ups/{id}`**: the same shape, with `payment_url: null`.
`status` is `pending`, `paid` or `cancelled`. The app asks every 3 seconds.

Errors: `401` not logged in, `404` not this user's top-up, `422` amount outside
$1–$500, `502` Paysera refused or did not answer, `503` not configured or not a tester.

## Problems

| Problem | Cause |
|---|---|
| 500, "Target [App\Contracts\WalletCredit] is not instantiable" | Step 3 is not done |
| 503 | Client ID or secret missing, or the email is not in `PAYSERA_TESTERS` |
| 502 | See `storage/logs/laravel.log`: usually wrong keys or USD not enabled in the Paysera project |
| Paid, but still pending | The credit code failed. See the log; it is tried again while the app is open and by Paysera's retries |
