<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

class PayseraServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // TODO (README step 3): write this class, then uncomment the line.
        // Until then top-ups cannot start, so nobody can pay without being credited.
        // $this->app->bind(\App\Contracts\WalletCredit::class, \App\Services\AppWalletCredit::class);
    }

    public function boot(): void
    {
        $this->loadRoutesFrom(base_path('routes/paysera.php'));
    }
}
