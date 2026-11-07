<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Routing\Route as LaravelRoute;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

/**
 * Inventaris keamanan SELURUH route (CWE-306 Missing Authentication,
 * CWE-862/284 Missing Authorization, CWE-770 Missing Throttling). Route baru
 * yang lupa dipasangi auth/admin/throttle akan membuat test ini gagal.
 */
class RouteSecurityInventoryTest extends TestCase
{
    use RefreshDatabase;

    /** Route yang SENGAJA terbuka tanpa login (alur autentikasi, aset publik, health check). */
    private const PUBLIC_ROUTES = [
        'GET /',
        'GET up',
        'GET sanctum/csrf-cookie',
        'GET api/media/{directory}/{filename}',
        'GET api/maintenance/status',
        'GET api/ambient-weather',
        // Diblokir saat maintenance; dirutekan dari nginx /storage/downloads/cemtrack.apk.
        'GET api/downloads/cemtrack.apk',
        'POST api/login',
        'POST api/register',
        'POST api/google/redirect',
        'POST api/forgot-password',
        'POST api/verify-otp',
        'POST api/reset-password-otp',
        'POST api/resend-verification',
        'POST api/mfa/email/resend',
        'POST api/mfa/email/verify',
        'POST api/mfa/totp/verify',
        // Dilindungi grant MFA sekali pakai dari langkah login pertama dan
        // throttle sendiri, sama seperti endpoint verifikasi OTP/TOTP.
        'POST api/mfa/recovery/verify',
        'POST api/passkeys/login/options',
        'POST api/passkeys/login/verify',
        // Diunduh lewat navigasi browser (tab baru), tidak bisa membawa
        // header Authorization - diproteksi token sekali-pakai berumur 2
        // menit sendiri, bukan Sanctum. Lihat
        // AdminBackupController::downloadToken()/downloadWithToken().
        'GET api/backups/{id}/download',
        'GET verify-email/{token}',
        'GET password/reset/{token}',
        'POST password/update',
        // Route bawaan disk lokal Laravel (butuh URL bertanda tangan).
        'GET storage/{path}',
        'PUT storage/{path}',
    ];

    /** @return array<int, array{0: string, 1: LaravelRoute}> */
    private function routes(): array
    {
        $out = [];
        foreach (Route::getRoutes() as $route) {
            foreach ($route->methods() as $method) {
                if (in_array($method, ['HEAD', 'OPTIONS'], true)) {
                    continue;
                }
                $out[] = [$method.' '.ltrim($route->uri(), '/'), $route];
            }
        }

        return $out;
    }

    private function middlewareNames(LaravelRoute $route): string
    {
        return implode(',', $route->gatherMiddleware());
    }

    public function test_setiap_route_non_publik_memakai_autentikasi_sanctum(): void
    {
        $missing = [];
        foreach ($this->routes() as [$label, $route]) {
            if (in_array($label, self::PUBLIC_ROUTES, true) || $label === 'GET ') {
                continue;
            }
            if (! str_contains($this->middlewareNames($route), 'auth:sanctum')) {
                $missing[] = $label;
            }
        }

        $this->assertSame([], $missing, "Route tanpa auth:sanctum yang tidak ada di daftar publik:\n".implode("\n", $missing));
    }

    public function test_daftar_route_publik_tidak_mengandung_route_yang_sudah_tidak_ada(): void
    {
        $existing = array_map(fn ($r) => $r[0], $this->routes());
        $stale = array_values(array_filter(self::PUBLIC_ROUTES, fn ($l) => ! in_array($l === 'GET /' ? 'GET ' : $l, $existing, true)));

        $this->assertSame([], $stale, "Entri daftar publik yang sudah tidak ada:\n".implode("\n", $stale));
    }

    public function test_route_publik_yang_menerima_input_selalu_dibatasi_throttle(): void
    {
        $unthrottled = [];
        foreach ($this->routes() as [$label, $route]) {
            if (! in_array($label, self::PUBLIC_ROUTES, true)) {
                continue;
            }
            // Health check, cookie CSRF, dan halaman statis tidak menerima kredensial.
            if (in_array($label, ['GET /', 'GET up', 'GET sanctum/csrf-cookie', 'GET storage/{path}', 'PUT storage/{path}'], true)) {
                continue;
            }
            if (! str_contains($this->middlewareNames($route), 'throttle')) {
                $unthrottled[] = $label;
            }
        }

        $this->assertSame([], $unthrottled, "Route publik tanpa throttle:\n".implode("\n", $unthrottled));
    }

    public function test_seluruh_route_admin_menolak_user_biasa_dan_pengunjung(): void
    {
        $adminRoutes = [];
        foreach ($this->routes() as [$label, $route]) {
            if (! str_starts_with(ltrim($route->uri(), '/'), 'api/admin/')) {
                continue;
            }
            $adminRoutes[] = [
                $label,
                strtolower(explode(' ', $label)[0]),
                '/'.preg_replace('/\{[^}]+\}/', '1', ltrim($route->uri(), '/')),
            ];
        }
        $this->assertNotEmpty($adminRoutes);

        $unprotected = [];

        // Fase 1: pengunjung. (Dipisah dari fase 2 karena actingAs() bertahan
        // di aplikasi selama satu test dan akan membuat "pengunjung" terautentikasi.)
        foreach ($adminRoutes as [$label, $method, $uri]) {
            $status = $this->json($method, $uri)->status();
            if ($status !== 401) {
                $unprotected[] = "$label sebagai pengunjung -> $status";
            }
        }

        // Fase 2: user biasa.
        $user = User::factory()->create(['role' => 'user']);
        $this->actingAs($user, 'sanctum');
        foreach ($adminRoutes as [$label, $method, $uri]) {
            $status = $this->json($method, $uri)->status();
            if ($status !== 403) {
                $unprotected[] = "$label sebagai user biasa -> $status";
            }
        }

        $this->assertSame([], $unprotected, "Route admin yang tidak terlindungi:\n".implode("\n", $unprotected));
    }

    public function test_route_yang_mengubah_data_admin_dibatasi_khusus_superadmin_bila_menyangkut_peran(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $target = User::factory()->create(['role' => 'user']);

        // Hanya superadmin yang boleh mengubah peran; admin biasa ditolak.
        $this->actingAs($admin, 'sanctum')
            ->patchJson('/api/admin/users/'.$target->id.'/role', ['role' => 'admin'])
            ->assertForbidden();
        $this->assertSame('user', $target->fresh()->role);
    }
}
