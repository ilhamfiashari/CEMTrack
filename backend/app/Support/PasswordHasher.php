<?php

namespace App\Support;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * `Hash::check()` biasa TERIKAT ke driver AKTIF (lihat config/hashing.php,
 * `HASH_DRIVER`) - kalau hash yang tersimpan dibuat pakai algoritma LAIN
 * (mis. bcrypt lama, dari sebelum driver diganti ke argon2id), Laravel
 * melempar RuntimeException ("This password does not use the Argon2id
 * algorithm") alih-alih mengembalikan false seperti password salah biasa.
 *
 * Helper ini mendeteksi algoritma hash yang SUNGGUH tersimpan lebih dulu
 * (dari prefix-nya sendiri, lewat `password_get_info()`) dan memverifikasi
 * pakai driver yang benar-benar cocok - supaya pengguna dengan hash lama
 * tetap bisa login seperti biasa, sampai hash-nya ditulis ulang pakai
 * driver aktif (lihat AuthController::login(), satu-satunya tempat yang
 * benar-benar MENULIS ulang hash - di sini murni membaca/verifikasi).
 */
class PasswordHasher
{
    private const DRIVER_BY_ALGO = [
        'bcrypt' => 'bcrypt',
        'argon2i' => 'argon',
        'argon2id' => 'argon2id',
    ];

    public static function check(string $plain, ?string $hash): bool
    {
        if (! $hash) {
            return false;
        }

        $algo = Hash::info($hash)['algoName'] ?? null;
        $driver = $algo ? (self::DRIVER_BY_ALGO[$algo] ?? null) : null;

        if (! $driver) {
            return false;
        }

        return Hash::driver($driver)->check($plain, $hash);
    }

    /**
     * Kerja hashing tiruan untuk login yang tidak punya hash pembanding.
     * Selalu false; gunanya hanya menyamakan waktu jawaban.
     */
    public static function burn(string $plain): bool
    {
        $dummy = Cache::rememberForever(
            'auth:dummy-hash:'.config('hashing.driver'),
            fn (): string => Hash::make(Str::random(40)),
        );
        self::check($plain, $dummy);

        return false;
    }
}
