<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Services\ActivityLogService;
use App\Services\LoginActivityLocationService;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * "Riwayat Aktivitas" di Pengaturan (Admin & User - lihat
 * admin_settings_widget.dart / settings_widget.dart di Flutter). Beda dari
 * AuthController::myLoginLogs() (yang HANYA mencatat login, dipakai kartu
 * "Aktivitas Akun" di Profil): endpoint ini mencakup seluruh jenis aktivitas
 * yang ditulis lewat ActivityLogService - login tetap termasuk di sini juga,
 * supaya "Riwayat Aktivitas" tidak kehilangan event login/logout.
 */
class ActivityLogController extends Controller
{
    public function __construct(
        private readonly LoginActivityLocationService $locations,
    ) {}

    public function index(Request $request)
    {
        $user = $request->user();
        $perPage = Pagination::perPage($request);

        $type = trim((string) $request->query('type', ''));
        $device = trim((string) $request->query('device', ''));
        $q = trim((string) $request->query('q', ''));
        $days = $request->query('days');

        $query = ActivityLog::where('user_id', $user->id)
            ->orderByDesc('created_at');

        if ($type !== '' && $type !== 'all') {
            $query->where('type', $type);
        }

        if ($device !== '' && $device !== 'all') {
            $query->where('user_agent', 'like', '%'.$device.'%');
        }

        if ($q !== '') {
            $query->where('description', 'like', '%'.$q.'%');
        }

        if (is_numeric($days) && (int) $days > 0) {
            $query->where('created_at', '>=', now()->subDays((int) $days));
        }

        $paginated = $query->paginate($perPage);

        // Cache lookup lokasi per alamat IP UNIK dalam satu request - sama
        // seperti AuthController::myLoginLogs(), supaya satu halaman riwayat
        // biasanya cuma memanggil layanan geolocation eksternal sekali.
        $locationCache = [];

        $data = collect($paginated->items())->values()->map(function (ActivityLog $log) use (&$locationCache) {
            $ip = $log->ip_address;
            if ($ip !== null && !array_key_exists($ip, $locationCache)) {
                $locationCache[$ip] = $this->locationFor($log);
            }

            return [
                'id' => $log->id,
                'type' => $log->type,
                'description' => $log->description,
                'status' => $log->status,
                'ip_address' => $ip,
                'user_agent' => $log->user_agent,
                'location' => $ip !== null ? $locationCache[$ip] : $log->location,
                'metadata' => $log->metadata,
                'created_at' => $log->created_at,
            ];
        });

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }

    /** Resolve sekali, lalu simpan supaya pembacaan berikutnya konsisten. */
    private function locationFor(ActivityLog $log): ?string
    {
        if ($log->location !== null) {
            return $log->location;
        }

        $location = $this->locations->resolve($log->ip_address);
        if ($location !== null) {
            $log->forceFill(['location' => $location])->save();
        }

        return $location;
    }

    /**
     * Catat aktivitas yang hanya diketahui di sisi klien - preferensi lokal
     * (tema/bahasa/satuan/notifikasi) belum disinkron ke server, dan ekspor
     * PDF/XLSX dibuat langsung di perangkat tanpa endpoint "download"
     * tersendiri. Jenis aktivitas DIBATASI ke
     * ActivityLog::CLIENT_REPORTABLE_TYPES: jenis sensitif (login,
     * password_change, dst) wajib ditulis lewat ActivityLogService langsung
     * dari controller terkait di server, tidak boleh lewat endpoint ini.
     */
    public function store(Request $request, ActivityLogService $activityLogs)
    {
        $validator = Validator::make($request->all(), [
            'type' => 'required|string|in:'.implode(',', ActivityLog::CLIENT_REPORTABLE_TYPES),
            'description' => 'required|string|max:255',
            'status' => 'nullable|string|in:success,failed',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $log = $activityLogs->record(
            $request->user(),
            $request->string('type')->toString(),
            $request->string('description')->toString(),
            $request,
            $request->string('status')->toString() ?: 'success',
        );

        return response()->json([
            'message' => 'Aktivitas dicatat.',
            'id' => $log->id,
        ], 201);
    }
}
