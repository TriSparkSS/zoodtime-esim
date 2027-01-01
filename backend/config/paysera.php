<?php

return [
    'client_id' => env('PAYSERA_CLIENT_ID'),
    'client_secret' => env('PAYSERA_CLIENT_SECRET'),

    // Use the same middleware as the existing GET /api/user/wallet route.
    'user_middleware' => ['api', 'auth:sanctum'],

    'currency' => 'USD',
    'min_amount' => 100,   // minor units: $1.00
    'max_amount' => 50000, // minor units: $500.00

    // Must match the Test Mode switch of the Paysera project. While it is on,
    // only the testers below can top up: test payments are free, and anyone
    // could otherwise add balance with a published test card number.
    'test_mode' => (bool) env('PAYSERA_TEST_MODE', true),
    'testers' => array_values(array_filter(array_map(
        fn ($email) => strtolower(trim($email)),
        explode(',', (string) env('PAYSERA_TESTERS', '')),
    ))),
];
