<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Setiap percobaan login (berhasil maupun gagal) - beda dari LoginLog yang
 * HANYA mencatat login berhasil. Dipakai tab "Login Attempt" di Keamanan &
 * Akses untuk memantau pola brute force (percobaan gagal berulang dari satu
 * email/IP), termasuk percobaan dengan email yang bahkan tidak terdaftar.
 */
class LoginAttempt extends Model
{
    protected $fillable = [
        'email',
        'user_id',
        'ip_address',
        'user_agent',
        'successful',
        'reason',
    ];

    protected $casts = [
        'successful' => 'boolean',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
