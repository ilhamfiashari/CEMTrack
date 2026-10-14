<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Cache;

/**
 * Kebijakan keamanan yang bisa diubah superadmin lewat tab "Kebijakan
 * Keamanan". Mengikuti pola "tambah baris baru + baca yang terbaru" yang
 * sudah dipakai About/PrivacyPolicy (bukan update-in-place) - lihat
 * AboutController::store()/index() sebagai referensi pola yang sama persis.
 */
class SecurityPolicy extends Model
{
    private const CACHE_KEY = 'security-policy:current';

    protected $fillable = [
        'min_password_length',
        'max_login_attempts',
        'login_lockout_minutes',
        'session_idle_timeout_minutes',
        'require_2fa_for_admin',
        'created_by',
    ];

    protected $casts = [
        'require_2fa_for_admin' => 'boolean',
    ];

    private const DEFAULTS = [
        'min_password_length' => 8,
        'max_login_attempts' => 10,
        'login_lockout_minutes' => 15,
        'session_idle_timeout_minutes' => null,
        'require_2fa_for_admin' => false,
    ];

    /**
     * Baris kebijakan yang sedang berlaku, atau default bawaan (SAMA PERSIS
     * dengan AuthController::MAX_LOGIN_ATTEMPTS_PER_ACCOUNT=10/
     * LOGIN_LOCK_SECONDS=900 yang sebelumnya hardcoded) kalau belum pernah
     * diatur sama sekali - supaya perilaku login TIDAK berubah pada
     * instalasi yang belum menyentuh kebijakan ini.
     *
     * Di-cache singkat karena dipanggil dari
     * AppServiceProvider::enforceTokenIdleTimeout() pada SETIAP request
     * terautentikasi - tanpa cache ini jadi satu query ekstra per request.
     *
     * Yang di-cache SENGAJA array atribut polos, BUKAN instance model itu
     * sendiri - meng-cache model Eloquent langsung lewat driver cache
     * 'database' pernah gagal di-unserialize (TypeError "__PHP_Incomplete_
     * Class") karena metadata kelasnya tidak selalu siap saat proses lain
     * membaca cache itu. Array atribut polos aman di-serialize/unserialize
     * dan baris di bawah selalu membentuk instance BARU dari situ.
     */
    public static function current(): self
    {
        $attributes = Cache::remember(self::CACHE_KEY, now()->addMinutes(5), function () {
            $latest = static::query()->latest()->first();

            return $latest?->only(array_keys(self::DEFAULTS)) ?? self::DEFAULTS;
        });

        return new static($attributes);
    }

    public static function forgetCache(): void
    {
        Cache::forget(self::CACHE_KEY);
    }

    protected static function booted(): void
    {
        static::created(fn () => self::forgetCache());
    }
}
