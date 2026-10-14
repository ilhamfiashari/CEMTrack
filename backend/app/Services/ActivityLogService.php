<?php

namespace App\Services;

use App\Models\ActivityLog;
use App\Models\User;
use Illuminate\Http\Request;

/**
 * Satu titik tulis untuk "Riwayat Aktivitas" (lihat ActivityLogController
 * untuk sisi baca) - dipanggil dari setiap aksi akun yang berarti dicatat:
 * login/logout, ubah password, ubah MFA, ubah profil, kelola kendaraan, dan
 * aksi admin terhadap pengguna lain (dicatat sebagai aktivitas milik ADMIN
 * yang melakukannya, bukan milik target, karena ini riwayat "apa yang saya
 * lakukan", sama seperti login_logs yang sudah ada).
 *
 * Lokasi IP sengaja TIDAK diresolve di sini (lihat
 * LoginActivityLocationService - pemanggilan ipapi.co bisa butuh waktu).
 * Pola yang sama dengan LoginLog dipakai: simpan initialLocation() yang
 * murah saat menulis, baru resolve() penuh saat baris ini dibaca lewat
 * ActivityLogController::index().
 */
class ActivityLogService
{
    public function __construct(
        private readonly LoginActivityLocationService $locations,
    ) {}

    public function record(
        User $user,
        string $type,
        string $description,
        ?Request $request = null,
        string $status = 'success',
        ?array $metadata = null,
    ): ActivityLog {
        $ip = $request?->ip();

        return ActivityLog::create([
            'user_id' => $user->id,
            'type' => $type,
            'description' => $description,
            'status' => $status,
            'ip_address' => $ip,
            'user_agent' => $request?->userAgent(),
            'location' => $this->locations->initialLocation($ip),
            'metadata' => $metadata,
        ]);
    }
}
