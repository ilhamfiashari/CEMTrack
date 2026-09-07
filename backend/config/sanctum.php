<?php

use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\ValidateCsrfToken;
use Laravel\Sanctum\Http\Middleware\AuthenticateSession;
use Laravel\Sanctum\Sanctum;

return [

    /*
    |--------------------------------------------------------------------------
    | Stateful Domains
    |--------------------------------------------------------------------------
    |
    | Requests from the following domains / hosts will receive stateful API
    | authentication cookies. Typically, these should include your local
    | and production domains which access your API via a frontend SPA.
    |
    */

    'stateful' => explode(',', env('SANCTUM_STATEFUL_DOMAINS', sprintf(
        '%s%s',
        'localhost,localhost:3000,127.0.0.1,127.0.0.1:8000,::1',
        Sanctum::currentApplicationUrlWithPort(),
        // Sanctum::currentRequestHost(),
    ))),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Guards
    |--------------------------------------------------------------------------
    |
    | This array contains the authentication guards that will be checked when
    | Sanctum is trying to authenticate a request. If none of these guards
    | are able to authenticate the request, Sanctum will use the bearer
    | token that's present on an incoming request for authentication.
    |
    */

    'guard' => ['web'],

    /*
    |--------------------------------------------------------------------------
    | Expiration Minutes
    |--------------------------------------------------------------------------
    |
    | This value controls the number of minutes until an issued token will be
    | considered expired. This will override any values set in the token's
    | "expires_at" attribute, but first-party sessions are not affected.
    |
    */

    // Batas ATAS umur token (absolut, sejak diterbitkan) - jaring pengaman
    // supaya token yang bocor tidak berlaku selamanya sekalipun terus
    // dipakai. Batas yang lebih ketat dan lebih sering terasa adalah idle
    // timeout 2 jam di bawah ('idle_timeout'), yang menghitung dari
    // AKTIVITAS TERAKHIR, bukan dari waktu penerbitan.
    'expiration' => (int) env('SANCTUM_EXPIRATION_MINUTES', 60 * 24 * 30),

    /*
    |--------------------------------------------------------------------------
    | Idle Timeout
    |--------------------------------------------------------------------------
    |
    | Berapa menit token boleh MENGANGGUR (tidak dipakai request apa pun)
    | sebelum otomatis dicabut. Berbeda dengan 'expiration' di atas yang
    | menghitung sejak token dibuat, ini menghitung sejak last_used_at -
    | jadi pengguna yang aktif tidak pernah tiba-tiba ter-logout, sementara
    | perangkat yang ditinggal (atau dicuri) kehilangan akses setelah 2 jam.
    |
    | Diterapkan lewat Sanctum::authenticateAccessTokensUsing() di
    | AppServiceProvider. Selama pengukuran emisi berjalan, aplikasi
    | mengirim heartbeat berkala (lihat route 'session/heartbeat') supaya
    | sesi tidak pernah putus di tengah perjalanan walau layar HP mati dan
    | tidak ada request lain.
    |
    */

    'idle_timeout' => (int) env('SANCTUM_IDLE_TIMEOUT_MINUTES', 120),

    /*
    |--------------------------------------------------------------------------
    | Token Prefix
    |--------------------------------------------------------------------------
    |
    | Sanctum can prefix new tokens in order to take advantage of numerous
    | security scanning initiatives maintained by open source platforms
    | that notify developers if they commit tokens into repositories.
    |
    | See: https://docs.github.com/en/code-security/secret-scanning/about-secret-scanning
    |
    */

    'token_prefix' => env('SANCTUM_TOKEN_PREFIX', ''),

    /*
    |--------------------------------------------------------------------------
    | Sanctum Middleware
    |--------------------------------------------------------------------------
    |
    | When authenticating your first-party SPA with Sanctum you may need to
    | customize some of the middleware Sanctum uses while processing the
    | request. You may change the middleware listed below as required.
    |
    */

    'middleware' => [
        'authenticate_session' => AuthenticateSession::class,
        'encrypt_cookies' => EncryptCookies::class,
        'validate_csrf_token' => ValidateCsrfToken::class,
    ],

];
