<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

// Password Reset Routes
Route::get('/password/reset/{token}', [\App\Http\Controllers\Api\AuthController::class, 'showResetForm'])->name('password.reset');
Route::post('/password/update', [\App\Http\Controllers\Api\AuthController::class, 'resetPassword'])->name('password.update');

// Email Verification Route - dibuka dari link di email verifikasi
Route::get('/verify-email/{token}', [\App\Http\Controllers\Api\AuthController::class, 'verifyEmail'])->name('verification.verify');
