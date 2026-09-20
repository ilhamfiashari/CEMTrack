<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\View;
use Symfony\Component\HttpFoundation\Response;

/**
 * Header keamanan untuk SEMUA respons Laravel (CWE-79 XSS, CWE-200 kebocoran
 * informasi, clickjacking). Berlaku juga untuk respons error karena
 * pengecualian dirender menjadi respons di dalam pipeline middleware.
 *
 * - API (JSON/gambar): tidak pernah dirender sebagai halaman, jadi CSP-nya
 *   `default-src 'none'`; data pengguna tidak boleh disimpan cache
 *   (`no-store`). Foto publik (/api/media) tetap boleh di-cache.
 * - Halaman HTML (reset password, hasil verifikasi email): CSP berbasis
 *   nonce, sehingga hanya skrip inline milik aplikasi yang boleh jalan.
 */
class SecurityHeaders
{
    public function handle(Request $request, Closure $next): Response
    {
        $nonce = base64_encode(random_bytes(16));
        View::share('cspNonce', $nonce);

        /** @var Response $response */
        $response = $next($request);

        // Versi PHP tidak perlu diumumkan ke klien (fingerprinting).
        header_remove('X-Powered-By');
        $response->headers->remove('X-Powered-By');

        $headers = $response->headers;
        $headers->set('X-Content-Type-Options', 'nosniff');
        $headers->set('Referrer-Policy', 'strict-origin-when-cross-origin');
        $headers->set('Permissions-Policy', 'camera=(), microphone=(), payment=(), usb=(), interest-cohort=()');

        if ($request->is('api/*')) {
            $headers->set('Content-Security-Policy', "default-src 'none'; frame-ancestors 'none'");
            if (! $request->is('api/media/*')) {
                $headers->set('Cache-Control', 'no-store');
                $headers->set('Pragma', 'no-cache');
            }
        } else {
            $headers->set('Content-Security-Policy', implode('; ', [
                "default-src 'none'",
                "script-src 'nonce-{$nonce}'",
                "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com",
                "font-src https://fonts.gstatic.com",
                "img-src 'self' data: https:",
                "form-action 'self'",
                "base-uri 'none'",
                "frame-ancestors 'none'",
            ]));
            $headers->set('X-Frame-Options', 'DENY');
        }

        return $response;
    }
}
