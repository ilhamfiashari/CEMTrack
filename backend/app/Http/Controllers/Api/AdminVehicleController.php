<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use App\Models\ActivityLog;
use App\Models\UploadEndpointSetting;
use App\Models\Vehicle;
use App\Services\ActivityLogService;
use App\Support\PhotoUpload;

class AdminVehicleController extends Controller
{
    public function __construct(
        private readonly ActivityLogService $activityLogs,
    ) {}

    /**
     * Daftar kolom yang boleh dipakai untuk sorting di manajemen kendaraan,
     * beserta label tampilan (notasi kimia yang benar untuk nama gas).
     */
    private const SORTABLE_FIELDS = [
        'distance'       => ['label' => 'Jarak Tempuh', 'path' => 'metrics.distance_km'],
        'total_emission' => ['label' => 'Total Emisi', 'path' => 'metrics.total_emission_kg'],
        'fuel_type'      => ['label' => 'Bensin / Solar', 'path' => 'fuel_type'],
        'co2'            => ['label' => 'CO₂', 'path' => 'metrics.co2_kg'],
        'ch4'            => ['label' => 'CH₄', 'path' => 'metrics.ch4_kg'],
        'n2o'            => ['label' => 'N₂O', 'path' => 'metrics.n2o_kg'],
    ];

    /**
     * Role pemilik kendaraan yang boleh dilihat/disentuh oleh pemanggil.
     *
     * Aturannya SAMA PERSIS dengan endpoint admin lain (lihat
     * AdminController::users()/userTrips() dan
     * ChemTrackingController::adminShowDetail()): superadmin boleh atas
     * kendaraan milik 'user' & 'admin', admin biasa hanya milik 'user'.
     * Kendaraan milik superadmin tidak pernah muncul atau bisa diubah dari
     * manajemen kendaraan oleh siapa pun.
     *
     * @return array<int, string>
     */
    private function visibleOwnerRoles(Request $request): array
    {
        return $request->user()->role === 'superadmin'
            ? ['user', 'admin']
            : ['user'];
    }

