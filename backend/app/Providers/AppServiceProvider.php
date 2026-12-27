<?php

namespace App\Providers;

use App\Models\SecurityPolicy;
use App\Models\User;
use Illuminate\Pagination\Paginator;
use Illuminate\Support\ServiceProvider;
use Laravel\Sanctum\Sanctum;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        $this->enforceTokenIdleTimeout();

        // `?page=` dari klien tidak boleh membuat offset (page-1)*per_page meluap
        // menjadi float di query builder (500). Berlaku untuk semua paginate().
        Paginator::currentPageResolver(function (string $pageName = 'page'): int {
            $page = filter_var(request()->input($pageName), FILTER_VALIDATE_INT);

            return $page !== false && $page >= 1 ? min($page, 1000000) : 1;
        });
    }

    /**
     * Cabut token yang sudah menganggur melebihi sanctum.idle_timeout.
     *
     * Callback ini dipanggil Sanctum di dalam Guard::isValidAccessToken(),
     * yaitu SEBELUM Guard memperbarui last_used_at menjadi sekarang - jadi
     * nilai last_used_at yang terbaca di sini masih menunjukkan kapan token
     * dipakai TERAKHIR KALI, bukan detik ini. Itulah yang membuat idle
     * timeout bisa dihitung tanpa kolom tambahan.
     *
     * Bedanya dengan config 'expiration' (umur absolut sejak token dibuat):
     * yang ini me-logout perangkat yang DITINGGALKAN, sementara pengguna
     * yang masih aktif tidak pernah terputus karena setiap request menggeser
     * last_used_at. Selama pengukuran emisi berjalan aplikasi mengirim
     * heartbeat berkala (POST /api/session/heartbeat) supaya perjalanan
     * panjang tanpa interaksi layar pun tidak ikut ter-logout.
     *
     * Token yang kedaluwarsa langsung DIHAPUS, bukan sekadar ditolak,
     * supaya kredensial yang bocor tidak menumpuk di database dan tidak
     * bisa dipakai lagi seandainya batas waktunya diubah nanti.
     */
    private function enforceTokenIdleTimeout(): void
    {
        Sanctum::authenticateAccessTokensUsing(function ($accessToken, bool $isValid) {
            if (! $isValid) {
                return false;
            }

            // Akun yang dinonaktifkan admin kehilangan aksesnya saat itu juga,
            // bukan baru ketika tokennya kedaluwarsa (CWE-613/CWE-863).
            $owner = $accessToken->tokenable;
            if ($owner instanceof User && ! $owner->is_active) {
                $accessToken->delete();

                return false;
            }

            // Kebijakan dari tab "Kebijakan Keamanan" (SecurityPolicy, hasil
            // ::current() sudah di-cache 5 menit) menang atas config statis
            // kalau superadmin pernah mengaturnya - config tetap jadi
            // fallback untuk instalasi yang belum pernah menyentuh
            // kebijakan ini sama sekali.
            $idleTimeout = (int) (SecurityPolicy::current()->session_idle_timeout_minutes
                ?? config('sanctum.idle_timeout', 0));

            if ($idleTimeout <= 0) {
                return true;
            }

            // Token yang belum pernah dipakai dinilai dari waktu terbitnya.
            $lastActivity = $accessToken->last_used_at ?? $accessToken->created_at;

            if ($lastActivity && $lastActivity->lt(now()->subMinutes($idleTimeout))) {
                $accessToken->delete();

                return false;
            }

            return true;
        });
    }
}
