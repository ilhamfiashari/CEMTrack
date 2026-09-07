<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

// Password Reset Routes
//
// Sama seperti route auth di routes/api.php, ketiganya diberi throttle
// per-IP. Tokennya memang tidak bisa ditebak (Crypt::decrypt memakai
// APP_KEY), tapi tanpa batas ini setiap percobaan tetap memaksa server
// melakukan dekripsi dan query - permukaan penyalahgunaan yang gratis.
// Argumen ketiga adalah prefiks kunci pembatas: tanpa itu ketiga route
// berbagi satu penghitung yang sama (lihat catatan panjang di
// routes/api.php).
Route::get('/password/reset/{token}', [\App\Http\Controllers\Api\AuthController::class, 'showResetForm'])
    ->middleware('throttle:10,1,password-reset-form')
    ->name('password.reset');
Route::post('/password/update', [\App\Http\Controllers\Api\AuthController::class, 'resetPassword'])
    ->middleware('throttle:5,1,password-update')
    ->name('password.update');

// Email Verification Route - dibuka dari link di email verifikasi
Route::get('/verify-email/{token}', [\App\Http\Controllers\Api\AuthController::class, 'verifyEmail'])
    ->middleware('throttle:10,1,verify-email')
    ->name('verification.verify');
