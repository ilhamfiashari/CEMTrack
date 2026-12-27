<?php

namespace App\Http\Middleware;

use App\Models\MaintenanceSetting;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Selama mode maintenance aktif, semua permintaan API ditolak (503) kecuali
 * dari admin/superadmin yang terautentikasi. Peran dibaca dari token Sanctum
 * di server - bukan dari header atau parameter yang bisa dipalsukan klien.
 */
class EnforceMaintenance
{
    /**
     * Jalur yang tetap terbuka: status publik, alur login (admin harus bisa
     * masuk; pengguna biasa dihentikan di AuthController::completeLogin
     * SEBELUM token diterbitkan), pemulihan password, dan logout.
     */
    private const EXEMPT = [
        'GET api/maintenance/status',
        'GET api/ambient-weather',
        'POST api/login',
        'POST api/google/redirect',
        'POST api/mfa/email/resend',
        'POST api/mfa/email/verify',
        'POST api/mfa/totp/verify',
        'POST api/mfa/recovery/verify',
        'POST api/passkeys/login/options',
        'POST api/passkeys/login/verify',
        'POST api/forgot-password',
        'POST api/verify-otp',
        'POST api/reset-password-otp',
        'POST api/logout',
    ];

    public function handle(Request $request, Closure $next): Response
    {
        if (! MaintenanceSetting::isActive()) {
            return $next($request);
        }

        if (in_array($request->method().' '.$request->path(), self::EXEMPT, true)) {
            return $next($request);
        }

        $user = $request->user('sanctum');
        if ($user !== null && in_array($user->role, ['admin', 'superadmin'], true)) {
            return $next($request);
        }

        // Token ada tetapi tidak valid/kedaluwarsa: biarkan auth:sanctum
        // menjawab 401 agar aplikasi mengarahkan ke login, bukan layar
        // maintenance yang menyesatkan.
        if ($user === null && $request->bearerToken() !== null) {
            return $next($request);
        }

        return MaintenanceSetting::blockedResponse();
    }
}
