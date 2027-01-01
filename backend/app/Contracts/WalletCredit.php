<?php

namespace App\Contracts;

use App\Models\WalletTopUp;

/** Connects Paysera top-ups to the existing wallet code. */
interface WalletCredit
{
    /**
     * Add $topUp->amount (minor units: 1000 = $10.00) to the wallet of
     * $topUp->user_id and record the transaction.
     *
     * Runs once per top-up, inside a database transaction. Throw on failure.
     */
    public function credit(WalletTopUp $topUp): void;
}
