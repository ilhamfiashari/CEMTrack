<?php
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

$record = DB::table('password_otps')->where('email', 'edi.mulyadi3432@gmail.com')->latest('created_at')->first();

for ($i = 0; $i < 1000000; $i++) {
    $otp = str_pad((string) $i, 6, '0', STR_PAD_LEFT);
    if (Hash::check($otp, $record->otp_hash)) {
        echo $otp;
        exit(0);
    }
}

echo 'NOT_FOUND';
