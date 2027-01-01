<?php

use App\Http\Controllers\WalletTopUpController;
use Illuminate\Support\Facades\Route;

// Called by the app. Same login check as the existing /api/user/wallet route.
Route::prefix('api/user/wallet/top-ups')
    ->middleware(config('paysera.user_middleware'))
    ->group(function () {
        Route::post('/', [WalletTopUpController::class, 'store'])->middleware('throttle:10,1');
        Route::get('{id}', [WalletTopUpController::class, 'show'])->whereUuid('id');
    });

// Called by Paysera. No login: the request signature is checked instead.
Route::post('api/webhooks/paysera', [WalletTopUpController::class, 'webhook'])
    ->name('paysera.webhook');

// Opened in the user's browser after the payment.
Route::get('wallet/top-up/finished', [WalletTopUpController::class, 'finished'])
    ->name('paysera.return');
