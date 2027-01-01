<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

class WalletTopUp extends Model
{
    use HasUuids;

    protected $guarded = [];

    protected $casts = [
        'amount' => 'integer',
        'is_test' => 'boolean',
        'paid_at' => 'datetime',
    ];
}