    /**
     * Pastikan pemanggil berhak atas kendaraan ini. Mengembalikan response
     * error kalau tidak, atau null kalau boleh lanjut.
     *
     * Sebelum ini seluruh endpoint detail/ubah/hapus kendaraan hanya
     * memakai Vehicle::find($id) tanpa memeriksa siapa pemiliknya, sehingga
     * admin biasa bisa membaca riwayat GPS, menonaktifkan, bahkan menghapus
     * kendaraan milik superadmin hanya dengan menebak ID-nya.
     */
    private function denyIfOwnerNotVisible(Request $request, Vehicle $vehicle): ?\Illuminate\Http\JsonResponse
    {
        $ownerRole = $vehicle->user?->role;

        if (! in_array($ownerRole, $this->visibleOwnerRoles($request), true)) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki akses ke kendaraan ini.',
            ], 403);
        }

        return null;
    }

    /**
     * Mengambil daftar kendaraan dengan filter nama/plat dan status
     */
    public function getVehicles(Request $request)
    {
        return $this->generateVehicleResponse($request);
    }

    function getVehicle(Request $request, $id)
    {
        $vehicle = Vehicle::with('user')->find($id);

        if (!$vehicle) {
            return response()->json([
                'success' => false,
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($denied = $this->denyIfOwnerNotVisible($request, $vehicle)) {
            return $denied;
        }

        return response()->json([
            'success' => true,
            'message' => 'Berhasil mengambil data',
            'data' => $vehicle
        ]);
    }

    function updateVehicle(Request $request, Vehicle $vehicle)
    {
        if ($denied = $this->denyIfOwnerNotVisible($request, $vehicle)) {
            return $denied;
        }

        $validator = Validator::make($request->all(), [
            'vehicle_name' => 'required|string|max:255',
            'photo' => PhotoUpload::rulesForEndpoint(UploadEndpointSetting::KEY_VEHICLE_PHOTO_ADMIN),
            'fuel_type' => 'required|in:Bensin,Solar',
            'year' => 'required|integer|min:1900|max:' . (date('Y') + 1),
            'engine_capacity' => 'required|integer|min:1|max:100000',
            'fuel_consumption' => 'nullable|integer|min:0|max:100000',
            'fuel_variant' => 'nullable|string|max:50',
            'status' => 'required|in:aktif,tidak aktif',
            'plate_number' => 'required|string|max:20',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $data = $request->only([
            'vehicle_name',
            'fuel_type',
            'year',
            'engine_capacity',
            'fuel_consumption',
            'fuel_variant',
            'status',
            'plate_number',
        ]);

        if ($request->hasFile('photo')) {
            $data['photo'] = PhotoUpload::store($request->file('photo'), 'vehicles');
        }

        $vehicle->update($data);

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_VEHICLE_UPDATE,
            'Memperbarui data kendaraan '.$vehicle->plate_number,
            $request,
        );

        return response()->json([
            'message' => 'Vehicle updated successfully.',
            'data' => $vehicle->fresh(),
        ]);    
    }

    /**
     * Memperbarui status kendaraan (Aktif / Nonaktif)
     */
    public function updateVehicleStatus(Request $request, $id)
    {
        $request->validate([
            'is_active' => 'required|boolean'
        ]);

        $vehicle = Vehicle::with('user')->find($id);

        if (!$vehicle) {
            return response()->json([
                'success' => false,
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($denied = $this->denyIfOwnerNotVisible($request, $vehicle)) {
            return $denied;
        }

        // Memastikan status tersimpan dalam huruf kecil sesuai default migration ('aktif' / 'nonaktif')
        if($request->is_active) {
            $vehicle->status = strtolower('aktif');
        } else {
            $vehicle->status = strtolower('nonaktif');
        }

        $vehicle->save();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_VEHICLE_UPDATE,
            'Mengubah status kendaraan '.$vehicle->plate_number.' menjadi '.$vehicle->status,
            $request,
        );

        // Mengembalikan response list terbaru
        return $this->generateVehicleResponse($request);
    }

    /**
     * Riwayat perjalanan (per-trip) satu kendaraan, dipakai untuk detail
     * emisi yang muncul saat baris kendaraan di-expand pada halaman admin.
     */
    public function getVehicleTrips(Request $request, $id)
    {
        $vehicle = Vehicle::with('user')->find($id);

        if (!$vehicle) {
            return response()->json([
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($denied = $this->denyIfOwnerNotVisible($request, $vehicle)) {
            return $denied;
        }

        $trackings = $vehicle->chemTrackings()
            ->latest('created_at')
            ->limit(200)
            ->get();

        $data = $trackings->map(function ($t) {
            return [
                'id' => $t->id,
                'date' => optional($t->created_at)->toDateString(),
                'start_location_name' => $t->start_location_name,
                'end_location_name' => $t->end_location_name,
                'distance_km' => round($t->distance, 1),
                'co2_g' => round($t->co2, 2),
                'ch4_g' => round($t->ch4, 2),
                'n2o_g' => round($t->n2o, 2),
            ];
        });

        return response()->json([
            'data' => $data,
        ]);
    }

    /**
     * Menghapus kendaraan
     */
    public function deleteVehicle(Request $request, $id)
    {
        $vehicle = Vehicle::with('user')->find($id);

        if (!$vehicle) {
            return response()->json([
                'success' => false,
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($denied = $this->denyIfOwnerNotVisible($request, $vehicle)) {
            return $denied;
        }

        $plateNumber = $vehicle->plate_number;
        $vehicle->delete();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_VEHICLE_DELETE,
            'Menghapus data kendaraan (plat '.$plateNumber.')',
            $request,
        );

        // Mengembalikan response list terbaru setelah data dihapus
        return $this->generateVehicleResponse($request);
    }

    /**
     * Private helper untuk memproses query dan format response
     * Digunakan ulang agar format response selalu konsisten
     */
    private function generateVehicleResponse(Request $request)
    {
        $queryStr = $request->query('q');
        $status = $request->query('status');
        $statusFilter = is_string($status) ? strtolower($status) : null;

        // Semua angka & baris di halaman ini dibatasi ke kendaraan milik
        // role yang boleh dilihat pemanggil (lihat visibleOwnerRoles) -
        // kendaraan superadmin tidak pernah ikut, sama seperti akun
        // superadmin yang tidak pernah muncul di Manajemen User.
        $visibleRoles = $this->visibleOwnerRoles($request);
        $visibleScope = fn ($query) => $query->whereHas(
            'user',
            fn ($q) => $q->whereIn('role', $visibleRoles)
        );

        // Summary card selalu dihitung dari keseluruhan data kendaraan yang
        // terlihat, supaya tidak berubah-ubah mengikuti filter status/
        // pencarian yang sedang aktif pada daftar di bawahnya. COUNT
        // langsung di database (bukan Vehicle::all() lalu dihitung di PHP) -
        // tidak perlu menarik seluruh baris & kolom kendaraan cuma untuk
        // dua angka ringkasan.
        $totalVehicles = $visibleScope(Vehicle::query())->count();
        // "Aktif" hanya untuk status persis 'aktif'; selain itu (termasuk
        // variasi string lama seperti 'nonaktif' / 'tidak aktif') dianggap
        // non-aktif, karena beberapa alur penulisan status vehicle memakai
        // string yang berbeda-beda untuk kondisi non-aktif.
        $activeVehicles = $visibleScope(Vehicle::where('status', 'aktif'))->count();
        $inactiveVehicles = $totalVehicles - $activeVehicles;

        // Mengambil data kendaraan beserta relasi user (pemilik) - metrik
        // dari chem_trackings dihitung terpisah lewat satu query GROUP BY
        // (lihat aggregateVehicleStatsByVehicleId), bukan eager-load
        // seluruh baris trip tiap kendaraan lalu dijumlah di PHP.
        $query = $visibleScope(Vehicle::with('user'));

        // Filter Pencarian (Nama Kendaraan atau Plat Nomor)
        if (is_string($queryStr) && !empty($queryStr)) {
            $query->where(function ($q) use ($queryStr) {
                $q->where('vehicle_name', 'LIKE', "%{$queryStr}%");
            });
        }

        // Filter Status
        // Mengabaikan filter jika valuenya kosong atau "Semua Status" dari mobile
        if (!empty($statusFilter) && $statusFilter !== 'semua status') {
            if ($statusFilter === 'aktif') {
                $query->where('status', 'aktif');
            } else {
                // Cocokkan semua variasi string non-aktif ('nonaktif',
                // 'tidak aktif', dsb) dengan menganggap "bukan aktif" =
                // non-aktif, bukan exact-match ke satu string tertentu.
                $query->where('status', '!=', 'aktif');
            }
        }

        $vehicles = $query->get();

        // Emisi/jarak/jumlah trip per kendaraan lewat satu query GROUP BY -
        // lihat catatan di atas query().
        $statsByVehicleId = \App\Models\ChemTracking::whereIn('vehicle_id', $vehicles->pluck('id'))
            ->selectRaw(
                'vehicle_id, SUM(co2) as total_co2, SUM(ch4) as total_ch4, ' .
                'SUM(n2o) as total_n2o, SUM(distance) as total_distance, COUNT(*) as trip_count'
            )
            ->groupBy('vehicle_id')
            ->get()
            ->keyBy('vehicle_id');

        // Mapping Data untuk List Item
        $data = $vehicles->map(function ($v) use ($statsByVehicleId) {
            $stats = $statsByVehicleId->get($v->id);

            // Kalkulasi dari tabel chem_trackings
            $totalCo2 = $stats->total_co2 ?? 0.0;
            $totalCh4 = $stats->total_ch4 ?? 0.0;
            $totalN2o = $stats->total_n2o ?? 0.0;
            $totalDistance = $stats->total_distance ?? 0.0;
            $tripCount = $stats->trip_count ?? 0;

            // Kalkulasi Tambahan
            $totalEmission = $totalCo2 + $totalCh4 + $totalN2o;
            $avgCo2 = $totalDistance > 0 ? ($totalCo2 / $totalDistance) : 0; // Rata-rata CO2 per Km

            return [
                'id' => $v->id,
                'plate_number' => $v->plate_number ?? '-',
                'vehicle_name' => $v->vehicle_name,
                'owner_name' => $v->user ? $v->user->name : 'Tidak Diketahui',
                'status' => $v->status,
                'photo' => $v->photo,
                'fuel_type' => $v->fuel_type,
                'created_at' => $v->created_at?->toIso8601String(),
                'metrics' => [
                    'co2_kg' => round($totalCo2, 2),
                    'ch4_kg' => round($totalCh4, 2),
                    'n2o_kg' => round($totalN2o, 2),
                    'distance_km' => round($totalDistance, 2),
                    'trip_count' => $tripCount,
                    'total_emission_kg' => round($totalEmission, 2), // <- Data baru
                    'avg_co2_kg' => round($avgCo2, 2),               // <- Data baru
                ]
            ];
        });

        // Hitung Total Jarak Keseluruhan untuk Summary Card
        // (dihitung sebelum sorting, supaya tidak terpengaruh urutan data)
        $totalDistanceKm = $data->sum('metrics.distance_km');

        // Filter Sorting (jarak tempuh, total emisi, bensin/solar, CO2, CH4, N2O)
        $sortKey = $request->query('sort_by');
        $sortBy = is_string($sortKey) && isset(self::SORTABLE_FIELDS[$sortKey]) ? $sortKey : null;
        $order = $request->query('sort_order');
        $sortOrder = is_string($order) && strtolower($order) === 'asc' ? 'asc' : 'desc';

        if ($sortBy !== null) {
            $path = self::SORTABLE_FIELDS[$sortBy]['path'];
            $data = $sortOrder === 'asc'
                ? $data->sortBy($path)
                : $data->sortByDesc($path);
        }

        return response()->json([
            'summary' => [
                'total_vehicles' => $totalVehicles,
                'active_vehicles' => $activeVehicles,
                'inactive_vehicles' => $inactiveVehicles,
                'total_distance_km' => round($totalDistanceKm, 0), // Dibulatkan tanpa desimal sesuai desain
            ],
            'sort' => [
                'applied' => $sortBy,
                'order' => $sortOrder,
                'options' => collect(self::SORTABLE_FIELDS)->map(function ($field, $key) {
                    return ['key' => $key, 'label' => $field['label']];
                })->values(),
            ],
            'data' => $data->values() // values() untuk memastikan array json yang dikembalikan reset index
        ]);
    }
}
