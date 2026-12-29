<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\ChemTracking;
use App\Models\Vehicle;
use App\Services\ActivityLogService;
use App\Services\GeocodingService;
use App\Services\TripPlausibilityService;
use Carbon\Carbon;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class ChemTrackingController extends Controller
{
    const TREND_VEHICLES_LIMIT = 3;

    // Batas jumlah "tiang" trend saat pengguna memakai filter kalender
    // custom (start_date & end_date) di dailyRecap() - tanpa batas ini,
    // rentang panjang dengan granularitas halus (mis. harian selama
    // setahun) bisa menghasilkan ratusan tiang yang membanjiri chart.
    const TREND_MAX_CUSTOM_RANGE_BUCKETS = 12;

    public function __construct(private GeocodingService $geocodingService)
    {
    }

    public function store(
        Request $request,
        TripPlausibilityService $plausibility,
        ActivityLogService $activityLogs,
    ) {
        $validator = Validator::make($request->all(), [
            'vehicle_id' => 'bail|required|integer|exists:vehicles,id',
            'distance' => 'required|numeric|min:0|max:100000',
            'duration' => 'required|string|max:20', // HH:MM:SS
            'start_time' => 'nullable|date',
            'end_time' => 'nullable|date|after_or_equal:start_time',
            'avg_speed' => 'nullable|numeric|min:0|max:300',
            'max_speed' => 'nullable|numeric|min:0|max:300',
            'co2' => 'required|numeric|min:0|max:100000',
            'ch4' => 'required|numeric|min:0|max:100000',
            'n2o' => 'required|numeric|min:0|max:100000',
            'traffic_condition' => 'required|string|max:50',
            'start_lat' => 'nullable|numeric|between:-90,90',
            'start_lng' => 'nullable|numeric|between:-180,180',
            'end_lat' => 'nullable|numeric|between:-90,90',
            'end_lng' => 'nullable|numeric|between:-180,180',
            // Nama lokasi hasil geocoder bawaan perangkat - dipakai sebagai
            // cadangan kalau reverse geocoding di sisi server gagal (lihat
            // pemakaiannya di bawah). Dibatasi panjangnya karena masuk ke
            // kolom string biasa.
            'start_location_name' => 'nullable|string|max:255',
            'end_location_name' => 'nullable|string|max:255',
            // Jejak GPS penuh sepanjang trip - dibatasi 2000 titik (lebih
            // dari cukup untuk trip berjam-jam dengan sampel tiap
            // beberapa detik) supaya payload-nya tidak bisa disalahgunakan
            // jadi arbitrarily besar.
            'route_points' => 'nullable|array|max:2000',
            'route_points.*.lat' => 'required_with:route_points|numeric|between:-90,90',
            'route_points.*.lng' => 'required_with:route_points|numeric|between:-180,180',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $vehicle = Vehicle::where('id', $request->vehicle_id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (! $vehicle) {
            return response()->json(['message' => 'Vehicle not found for this user.'], 404);
        }

        // Hanya field yang lolos validasi. `$request->all()` ikut membawa kolom
        // yang fillable tetapi bukan milik klien, mis. read_at (CWE-915).
        $data = $validator->validated();

        if (! $plausibility->isPlausible($data)) {
            $this->recordImplausibleTrip($request, $activityLogs, $data);

            return response()->json([
                'message' => 'Perjalanan tidak disimpan: jarak dan waktunya tidak mungkin ditempuh kendaraan. Pastikan GPS palsu tidak aktif.',
            ], 422);
        }

        // Nama titik lokasi diturunkan dari lat/lng lewat reverse geocoding,
        // bukan dikirim langsung oleh mobile, supaya penamaannya konsisten.
        // Titik awal & akhir di-geocode SEKALIGUS (concurrent, lihat
        // reverseGeocodeMany) alih-alih satu per satu - sebelumnya dua
        // panggilan berurutan ke Nominatim (masing-masing bisa sampai 5
        // detik) membuat penyimpanan trip terasa lama.
        $pointsToGeocode = [];
        if ($request->filled('start_lat') && $request->filled('start_lng')) {
            $pointsToGeocode['start_location_name'] = [
                'lat' => (float) $request->start_lat,
                'lng' => (float) $request->start_lng,
            ];
        }
        if ($request->filled('end_lat') && $request->filled('end_lng')) {
            $pointsToGeocode['end_location_name'] = [
                'lat' => (float) $request->end_lat,
                'lng' => (float) $request->end_lng,
            ];
        }

        if (! empty($pointsToGeocode)) {
            $names = $this->geocodingService->reverseGeocodeMany(array_values($pointsToGeocode));
            foreach (array_keys($pointsToGeocode) as $index => $field) {
                // Hasil geocoding dipakai hanya kalau benar-benar ada isinya.
                // Kalau Nominatim gagal/timeout, nama hasil geocoder BAWAAN
                // PERANGKAT yang dikirim aplikasi dipertahankan - sebelumnya
                // baris ini menimpanya dengan null, sehingga perjalanan bisa
                // tersimpan tanpa nama lokasi sama sekali meski aplikasi
                // sebenarnya sudah tahu namanya.
                $name = $names[$index] ?? null;
                if (is_string($name) && trim($name) !== '') {
                    $data[$field] = trim($name);
                }
            }
        }

        // Jaring pengaman terakhir: kalau SEMUA jalur penamaan gagal (geocoder
        // perangkat tidak dapat apa-apa DAN Nominatim sedang down/timeout),
        // koordinatnya sendiri yang dipakai sebagai nama lokasi. Titiknya
        // memang selalu tersimpan di kolom lat/lng, tapi tanpa baris ini
        // kolom nama tampil melompong di riwayat & notifikasi seolah lokasi
        // tidak terekam sama sekali.
        foreach ($pointsToGeocode as $field => $coord) {
            $existing = $data[$field] ?? null;
            if (! is_string($existing) || trim($existing) === '') {
                $data[$field] = sprintf('%.5f, %.5f', $coord['lat'], $coord['lng']);
            }
        }

        $tracking = $request->user()->chemTrackings()->create($data);

        return response()->json([
            'message' => 'Tracking data saved successfully',
            'data' => $tracking
        ], 201);
    }

    /**
     * Terlihat admin di "Aktivitas Keamanan Terbaru". Aplikasi mencoba ulang
     * penyimpanan yang gagal, jadi penolakan beruntun dicatat sekali.
     */
    private function recordImplausibleTrip(Request $request, ActivityLogService $activityLogs, array $trip): void
    {
        $alreadyRecorded = ActivityLog::where('user_id', $request->user()->id)
            ->where('type', ActivityLog::TYPE_FAKE_GPS)
            ->where('created_at', '>=', now()->subMinutes(10))
            ->whereNotNull('metadata')
            ->exists();

        if ($alreadyRecorded) {
            return;
        }

        $activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_FAKE_GPS,
            'Perjalanan ditolak karena tidak mungkin ditempuh kendaraan',
            $request,
            'failed',
            ['distance' => (float) $trip['distance'], 'duration' => $trip['duration']],
        );
    }

    /**
     * Detail satu perjalanan - dipakai layar "Rute Perjalanan" yang dibuka
     * dari tap item di "Riwayat Perjalanan". Dibatasi ke trip milik user
     * yang sedang login sendiri (bukan lookup ID polos) supaya user lain
     * tidak bisa intip rute GPS orang lain cuma dengan menebak ID.
     */
    public function showDetail(Request $request, $id)
    {
        $tracking = $request->user()->chemTrackings()->find($id);

        if (! $tracking) {
            return response()->json(['message' => 'Perjalanan tidak ditemukan.'], 404);
        }

        return response()->json($this->buildTripDetailPayload($tracking));
    }

    /**
     * Sama seperti showDetail(), tapi untuk admin/superadmin melihat
     * perjalanan milik USER LAIN - dipakai tombol "lihat rute" di tabel
     * "Riwayat Emisi Perjalanan" pada Manajemen User & Manajemen Kendaraan
     * (lihat UserEmissionDetailWidget/VehicleEmissionDetailWidget). Aturan
     * visibilitasnya SAMA PERSIS dengan AdminController::userTrips() -
     * admin biasa cuma boleh lihat perjalanan milik role 'user', superadmin
     * boleh lihat milik 'user' & 'admin'. Rute route-nya didaftarkan di
     * bawah middleware 'admin' (lihat routes/api.php).
     */
    public function adminShowDetail(Request $request, $id)
    {
        $tracking = ChemTracking::with('user')->find($id);

        if (! $tracking) {
            return response()->json(['message' => 'Perjalanan tidak ditemukan.'], 404);
        }

        $callerRole = $request->user()->role;
        $ownerRole = $tracking->user?->role;
        $visibleRoles = $callerRole === 'superadmin' ? ['user', 'admin'] : ['user'];

        if (! in_array($ownerRole, $visibleRoles, true)) {
            return response()->json([
                'message' => 'Anda tidak memiliki akses ke perjalanan ini.',
            ], 403);
        }

        return response()->json($this->buildTripDetailPayload($tracking));
    }

    /**
     * Bentuk response detail satu perjalanan - dipakai bersama oleh
     * showDetail() (akun sendiri) dan adminShowDetail() (admin melihat
     * milik user lain), supaya kedua alur selalu mengembalikan bentuk JSON
     * yang identik ke TripDetailDialog di Flutter.
     */
    private function buildTripDetailPayload(ChemTracking $tracking): array
    {
        $durationMinutes = $this->parseDurationToMinutes($tracking->duration);

        // Rata-rata kecepatan trip dihitung ulang dari distance/duration di
        // sini - bukan reuse kolom avg_speed, yang sengaja cuma rata-rata
        // 15 detik terakhir sebelum tracking dihentikan (mirip speedometer,
        // lihat _sendUpdateToBloc() di dashboard_widget.dart), jadi tidak
        // representatif sebagai rata-rata SELURUH perjalanan.
        $avgSpeedKmh = $this->averageSpeedKmh($tracking->distance, $durationMinutes);

        return [
            'id' => $tracking->id,
            'start_location_name' => $tracking->start_location_name,
            'end_location_name' => $tracking->end_location_name,
            'start_time' => $tracking->start_time?->toIso8601String(),
            'end_time' => $tracking->end_time?->toIso8601String(),
            // Kolom start_lat/start_lng/end_lat/end_lng didefinisikan
            // decimal() di migration - tanpa cast eksplisit ini, Eloquent
            // mengembalikannya sebagai string ("-6.2050000"), bukan angka,
            // sehingga json_encode() juga menuliskannya sebagai string di
            // response. Cast manual ke float di sini supaya JSON-nya benar
            // berupa number (model fromJson di Flutter expect double).
            'start_lat' => $tracking->start_lat !== null ? (float) $tracking->start_lat : null,
            'start_lng' => $tracking->start_lng !== null ? (float) $tracking->start_lng : null,
            'end_lat' => $tracking->end_lat !== null ? (float) $tracking->end_lat : null,
            'end_lng' => $tracking->end_lng !== null ? (float) $tracking->end_lng : null,
            'distance_km' => round($tracking->distance ?? 0, 2),
            'duration_minutes' => $durationMinutes,
            'avg_speed_kmh' => $avgSpeedKmh,
            'max_speed_kmh' => round($tracking->max_speed ?? 0, 1),
            // Kosong (bukan null) untuk trip lama sebelum kolom ini ada,
            // supaya frontend tinggal cek .isEmpty tanpa null-check terpisah.
            'route_points' => $tracking->route_points ?? [],
        ];
    }

    /**
     * Daftar perjalanan LENGKAP milik pengguna (bukan cuma top-5 tertinggi
     * emisinya seperti recentTrips di dailyRecap()) - dipakai layar Riwayat
     * Perjalanan desktop untuk daftar utama + tabel bawah, supaya paginasi,
     * filter tanggal/kendaraan, pencarian, dan urutannya benar-benar
     * menyaring/mengurutkan SELURUH riwayat trip, bukan cuma 5 baris yang
     * sudah dipotong sebelumnya.
     */
    public function tripList(Request $request)
    {
        $user = $request->user();
        $perPage = max(1, min(50, (int) $request->query('per_page', 5)));
        // Batas atas: page=PHP_INT_MAX membuat offset meluap jadi float (500). Ditemukan fuzz testing.
        $page = max(1, min(1000000, (int) $request->query('page', 1)));
        $sort = $request->query('sort', 'desc') === 'asc' ? 'asc' : 'desc';
        $vehicleId = $request->query('vehicle_id');
        $startDate = $request->query('start_date');
        $endDate = $request->query('end_date');
        $q = trim((string) $request->query('q', ''));

        $query = $user->chemTrackings()->with('vehicle');

        if ($vehicleId && $vehicleId !== 'all') {
            $query->where('vehicle_id', $vehicleId);
        }
        if ($startDate) {
            $query->whereDate('created_at', '>=', $startDate);
        }
        if ($endDate) {
            $query->whereDate('created_at', '<=', $endDate);
        }
        if ($q !== '') {
            $query->where(function ($sub) use ($q) {
                $sub->where('start_location_name', 'like', "%{$q}%")
                    ->orWhere('end_location_name', 'like', "%{$q}%");
            });
        }

        // Total agregat dihitung dari SELURUH baris yang cocok filter (tidak
        // dipotong halaman) - dipakai kartu ringkas di atas daftar supaya
        // "Total Jarak"/"Total Durasi"/"Total Emisi" tetap benar walau
        // sedang di halaman ke-2 dst.
        $totals = (clone $query)->selectRaw(
            'COUNT(*) as trips_count,
             COALESCE(SUM(distance), 0) as total_distance,
             COALESCE(SUM(co2), 0) as total_co2,
             COALESCE(SUM(ch4), 0) as total_ch4,
             COALESCE(SUM(n2o), 0) as total_n2o'
        )->first();

        $totalDurationMinutes = (clone $query)->get(['duration'])
            ->sum(fn ($trip) => $this->parseDurationToMinutes($trip->duration));

        $query->orderBy('created_at', $sort);

        $paginated = $query->paginate($perPage, ['*'], 'page', $page);

        $items = collect($paginated->items())->map(function ($trip) {
            $durationMinutes = $this->parseDurationToMinutes($trip->duration);
            $avgSpeedKmh = $this->averageSpeedKmh($trip->distance, $durationMinutes);
            $co2 = $trip->co2 ?? 0;
            $ch4 = $trip->ch4 ?? 0;
            $n2o = $trip->n2o ?? 0;

            return [
                'id' => $trip->id,
                'start_location_name' => $trip->start_location_name,
                'end_location_name' => $trip->end_location_name,
                'start_time' => ($trip->start_time ?? $trip->created_at)?->toIso8601String(),
                'end_time' => $trip->end_time?->toIso8601String(),
                'distance_km' => round($trip->distance ?? 0, 2),
                'duration_minutes' => $durationMinutes,
                'avg_speed_kmh' => $avgSpeedKmh,
                'total_emission_gram' => round($co2 * 0.1 + $ch4 * 27.2 + $n2o * 273, 2),
                'co2_gram' => round($co2, 2),
                'ch4_gram' => round($ch4, 2),
                'n2o_gram' => round($n2o, 2),
                'vehicle_name' => $trip->vehicle?->vehicle_name,
                'plate_number' => $trip->vehicle?->plate_number,
                // Trip cuma pernah masuk riwayat setelah selesai tersimpan -
                // tidak ada status "berlangsung"/"batal" di data model saat
                // ini, jadi nilainya konstan. Field ini tetap dikirim (bukan
                // dihardcode di Flutter) supaya kalau kelak ada status lain,
                // frontend tidak perlu berubah.
                'status' => 'selesai',
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $items,
            'meta' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
                'totals' => [
                    'trips' => (int) ($totals->trips_count ?? 0),
                    'distance_km' => round($totals->total_distance ?? 0, 1),
                    'duration_minutes' => (int) $totalDurationMinutes,
                    'emission_gram' => round(
                        ($totals->total_co2 ?? 0) * 0.1
                        + ($totals->total_ch4 ?? 0) * 27.2
                        + ($totals->total_n2o ?? 0) * 273,
                        2
                    ),
                ],
            ],
        ]);
    }

    /**
     * Ringkasan emisi per kendaraan untuk rentang tanggal & kendaraan
     * tertentu - dipakai panel "Ringkasan Emisi Kendaraan" dan tabel
     * "Ringkasan Statistik Perjalanan" di layar Statistik. Endpoint baru
     * (bukan reuse getEmissionsPerVehicle/getAggregatedHistory di bawah)
     * karena yang lama: (1) sengaja mengabaikan start_date/end_date/
     * vehicle_id dari request (period "weekly" di sana berarti "satu
     * minggu kalender BULAN INI", bukan rentang custom), dan (2) sudah
     * dipakai layar Laporan Mingguan lain - mengubahnya berisiko
     * mengubah tampilan di sana juga.
     */
    public function vehicleEmissionSummary(Request $request)
    {
        $user = $request->user();
        $startDate = $request->query('start_date');
        $endDate = $request->query('end_date');
        $vehicleId = $request->query('vehicle_id');

        $query = $user->chemTrackings()->with('vehicle');
        if ($startDate) {
            $query->whereDate('created_at', '>=', $startDate);
        }
        if ($endDate) {
            $query->whereDate('created_at', '<=', $endDate);
        }
        if ($vehicleId && $vehicleId !== 'all') {
            $query->where('vehicle_id', $vehicleId);
        }

        $trackings = $query->get();
        $grouped = $trackings->groupBy('vehicle_id');

        $rows = [];
        $totalEmission = 0.0;

        foreach ($grouped as $groupVehicleId => $items) {
            $vehicle = $items->first()->vehicle;
            $co2 = $items->sum('co2') ?? 0;
            $ch4 = $items->sum('ch4') ?? 0;
            $n2o = $items->sum('n2o') ?? 0;
            $emissionGram = $co2 * 0.1 + $ch4 * 27.2 + $n2o * 273;
            $distance = $items->sum('distance') ?? 0;
            $durationMinutesTotal = $items->sum(
                fn ($t) => $this->parseDurationToMinutes($t->duration)
            );
            $avgSpeed = $this->averageSpeedKmh($distance, $durationMinutesTotal);

            $rows[] = [
                'vehicle_id' => $vehicle?->id ?? $groupVehicleId,
                'vehicle_name' => $vehicle?->vehicle_name ?? 'Kendaraan',
                'fuel_type' => $vehicle?->fuel_type,
                'plate_number' => $vehicle?->plate_number,
                'trips' => $items->count(),
                'distance_km' => round($distance, 1),
                'avg_speed_kmh' => $avgSpeed,
                'co2_gram' => round($co2, 2),
                'ch4_gram' => round($ch4, 2),
                'n2o_gram' => round($n2o, 2),
                'emission_gram' => round($emissionGram, 2),
            ];
            $totalEmission += $emissionGram;
        }

        foreach ($rows as &$row) {
            $row['percentage'] = $totalEmission > 0
                ? round(($row['emission_gram'] / $totalEmission) * 100, 1)
                : 0;
        }
        unset($row);

        // Kontributor emisi terbesar ditonjolkan lebih dulu - konsisten
        // dengan urutan kartu di panel "Ringkasan Emisi Kendaraan".
        usort($rows, fn ($a, $b) => $b['emission_gram'] <=> $a['emission_gram']);

        $totalDurationMinutes = $trackings->sum(
            fn ($t) => $this->parseDurationToMinutes($t->duration)
        );
        $totalDistance = $trackings->sum('distance') ?? 0;
        $overallAvgSpeed = $this->averageSpeedKmh($totalDistance, $totalDurationMinutes);

        return response()->json([
            'success' => true,
            'data' => $rows,
            'meta' => [
                'total_trips' => $trackings->count(),
                'total_distance_km' => round($totalDistance, 1),
                'total_duration_minutes' => (int) $totalDurationMinutes,
                'avg_speed_kmh' => $overallAvgSpeed,
                'total_emission_gram' => round($totalEmission, 2),
            ],
        ]);
    }

    public function history(Request $request)
    {
        $user = $request->user();
        $period = $request->query('period', 'daily'); // daily, weekly, monthly, yearly
        $dateStr = $request->query('date', Carbon::now()->toDateString());
        $date = Carbon::parse($dateStr);

        if ($period === 'daily') {
            return $this->getDailyHistory($user, $date);
        } else {
            return $this->getAggregatedHistory($user, $period, $date);
        }
    }

    private function getDailyHistory($user, $date)
    {
        $startOfDay = $date->copy()->startOfDay();
        $endOfDay = $date->copy()->endOfDay();

        $trackings = $user->chemTrackings()
            ->whereBetween('created_at', [$startOfDay, $endOfDay])
            ->with('vehicle')
            ->get();

        $totals = $this->calculateTotals($trackings);

        $list = $trackings->map(function ($item) {
            // duration format is HH:MM:SS
            $durationParts = explode(':', $item->duration);
            $seconds = ($durationParts[0] * 3600) + ($durationParts[1] * 60) + $durationParts[2];

            $startTime = Carbon::parse($item->created_at);
            $endTime = $startTime->copy()->addSeconds($seconds);

            return [
                'waktu_mulai' => $startTime->toDateTimeString(),
                'waktu_berakhir' => $endTime->toDateTimeString(),
                'duration' => $item->duration,
                'traffic_condition' => $item->traffic_condition,
                'distance' => $item->distance,
                'total_co2' => $item->co2,
                'start_location_name' => $item->start_location_name,
                'end_location_name' => $item->end_location_name,
            ];
        });

        return response()->json([
            'period' => 'daily',
            'date' => $date->toDateString(),
            'totals' => $totals,
            'history_list' => $list
        ]);
    }

    private function getAggregatedHistory($user, $period, $date)
    {
        $query = $user->chemTrackings();
        $labelFormat = '';
        $subPeriods = 0;

        switch ($period) {
            case 'weekly':
                $dayOfMonth = $date->day;
                $monthStart = $date->copy()->startOfMonth();
                if ($dayOfMonth <= 7) {
                    $start = $monthStart;
                    $end = $start->copy()->addDays(6)->endOfDay();
                    $subPeriods = 7;
                } elseif ($dayOfMonth <= 14) {
                    $start = $monthStart->copy()->addDays(7);
                    $end = $start->copy()->addDays(6)->endOfDay();
                    $subPeriods = 7;
                } elseif ($dayOfMonth <= 21) {
                    $start = $monthStart->copy()->addDays(14);
                    $end = $start->copy()->addDays(6)->endOfDay();
                    $subPeriods = 7;
                } else {
                    $start = $monthStart->copy()->addDays(21);
                    $end = $monthStart->copy()->endOfMonth();
                    $subPeriods = $start->diffInDays($end) + 1;
                }
                break;
            case 'monthly':
                $start = $date->copy()->startOfMonth();
                $end = $date->copy()->endOfMonth();
                $subPeriods = $date->daysInMonth;
                break;
            case 'yearly':
                $start = $date->copy()->startOfYear();
                $end = $date->copy()->endOfYear();
                $subPeriods = 365;
                break;
            default:
                return response()->json(['error' => 'Invalid period'], 400);
        }

        $trackings = $query->whereBetween('created_at', [$start, $end])->with('vehicle')->get();
        $totalCo2 = $trackings->sum('co2');
        $avgCo2PerDay = $subPeriods > 0 ? $totalCo2 / $subPeriods : 0;

        // Active vehicles count (unique vehicle types)
        $activeVehiclesCount = $trackings->unique('vehicle_id')->count();

        // Trend calculation (last 4 periods of the same type)
        $trendData = $this->getTrendData($user, $period, $date);

        // Emissions per vehicle
        $emissionsPerVehicle = $this->getEmissionsPerVehicle($trackings, $totalCo2);

        return response()->json([
            'period' => $period,
            'total_co2' => $totalCo2,
            'avg_co2_per_day' => round($avgCo2PerDay, 4),
            'active_vehicles' => $activeVehiclesCount,
            'trend_emisi_co2' => $trendData,
            'emisi_per_kendaraan' => $emissionsPerVehicle
        ]);
    }

    private function calculateTotals($trackings)
    {
        $totalSeconds = 0;
        $totalDistance = 0;

        // Emissions by fuel type
        $co2Bensin = 0;
        $co2Diesel = 0;
        $ch4Bensin = 0;
        $ch4Diesel = 0;
        $n2oBensin = 0;
        $n2oDiesel = 0;

        foreach ($trackings as $item) {
            $parts = explode(':', $item->duration);
            $seconds = ($parts[0] * 3600) + ($parts[1] * 60) + $parts[2];
            $totalSeconds += $seconds;
            $totalDistance += $item->distance;

            $fuelType = $item->vehicle->fuel_type ?? 'Bensin';

            if ($fuelType === 'Bensin') {
                $co2Bensin += $item->co2;
                $ch4Bensin += $item->ch4;
                $n2oBensin += $item->n2o;
            } else {
                $co2Diesel += $item->co2;
                $ch4Diesel += $item->ch4;
                $n2oDiesel += $item->n2o;
            }
        }

        $h = floor($totalSeconds / 3600);
        $m = floor(($totalSeconds % 3600) / 60);
        $s = $totalSeconds % 60;
        $totalTime = sprintf('%02d:%02d:%02d', $h, $m, $s);

        return [
            'total_distance' => $totalDistance,
            'total_time' => $totalTime,
            'total_co2_bensin' => $co2Bensin,
            'total_co2_diesel' => $co2Diesel,
            'total_ch4_bensin' => $ch4Bensin,
            'total_ch4_diesel' => $ch4Diesel,
            'total_n2o_bensin' => $n2oBensin,
            'total_n2o_diesel' => $n2oDiesel,
        ];
    }

    private function getTrendData($user, $period, $date)
    {
        $trend = [];

        if ($period === 'weekly') {
            $monthStart = $date->copy()->startOfMonth();
            for ($w = 1; $w <= 4; $w++) {
                $pStart = $monthStart->copy()->addDays(($w - 1) * 7);
                if ($w === 4) {
                    $pEnd = $monthStart->copy()->endOfMonth();
                } else {
                    $pEnd = $pStart->copy()->addDays(6)->endOfDay();
                }

                $val = $user->chemTrackings()
                    ->whereBetween('created_at', [$pStart, $pEnd])
                    ->sum('co2');

                $trend[] = [
                    'label' => 'Minggu ' . $w,
                    'value' => $val
                ];
            }
            return $trend;
        }

        for ($i = 3; $i >= 0; $i--) {
            $currentDate = $date->copy();
            $label = '';

            if ($period === 'monthly') {
                $pStart = $currentDate->subMonths($i)->startOfMonth();
                $pEnd = $pStart->copy()->endOfMonth();
                $label = $pStart->format('M');
            } elseif ($period === 'yearly') {
                $pStart = $currentDate->subYears($i)->startOfYear();
                $pEnd = $pStart->copy()->endOfYear();
                $label = $pStart->format('Y');
            }

            $val = $user->chemTrackings()
                ->whereBetween('created_at', [$pStart, $pEnd])
                ->sum('co2');

            $trend[] = [
                'label' => $label,
                'value' => $val
            ];
        }
        return $trend;
    }

    private function getEmissionsPerVehicle($trackings, $totalCo2Overall)
    {
        $grouped = $trackings->groupBy('vehicle_id');
        $result = [];

        foreach ($grouped as $vehicleId => $items) {
            $vehicle = $items->first()->vehicle;
            $totalCo2 = $items->sum('co2');
            $percentage = $totalCo2Overall > 0 ? ($totalCo2 / $totalCo2Overall) * 100 : 0;

            $result[] = [
                'nama_kendaraan' => $vehicle ? $vehicle->vehicle_name : 'Unknown',
                'jarak' => $items->sum('distance'),
                'total_perjalanan' => $items->count(),
                'total_co2' => $totalCo2,
                'persentase' => round($percentage, 2) . '%'
            ];
        }

        return $result;
    }

    public function dailyRecap(Request $request)
    {
        $request->validate([
            'start_date' => 'nullable|date',
            'end_date'   => 'nullable|date|after_or_equal:start_date',
        ]);

        $user = $request->user();

        // Get vehicle filter parameter
        $filterVehicleId = $request->query('vehicleId');
        if (empty($filterVehicleId)) {
            $filterVehicleId = $request->query('vehicle_id');
        }
        if (empty($filterVehicleId)) {
            $filterVehicleId = 'all';
        }

        // 1. Calculate overall user active tracking days - dihitung langsung
        // sebagai satu angka skalar di SQL (COUNT DISTINCT), bukan menarik
        // semua tanggal unik ke PHP dulu baru di-count di sana.
        $totalDays = max(1, (int) $user->chemTrackings()
            ->selectRaw('COUNT(DISTINCT DATE(created_at)) as days')
            ->value('days'));

        // 2-4. Ringkasan per jenis bahan bakar (Bensin/Diesel) dan per
        // kendaraan dulu memuat SELURUH riwayat tracking pengguna (bisa
        // ribuan baris seiring waktu, tidak dibatasi periode) ke memori PHP
        // hanya untuk dijumlahkan - makin lama histori pengguna, makin
        // lambat layar rekap ini kebuka. Diganti jadi agregat SUM/GROUP BY
        // langsung di database, jadi biaya query-nya tidak lagi ikut
        // membesar seiring bertambahnya jumlah trip.
        $fuelSums = $user->chemTrackings()
            ->join('vehicles', 'vehicles.id', '=', 'chem_trackings.vehicle_id')
            ->selectRaw(
                "CASE
                    WHEN LOWER(vehicles.fuel_type) LIKE '%bensin%'
                        OR LOWER(vehicles.fuel_type) LIKE '%rensin%'
                        OR LOWER(vehicles.fuel_type) LIKE '%petrol%' THEN 'bensin'
                    WHEN LOWER(vehicles.fuel_type) LIKE '%solar%'
                        OR LOWER(vehicles.fuel_type) LIKE '%diesel%' THEN 'diesel'
                    ELSE 'other'
                END as fuel_group,
                COALESCE(SUM(chem_trackings.co2), 0) as co2_sum,
                COALESCE(SUM(chem_trackings.ch4), 0) as ch4_sum,
                COALESCE(SUM(chem_trackings.n2o), 0) as n2o_sum"
            )
            ->groupBy('fuel_group')
            ->get()
            ->keyBy('fuel_group');

        $bensinSums = $fuelSums->get('bensin');
        $bensinCo2Avg = ($bensinSums->co2_sum ?? 0) / $totalDays;
        $bensinCh4Avg = ($bensinSums->ch4_sum ?? 0) / $totalDays;
        $bensinN2oAvg = ($bensinSums->n2o_sum ?? 0) / $totalDays;
        $bensinTotalAvg = $bensinCo2Avg + $bensinCh4Avg + $bensinN2oAvg;

        $dieselSums = $fuelSums->get('diesel');
        $dieselCo2Avg = ($dieselSums->co2_sum ?? 0) / $totalDays;
        $dieselCh4Avg = ($dieselSums->ch4_sum ?? 0) / $totalDays;
        $dieselN2oAvg = ($dieselSums->n2o_sum ?? 0) / $totalDays;
        $dieselTotalAvg = $dieselCo2Avg + $dieselCh4Avg + $dieselN2oAvg;

        // 4. Get vehicles list (semua status) with their daily averages.
        // Kendaraan non-aktif tetap ditampilkan di halaman rekap emisi;
        // pembatasan "hanya aktif" khusus untuk alur mulai tracking baru,
        // yang sudah ditegakkan di sisi mobile (vehicle picker).
        $vehiclesQuery = $user->vehicles();
        if ($filterVehicleId !== 'all') {
            $vehiclesQuery = $vehiclesQuery->where('id', $filterVehicleId);
        }
        $vehicles = $vehiclesQuery->latest()->get();

        // Jumlah per kendaraan juga diagregasi sekali lewat GROUP BY
        // vehicle_id (hasilnya sebanyak jumlah kendaraan, bukan sebanyak
        // jumlah trip), lalu di-lookup per kendaraan di bawah.
        $vehicleSums = $user->chemTrackings()
            ->selectRaw(
                'vehicle_id,
                COALESCE(SUM(co2), 0) as co2_sum,
                COALESCE(SUM(ch4), 0) as ch4_sum,
                COALESCE(SUM(n2o), 0) as n2o_sum,
                COALESCE(SUM(distance), 0) as distance_sum'
            )
            ->groupBy('vehicle_id')
            ->get()
            ->keyBy('vehicle_id');

        $vehiclesData = $vehicles->map(function ($vehicle) use ($vehicleSums, $totalDays) {
            $sums = $vehicleSums->get($vehicle->id);
            $vCo2Sum = $sums->co2_sum ?? 0;
            $vCh4Sum = $sums->ch4_sum ?? 0;
            $vN2oSum = $sums->n2o_sum ?? 0;
            $vDistanceSum = $sums->distance_sum ?? 0;
            $vDailyAvg = ($vCo2Sum + $vCh4Sum + $vN2oSum) / $totalDays;

            // Efisiensi per 100 km (CO2e sebenarnya, dengan bobot GWP -
            // beda dari rata_rata_harian di atas yang sekadar menjumlah
            // gram mentah 3 gas) - null kalau kendaraan ini belum pernah
            // mencatat jarak sama sekali di rentang ini, bukan 0 yang bisa
            // disalahartikan sebagai "emisi nol".
            $vEmissionGram = $vCo2Sum * 0.1 + $vCh4Sum * 27.2 + $vN2oSum * 273;
            $emissionPer100km = $vDistanceSum > 0
                ? round($vEmissionGram / $vDistanceSum * 100, 2)
                : null;

            return [
                'id' => $vehicle->id,
                'vehicle_name' => $vehicle->vehicle_name,
                'photo' => $vehicle->photo,
                'fuel_type' => $vehicle->fuel_type,
                'plate_number' => $vehicle->plate_number,
                'status' => $vehicle->status,
                'year' => $vehicle->year,
                'fuel_consumption' => $vehicle->fuel_consumption,
                'emission_per_100km' => $emissionPer100km,
                'rata_rata_harian' => round($vDailyAvg, 4),
                'co2_harian' => round($vCo2Sum / $totalDays, 4),
                'ch4_harian' => round($vCh4Sum / $totalDays, 4),
                'n2o_harian' => round($vN2oSum / $totalDays, 4),
            ];
        });

        // 5. Get "Tren Emisi" (Emission Trend) data
        $period = $request->query('period', 'weekly'); // daily, weekly, monthly, yearly
        $dateStr = $request->query('date', Carbon::now()->toDateString());
        $date = Carbon::parse($dateStr);
        $trendPeriods = [];
        $trendRangeStart = null;
        $trendRangeEnd = null;

        // Filter kalender custom (dari-sampai) dari frontend - kalau
        // KEDUANYA dikirim, ganti seluruh rentang & jumlah "tiang" trend di
        // bawah supaya benar-benar mengikuti tanggal yang dipilih pengguna,
        // bukan selalu 4 tiang di sekitar hari ini seperti default. Beda
        // dari mode default: jumlah tiang di sini mengikuti panjang
        // rentangnya sendiri (dibatasi self::TREND_MAX_CUSTOM_RANGE_BUCKETS
        // biar chart tidak kebanjiran batang kalau rentangnya sangat
        // panjang dengan granularitas halus, mis. harian selama setahun).
        $customStartParam = $request->query('start_date');
        $customEndParam = $request->query('end_date');

        if ($customStartParam && $customEndParam) {
            $trendRangeStart = Carbon::parse($customStartParam)->startOfDay();
            $trendRangeEnd = Carbon::parse($customEndParam)->endOfDay();

            $cursor = $trendRangeStart->copy();
            while ($cursor->lte($trendRangeEnd) &&
                count($trendPeriods) < self::TREND_MAX_CUSTOM_RANGE_BUCKETS) {
                if ($period === 'monthly') {
                    $pStart = $cursor->copy()->startOfMonth()->max($trendRangeStart);
                    $pEnd = $cursor->copy()->endOfMonth()->min($trendRangeEnd);
                    $label = $cursor->format('M Y');
                    $cursor = $cursor->copy()->addMonthNoOverflow()->startOfMonth();
                } elseif ($period === 'yearly') {
                    $pStart = $cursor->copy()->startOfYear()->max($trendRangeStart);
                    $pEnd = $cursor->copy()->endOfYear()->min($trendRangeEnd);
                    $label = $cursor->format('Y');
                    $cursor = $cursor->copy()->addYear()->startOfYear();
                } elseif ($period === 'daily') {
                    $pStart = $cursor->copy()->startOfDay();
                    $pEnd = $cursor->copy()->endOfDay();
                    $label = $cursor->format('d M');
                    $cursor = $cursor->copy()->addDay();
                } elseif ($period === 'weekly') {
                    $pStart = $cursor->copy()->startOfWeek()->max($trendRangeStart);
                    $pEnd = $cursor->copy()->endOfWeek()->min($trendRangeEnd);
                    $label = $pStart->format('d/M');
                    $cursor = $cursor->copy()->addWeek()->startOfWeek();
                } else {
                    return response()->json(['error' => 'Invalid period'], 400);
                }

                $trendPeriods[] = [
                    'label' => $label,
                    'start' => $pStart,
                    'end' => $pEnd,
                ];
            }
        } elseif ($period === 'weekly') {
            $monthStart = $date->copy()->startOfMonth();
            $trendRangeStart = $monthStart->copy()->startOfDay();
            $trendRangeEnd = $monthStart->copy()->endOfMonth()->endOfDay();

            for ($w = 1; $w <= 4; $w++) {
                $pStart = $monthStart->copy()->addDays(($w - 1) * 7);
                if ($w === 4) {
                    $pEnd = $monthStart->copy()->endOfMonth();
                } else {
                    $pEnd = $pStart->copy()->addDays(6)->endOfDay();
                }
                $trendPeriods[] = [
                    'label' => 'Minggu ' . $w,
                    'start' => $pStart,
                    'end' => $pEnd,
                ];
            }
        } elseif ($period === 'monthly') {
            $trendRangeStart = $date->copy()->subMonths(3)->startOfMonth();
            $trendRangeEnd = $date->copy()->endOfMonth();

            for ($i = 3; $i >= 0; $i--) {
                $pStart = $date->copy()->subMonths($i)->startOfMonth();
                $pEnd = $pStart->copy()->endOfMonth();
                $trendPeriods[] = [
                    'label' => $pStart->format('M'),
                    'start' => $pStart,
                    'end' => $pEnd,
                ];
            }
        } elseif ($period === 'yearly') {
            $trendRangeStart = $date->copy()->subYears(3)->startOfYear();
            $trendRangeEnd = $date->copy()->endOfYear();

            for ($i = 3; $i >= 0; $i--) {
                $pStart = $date->copy()->subYears($i)->startOfYear();
                $pEnd = $pStart->copy()->endOfYear();
                $trendPeriods[] = [
                    'label' => $pStart->format('Y'),
                    'start' => $pStart,
                    'end' => $pEnd,
                ];
            }
        } elseif ($period === 'daily') {
            $trendRangeStart = $date->copy()->subDays(6)->startOfDay();
            $trendRangeEnd = $date->copy()->endOfDay();

            for ($i = 6; $i >= 0; $i--) {
                $pStart = $date->copy()->subDays($i)->startOfDay();
                $pEnd = $pStart->copy()->endOfDay();
                $trendPeriods[] = [
                    'label' => $pStart->format('d M'),
                    'start' => $pStart,
                    'end' => $pEnd,
                ];
            }
        } else {
            return response()->json(['error' => 'Invalid period'], 400);
        }

        // Get trackings in this range
        $trendTrackings = $user->chemTrackings()
            ->whereBetween('created_at', [$trendRangeStart, $trendRangeEnd])
            ->get();

        // Establish the pool of candidate vehicles for trend ranking
        $userVehicles = $user->vehicles()->where('status', 'aktif')->get();
        $trackingsVehicleIds = $trendTrackings->pluck('vehicle_id')->unique()->toArray();
        $otherTrackedVehicles = Vehicle::whereIn('id', $trackingsVehicleIds)->get();
        $candidateVehicles = $userVehicles->concat($otherTrackedVehicles)->unique('id');

        // Apply vehicle filter if specified
        if ($filterVehicleId !== 'all') {
            $candidateVehicles = $candidateVehicles->where('id', $filterVehicleId);
        }

        // Rank candidate vehicles by total emissions in the trend range
        $rankedVehicles = $candidateVehicles->map(function ($vehicle) use ($trendTrackings) {
            $vehicleTrackings = $trendTrackings->where('vehicle_id', $vehicle->id);
            $totalEmission = $vehicleTrackings->sum('co2') + $vehicleTrackings->sum('ch4') + $vehicleTrackings->sum('n2o');
            return [
                'vehicle' => $vehicle,
                'total_emission' => $totalEmission,
            ];
        })->sortByDesc('total_emission');

        $limit = intval($request->query('limit', self::TREND_VEHICLES_LIMIT));
        $topVehicles = $rankedVehicles->take($limit)->pluck('vehicle');

        // Build stacked trend values for each gas
        $co2Trend = [];
        $ch4Trend = [];
        $n2oTrend = [];
        // Tren tambahan: jarak, kecepatan rata-rata, dan skor efisiensi -
        // sama-sama di-stack per kendaraan (topVehicles) seperti co2/ch4/n2o
        // di atas, supaya chart-nya konsisten satu sama lain (termasuk
        // warna & urutan kendaraan per segmen).
        $distanceTrend = [];
        $avgSpeedTrend = [];
        $efficiencyTrend = [];

        foreach ($trendPeriods as $p) {
            $pStart = $p['start'];
            $pEnd = $p['end'];
            $label = $p['label'];

            $pTrackings = $trendTrackings->filter(function ($t) use ($pStart, $pEnd) {
                return $t->created_at >= $pStart && $t->created_at <= $pEnd;
            });

            $co2Breakdown = [];
            $co2PeriodTotal = 0;
            $ch4Breakdown = [];
            $ch4PeriodTotal = 0;
            $n2oBreakdown = [];
            $n2oPeriodTotal = 0;
            $distanceBreakdown = [];
            $distancePeriodTotal = 0;
            $avgSpeedBreakdown = [];
            $avgSpeedPeriodTotal = 0;
            $efficiencyBreakdown = [];
            $efficiencyPeriodTotal = 0;

            foreach ($topVehicles as $vehicle) {
                $vTrackings = $pTrackings->where('vehicle_id', $vehicle->id);

                $vCo2Val = $vTrackings->sum('co2');
                $co2Breakdown[] = [
                    'vehicle_name' => $vehicle->vehicle_name,
                    'fuel_type' => $vehicle->fuel_type,
                    'value' => round($vCo2Val, 4),
                ];
                $co2PeriodTotal += $vCo2Val;

                $vCh4Val = $vTrackings->sum('ch4');
                $ch4Breakdown[] = [
                    'vehicle_name' => $vehicle->vehicle_name,
                    'fuel_type' => $vehicle->fuel_type,
                    'value' => round($vCh4Val, 4),
                ];
                $ch4PeriodTotal += $vCh4Val;

                $vN2oVal = $vTrackings->sum('n2o');
                $n2oBreakdown[] = [
                    'vehicle_name' => $vehicle->vehicle_name,
                    'fuel_type' => $vehicle->fuel_type,
                    'value' => round($vN2oVal, 4),
                ];
                $n2oPeriodTotal += $vN2oVal;

                $vDistanceVal = (float) $vTrackings->sum('distance');
                $distanceBreakdown[] = [
                    'vehicle_name' => $vehicle->vehicle_name,
                    'fuel_type' => $vehicle->fuel_type,
                    'value' => round($vDistanceVal, 1),
                ];
                $distancePeriodTotal += $vDistanceVal;

                $vAvgSpeedVal = $vTrackings->pluck('avg_speed')
                    ->filter(fn ($v) => $v !== null)
                    ->avg() ?? 0;
                $avgSpeedBreakdown[] = [
                    'vehicle_name' => $vehicle->vehicle_name,
                    'fuel_type' => $vehicle->fuel_type,
                    'value' => round($vAvgSpeedVal, 1),
                ];
                $avgSpeedPeriodTotal += $vAvgSpeedVal;

                $vEmissionGram = $this->calculateTotalEmissionGram($vTrackings);
                $vGramPerKm = $vDistanceVal > 0 ? ($vEmissionGram / $vDistanceVal) : null;
                $vEfficiencyScore = $this->efficiencyScoreFromGramPerKm($vGramPerKm);
                $efficiencyBreakdown[] = [
                    'vehicle_name' => $vehicle->vehicle_name,
                    'fuel_type' => $vehicle->fuel_type,
                    'value' => $vEfficiencyScore,
                ];
                $efficiencyPeriodTotal += $vEfficiencyScore;
            }

            $co2Trend[] = [
                'label' => $label,
                'total' => round($co2PeriodTotal, 4),
                'breakdown' => $co2Breakdown,
            ];
            $ch4Trend[] = [
                'label' => $label,
                'total' => round($ch4PeriodTotal, 4),
                'breakdown' => $ch4Breakdown,
            ];
            $n2oTrend[] = [
                'label' => $label,
                'total' => round($n2oPeriodTotal, 4),
                'breakdown' => $n2oBreakdown,
            ];
            $distanceTrend[] = [
                'label' => $label,
                'total' => round($distancePeriodTotal, 1),
                'breakdown' => $distanceBreakdown,
            ];
            $avgSpeedTrend[] = [
                'label' => $label,
                'total' => round($avgSpeedPeriodTotal, 1),
                'breakdown' => $avgSpeedBreakdown,
            ];
            $efficiencyTrend[] = [
                'label' => $label,
                'total' => $efficiencyPeriodTotal,
                'breakdown' => $efficiencyBreakdown,
            ];
        }

        // 6. Statistik minggu ini vs minggu lalu, untuk 4 kartu ringkasan
        // (Total Emisi, Total Perjalanan, Total Jarak, Rata-rata Emisi/km).
        // Perbandingan pakai kalender minggu penuh (Senin-Minggu), bukan
        // rolling 7-hari, supaya konsisten dengan pola getPeriodRange() di
        // AdminController.
        $weekStart = Carbon::now()->startOfWeek();
        $weekEnd = Carbon::now()->endOfWeek();
        $prevWeekStart = $weekStart->copy()->subWeek();
        $prevWeekEnd = $weekEnd->copy()->subWeek();

        $currentWeekTrackings = $user->chemTrackings()
            ->whereBetween('created_at', [$weekStart, $weekEnd])
            ->get();
        $previousWeekTrackings = $user->chemTrackings()
            ->whereBetween('created_at', [$prevWeekStart, $prevWeekEnd])
            ->get();

        $currentTotalEmission = $this->calculateTotalEmissionGram($currentWeekTrackings);
        $previousTotalEmission = $this->calculateTotalEmissionGram($previousWeekTrackings);

        $currentTrips = $currentWeekTrackings->count();
        $previousTrips = $previousWeekTrackings->count();

        $currentDistance = (float) $currentWeekTrackings->sum('distance');
        $previousDistance = (float) $previousWeekTrackings->sum('distance');

        // g/km: emisi (gram) dibagi jarak (km)
        $currentAvgPerKm = $currentDistance > 0 ? ($currentTotalEmission / $currentDistance) : 0;
        $previousAvgPerKm = $previousDistance > 0 ? ($previousTotalEmission / $previousDistance) : 0;

        // Rata-rata kecepatan minggu ini vs minggu lalu (rata-rata polos
        // avg_speed antar-trip dalam minggu itu) - dipakai tile "Rata-rata
        // Kecepatan" di section Statistik Perjalanan.
        $currentAvgSpeed = $currentWeekTrackings->pluck('avg_speed')
            ->filter(fn ($v) => $v !== null)->avg() ?? 0;
        $previousAvgSpeed = $previousWeekTrackings->pluck('avg_speed')
            ->filter(fn ($v) => $v !== null)->avg() ?? 0;

        // Skor efisiensi minggu ini vs minggu lalu - satu skor per minggu
        // dari agregat g CO2e/km minggu itu (sama seperti avg_emission_per_km
        // di atas), bukan rata-rata skor per-trip, supaya konsisten dengan
        // cara avg_emission_per_km dihitung.
        $currentEfficiencyScore = $this->efficiencyScoreFromGramPerKm(
            $currentDistance > 0 ? $currentAvgPerKm : null
        );
        $previousEfficiencyScore = $this->efficiencyScoreFromGramPerKm(
            $previousDistance > 0 ? $previousAvgPerKm : null
        );

        $weeklyStats = [
            'total_emission' => [
                'value' => round($currentTotalEmission, 2),
                'change_pct' => $this->percentChange($currentTotalEmission, $previousTotalEmission),
                // Breakdown per gas (gram) - "value" di atas adalah gabungan
                // CO2e (GWP-weighted), sedangkan ini nilai mentah tiap gas.
                'co2' => round($currentWeekTrackings->sum('co2'), 2),
                'ch4' => round($currentWeekTrackings->sum('ch4'), 2),
                'n2o' => round($currentWeekTrackings->sum('n2o'), 2),
            ],
            'total_trips' => [
                'value' => $currentTrips,
                'change_pct' => $this->percentChange($currentTrips, $previousTrips),
            ],
            'total_distance' => [
                'value' => round($currentDistance, 1),
                'change_pct' => $this->percentChange($currentDistance, $previousDistance),
            ],
            'avg_emission_per_km' => [
                'value' => round($currentAvgPerKm, 1),
                'change_pct' => $this->percentChange($currentAvgPerKm, $previousAvgPerKm),
            ],
            'avg_speed' => [
                'value' => round($currentAvgSpeed, 1),
                'change_pct' => $this->percentChange($currentAvgSpeed, $previousAvgSpeed),
            ],
            'efficiency_score' => [
                'value' => $currentEfficiencyScore,
                'change_pct' => $this->percentChange($currentEfficiencyScore, $previousEfficiencyScore),
            ],
            // Tujuh hari minggu ini (Senin-Minggu), untuk grafik di beranda.
            // Hari tanpa perjalanan tetap dikirim dengan angka nol.
            'daily' => $this->dailyStats($currentWeekTrackings, $weekStart),
        ];

        // 7. Insight minggu ini: perubahan CO2 & perjalanan dengan emisi
        // tertinggi minggu ini (kalau ada datanya).
        $co2ChangePct = $this->percentChange(
            $currentWeekTrackings->sum('co2'),
            $previousWeekTrackings->sum('co2')
        );

        $peakTrip = $currentWeekTrackings->sortByDesc(function ($t) {
            return $t->co2 + $t->ch4 + $t->n2o;
        })->first();

        $insight = [
            'co2_change_pct' => $co2ChangePct,
            'peak_trip' => $peakTrip ? [
                'day_name' => $peakTrip->created_at->locale('id')->translatedFormat('l'),
                'time_of_day' => $this->timeOfDayLabel($peakTrip->created_at->hour),
                'time' => $peakTrip->created_at->format('H.i'),
            ] : null,
        ];

        // 8. Riwayat 5 perjalanan dengan emisi terbesar (lintas kendaraan),
        // lengkap dengan nama lokasi awal/akhir dan nilai emisi CO2e per
        // trip - dipakai di bagian bawah layar Rekap Emisi. Diurutkan dari
        // emisi terbesar, kalau seri dipakai jarak terjauh sebagai
        // tie-breaker. Sebelumnya ranking top-5 ini dihitung di PHP dari
        // SELURUH riwayat trip pengguna (ikut memuat $allTrackings di atas)
        // - sekarang formula emisi CO2e-nya dipindah jadi ORDER BY di SQL
        // dan database yang langsung memberi 5 baris teratas, jadi tidak
        // perlu lagi menarik & mengurutkan seluruh histori ke PHP.
        $recentTrips = $user->chemTrackings()
            ->selectRaw(
                'id, start_location_name, end_location_name, distance, duration,
                created_at, co2, ch4, n2o,
                (COALESCE(co2, 0) * 0.1 + COALESCE(ch4, 0) * 27.2 + COALESCE(n2o, 0) * 273) as emission_gram'
            )
            ->orderByDesc('emission_gram')
            ->orderByDesc('distance')
            ->limit(5)
            ->get()
            ->map(function ($trip) {
                return [
                    'id' => $trip->id,
                    'start_location_name' => $trip->start_location_name,
                    'end_location_name' => $trip->end_location_name,
                    'distance_km' => round($trip->distance ?? 0, 1),
                    'duration_minutes' => $this->parseDurationToMinutes($trip->duration),
                    'date_label' => $trip->created_at->locale('id')->translatedFormat('d M Y, H:i'),
                    'total_emission_gram' => round($trip->emission_gram, 2),
                    'co2_gram' => round($trip->co2 ?? 0, 2),
                    'ch4_gram' => round($trip->ch4 ?? 0, 2),
                    'n2o_gram' => round($trip->n2o ?? 0, 2),
                ];
            });

        return response()->json([
            'summary' => [
                'bensin' => [
                    'fuel_name' => 'Bensin',
                    'rata_rata_harian' => round($bensinTotalAvg, 4),
                    'co2' => round($bensinCo2Avg, 4),
                    'ch4' => round($bensinCh4Avg, 4),
                    'n2o' => round($bensinN2oAvg, 4),
                ],
                'diesel' => [
                    'fuel_name' => 'Diesel',
                    'rata_rata_harian' => round($dieselTotalAvg, 4),
                    'co2' => round($dieselCo2Avg, 4),
                    'ch4' => round($dieselCh4Avg, 4),
                    'n2o' => round($dieselN2oAvg, 4),
                ],
            ],
            'weekly_stats' => $weeklyStats,
            'insight' => $insight,
            'recent_trips' => $recentTrips,
            'vehicles' => $vehiclesData,
            'trend' => [
                'period' => $period,
                'vehicle_filter' => $filterVehicleId ?? 'all',
                'co2' => $co2Trend,
                'ch4' => $ch4Trend,
                'n2o' => $n2oTrend,
                'distance' => $distanceTrend,
                'avg_speed' => $avgSpeedTrend,
                'efficiency_score' => $efficiencyTrend,
            ],
        ]);
    }

    /**
     * Total emisi gabungan 3 gas (CO2, CH4, N2O) dalam CO2e (gram), pakai
     * formula GWP yang sama dengan yang sudah dipakai di
     * AdminController::dashboard() dan kalkulasi live di sisi mobile
     * (dashboard_bloc.dart) - CH4 x27.2, N2O x273, CO2 x0.1 - supaya
     * angkanya konsisten di seluruh aplikasi. Kolom co2/ch4/n2o sendiri
     * disimpan dalam gram (faktor emisi sumbernya gram/km), dan hasil
     * gabungannya tetap dalam gram supaya konsisten dengan satuan "g/hari"
     * / "g/km" yang dipakai di seluruh aplikasi (bukan kg).
     */
    private function calculateTotalEmissionGram($trackings)
    {
        return ($trackings->sum('co2') * 0.1)
            + ($trackings->sum('ch4') * 27.2)
            + ($trackings->sum('n2o') * 273);
    }

    /**
     * Skor efisiensi kendaraan (1 = rendah, 5 = tinggi), diadaptasi dari
     * skema label CO2 kendaraan Uni Eropa/UK VCA (Directive 1999/94/EC),
     * yang membagi emisi jadi 7 band (A <100 g/km s.d. G >225 g/km) -
     * dipadatkan jadi 5 level di sini dan diterapkan ke g CO2e/km (bukan
     * cuma CO2 tailpipe murni) supaya konsisten dengan metrik
     * avg_emission_per_km yang sudah dipakai di weekly_stats. Null (tidak
     * ada jarak tempuh di periode ini) dilaporkan sebagai skor 0, bukan
     * salah satu dari 1-5, supaya frontend bisa membedakan "belum ada
     * data" dari "efisiensi buruk".
     */
    private function efficiencyScoreFromGramPerKm(?float $gramPerKm): int
    {
        if ($gramPerKm === null) {
            return 0;
        }
        if ($gramPerKm <= 100) {
            return 5;
        }
        if ($gramPerKm <= 120) {
            return 4;
        }
        if ($gramPerKm <= 165) {
            return 3;
        }
        if ($gramPerKm <= 225) {
            return 2;
        }
        return 1;
    }

    /**
     * Kecepatan rata-rata, satu desimal. Galat pecahan dibersihkan dulu:
     * nilai yang tepat di tengah (10,65) bisa terhitung 10,6499... dan PHP
     * 8.4 ke atas membulatkannya ke bawah.
     */
    private function averageSpeedKmh($distanceKm, $minutes): float
    {
        if ($minutes <= 0) {
            return 0.0;
        }

        return round(round($distanceKm * 60 / $minutes, 8), 1);
    }

    /**
     * Parse durasi trip berformat "HH:MM:SS" (lihat validasi di store())
     * menjadi total menit, dibulatkan ke bawah.
     */
    private function parseDurationToMinutes($duration)
    {
        if (empty($duration)) {
            return 0;
        }

        $parts = explode(':', $duration);
        if (count($parts) < 2) {
            return 0;
        }

        return ((int) $parts[0] * 60) + (int) $parts[1];
    }

    /**
     * Persentase perubahan current vs previous. Kalau previous 0, dianggap
     * naik 100% jika current > 0 (menghindari pembagian dengan nol), sama
     * seperti pola calculateChange() di AdminController.
     */
    /**
     * Rincian per hari untuk satu minggu yang dimulai di $weekStart.
     */
    private function dailyStats($trackings, Carbon $weekStart): array
    {
        $byDate = $trackings->groupBy(fn ($t) => $t->created_at->toDateString());

        return collect(range(0, 6))->map(function ($offset) use ($byDate, $weekStart) {
            $date = $weekStart->copy()->addDays($offset)->toDateString();
            $day = $byDate->get($date, collect());

            return [
                'date' => $date,
                'trips' => $day->count(),
                'distance' => round((float) $day->sum('distance'), 1),
                'avg_speed' => round((float) ($day->whereNotNull('avg_speed')->avg('avg_speed') ?? 0), 1),
                'emission' => round($this->calculateTotalEmissionGram($day), 2),
                'co2' => round((float) $day->sum('co2'), 4),
                'ch4' => round((float) $day->sum('ch4'), 4),
                'n2o' => round((float) $day->sum('n2o'), 4),
            ];
        })->all();
    }

    private function percentChange($current, $previous)
    {
        // Pembanding di bawah 0,005 tampil sebagai 0,00, jadi dianggap "belum ada
        // pembanding" (hindari persentase absurd dari pembanding nyaris-nol).
        if (abs((float) $previous) < 0.005) {
            return $current > 0 ? 100.0 : 0.0;
        }

        return round((($current - $previous) / $previous) * 100, 1);
    }

    private function timeOfDayLabel($hour)
    {
        if ($hour >= 4 && $hour < 11) {
            return 'pagi';
        }
        if ($hour >= 11 && $hour < 15) {
            return 'siang';
        }
        if ($hour >= 15 && $hour < 19) {
            return 'sore';
        }

        return 'malam';
    }

    /**
     * Mengambil rangkuman statistik dan history emisi khusus untuk satu kendaraan (Agregat).
     * Mendukung filter tipe periode grafik: daily, weekly, monthly, yearly
     */
    public function getVehicleHistorySummary(Request $request)
    {
        // 1. Validasi Input Parameter dari Mobile
        $request->validate([
            'vehicle_id' => 'bail|required|integer|exists:vehicles,id',
            'period'     => 'nullable|in:daily,weekly,monthly,yearly',
            'start_date' => 'nullable|date',
            'end_date'   => 'nullable|date|after_or_equal:start_date',
        ]);

        $userId = $request->user()->id;
        $vehicleId = $request->input('vehicle_id');
        $periodType = $request->input('period', 'weekly'); // Default ke weekly jika mobile tidak mengirimkan opsi

        // 2. Logika Otomatis Menentukan Range Tanggal Default jika tidak dikirim dari Mobile
        if ($request->filled('start_date') && $request->filled('end_date')) {
            $startDate = Carbon::parse($request->input('start_date'))->startOfDay();
            $endDate = Carbon::parse($request->input('end_date'))->endOfDay();
        } else {
            // Jika kosong, pasang range default ideal sesuai jenis periodenya agar grafik tidak kosong
            $endDate = Carbon::now()->endOfDay();
            if ($periodType === 'weekly') {
                $startDate = Carbon::now()->subWeeks(4)->startOfWeek(); // Ambil data 4 minggu terakhir
            } elseif ($periodType === 'monthly') {
                $startDate = Carbon::now()->subMonths(6)->startOfMonth(); // Ambil data 6 bulan terakhir
            } elseif ($periodType === 'yearly') {
                $startDate = Carbon::now()->subYears(3)->startOfYear(); // Ambil data 3 tahun terakhir
            } else {
                $startDate = Carbon::now()->subDays(7)->startOfDay(); // Default daily: 7 hari terakhir
            }
        }

        // 3. Verifikasi Kepemilikan Kendaraan
        $vehicle = \App\Models\Vehicle::where('id', $vehicleId)
            ->where('user_id', $userId)
            ->first();

        if (!$vehicle) {
            return response()->json(['message' => 'Kendaraan tidak ditemukan atau bukan milik Anda.'], 404);
        }

        // 4. Ambil Ringkasan Akumulasi Total (All-Time Stats untuk Banner Atas UI)
        $allTimeStats = $request->user()->chemTrackings()
            ->where('vehicle_id', $vehicleId)
            ->selectRaw('
                SUM(distance) as total_distance,
                SUM(co2) as total_co2,
                SUM(ch4) as total_ch4,
                SUM(n2o) as total_n2o
            ')->first();

        // Ambil data durasi untuk dikonversi ke total Menit secara manual
        $trackingsDuration = $request->user()->chemTrackings()
            ->where('vehicle_id', $vehicleId)
            ->pluck('duration');

        $totalMinutes = 0;
        foreach ($trackingsDuration as $duration) {
            if ($duration) {
                $parts = explode(':', $duration);
                if (count($parts) === 3) {
                    $totalMinutes += ($parts[0] * 60) + $parts[1] + ($parts[2] / 60);
                }
            }
        }

        // Cari kondisi lalu lintas dominan (Modus)
        $mostFrequentTraffic = $request->user()->chemTrackings()
            ->where('vehicle_id', $vehicleId)
            ->select('traffic_condition', \DB::raw('COUNT(*) as count'))
            ->groupBy('traffic_condition')
            ->orderByDesc('count')
            ->first();

        // 5. Agregasi Chart Berdasarkan Tipe Periode dengan Limit 4 Tiang
        //
        // Sebelumnya di-GROUP BY langsung di database pakai YEAR()/WEEK()/
        // MONTH()/DATE() - fungsi-fungsi itu spesifik MySQL dan tidak ada
        // di SQLite (dipakai environment dev/testing), membuat endpoint ini
        // selalu gagal dengan error 500 "no such function: YEAR" di luar
        // MySQL. Diganti agregasi manual di PHP (pakai Carbon) yang portable
        // di semua driver DB - volume tracking satu kendaraan biasanya kecil
        // jadi biayanya tetap murah.
        $trackings = $request->user()->chemTrackings()
            ->where('vehicle_id', $vehicleId)
            ->whereBetween('created_at', [$startDate, $endDate])
            ->get(['created_at', 'co2', 'ch4', 'n2o']);

        $groups = [];
        foreach ($trackings as $tracking) {
            $date = Carbon::parse($tracking->created_at);

            if ($periodType === 'weekly') {
                $key = $date->isoWeekYear . '-' . str_pad((string) $date->isoWeek, 2, '0', STR_PAD_LEFT);
            } elseif ($periodType === 'monthly') {
                $key = $date->format('Y-m');
            } elseif ($periodType === 'yearly') {
                $key = $date->format('Y');
            } else {
                $key = $date->format('Y-m-d');
            }

            if (!isset($groups[$key])) {
                $groups[$key] = [
                    'start_of_period' => $date,
                    'co2' => 0.0,
                    'ch4' => 0.0,
                    'n2o' => 0.0,
                ];
            } elseif ($date->lt($groups[$key]['start_of_period'])) {
                $groups[$key]['start_of_period'] = $date;
            }

            $groups[$key]['co2'] += (float) $tracking->co2;
            $groups[$key]['ch4'] += (float) $tracking->ch4;
            $groups[$key]['n2o'] += (float) $tracking->n2o;
        }

        ksort($groups);
        $trendData = array_slice(array_values($groups), 0, 4); // Limit 4 tiang

        // Format data hasil group untuk disuplai ke pilar bertingkat Flutter
        $graphData = [];
        foreach ($trendData as $index => $item) {
            $carbonDate = $item['start_of_period'];

            if ($periodType === 'weekly') {
                $label = 'Minggu ' . ($index + 1);
            } elseif ($periodType === 'monthly') {
                $label = $carbonDate->format('M Y');
            } elseif ($periodType === 'yearly') {
                $label = $carbonDate->format('Y');
            } else {
                $label = $carbonDate->format('d M');
            }

            // Gabungan 3 gas dimasukkan ke array breakdown (Urutan: CO2 paling bawah, CH4 tengah, N2O atas)
            $graphData[] = [
                'label'     => $label,
                'total'     => round($item['co2'] + $item['ch4'] + $item['n2o'], 4),
                'breakdown' => [
                    round($item['co2'], 4),
                    round($item['ch4'], 4),
                    round($item['n2o'], 4),
                ]
            ];
        }

        // Penentuan Threshold Status Banner Indikator Utama
        $co2Sum = $allTimeStats->total_co2 ?? 0;
        $status = 'Sangat Baik';
        $statusColor = '#2ECC71';
        if ($co2Sum > 5000 && $co2Sum <= 15000) {
            $status = 'Sedang';
            $statusColor = '#F1C40F';
        } elseif ($co2Sum > 15000) {
            $status = 'Kurang Baik';
            $statusColor = '#E74C3C';
        }

        return response()->json([
            'message' => 'Vehicle history summary retrieved successfully',
            'vehicle' => [
                'id'              => $vehicle->id,
                'name'            => $vehicle->vehicle_name,
                'plate_number'    => $vehicle->plate_number ?? '-',
                'fuel_type'       => $vehicle->fuel_type,
                'year'            => $vehicle->year,
                'engine_capacity' => $vehicle->engine_capacity,
                'photo'           => $vehicle->photo,
                'status'          => $vehicle->status,
            ],
            'summary' => [
                'total_distance_km'      => round($allTimeStats->total_distance ?? 0, 2),
                'total_duration_minutes' => round($totalMinutes),
                'dominant_traffic'       => $mostFrequentTraffic ? $mostFrequentTraffic->traffic_condition : 'Tidak ada data',
                'emissions' => [
                    'co2' => [
                        'value'        => round($co2Sum, 4),
                        'unit'         => 'g',
                        'status'       => $status,
                        'status_color' => $statusColor
                    ],
                    'ch4' => ['value' => round($allTimeStats->total_ch4 ?? 0, 4), 'unit' => 'g'],
                    'n2o' => ['value' => round($allTimeStats->total_n2o ?? 0, 4), 'unit' => 'g'],
                ]
            ],
            'trend_chart' => [
                'filtered_period' => strtoupper($periodType) . " (" . $startDate->format('d M Y') . " - " . $endDate->format('d M Y') . ")",
                'data'            => $graphData
            ]
        ], 200);
    }

    /**
     * Riwayat perjalanan kendaraan (tabel berpaginasi), dipakai layar detail
     * "Riwayat Perjalanan" - satu baris per trip individual (bukan gabungan
     * per hari), menyertakan jam mulai/selesai serta rincian CO2/CH4/N2O.
     * Mendukung pencarian tanggal & filter rentang tanggal. Trip lama yang
     * belum punya start_time/end_time (kolom nullable) fallback ke
     * created_at untuk keperluan tanggal, pengurutan, dan pencarian.
     */
    public function getVehicleHistoryDetail(Request $request)
    {
        $request->validate([
            'vehicle_id' => 'bail|required|integer|exists:vehicles,id',
            'search'     => 'nullable|string|max:50',
            'start_date' => 'nullable|date',
            'end_date'   => 'nullable|date|after_or_equal:start_date',
            'per_page'   => 'nullable|integer|min:1|max:100',
        ]);

        $userId = $request->user()->id;
        $vehicleId = $request->input('vehicle_id');

        $vehicle = \App\Models\Vehicle::where('id', $vehicleId)
            ->where('user_id', $userId)
            ->first();

        if (!$vehicle) {
            return response()->json(['message' => 'Kendaraan tidak ditemukan atau bukan milik Anda.'], 404);
        }

        // Tanggal efektif trip: pakai start_time jika ada, kalau tidak
        // fallback ke created_at (data lama sebelum kolom ini ditambahkan).
        $effectiveDate = DB::raw('COALESCE(start_time, created_at)');

        $query = $request->user()->chemTrackings()
            ->where('vehicle_id', $vehicleId);

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $query->whereBetween($effectiveDate, [
                Carbon::parse($request->input('start_date'))->startOfDay(),
                Carbon::parse($request->input('end_date'))->endOfDay(),
            ]);
        }

        if ($request->filled('search')) {
            $query->whereRaw('DATE(COALESCE(start_time, created_at)) LIKE ?', ['%' . $request->input('search') . '%']);
        }

        $perPage = Pagination::perPage($request);

        $paginated = $query
            ->orderByRaw('COALESCE(start_time, created_at) DESC')
            ->paginate($perPage);

        $data = collect($paginated->items())->map(function ($trip) {
            $timestamp = $trip->start_time ?? $trip->created_at;
            $totalEmission = ($trip->co2 ?? 0) + ($trip->ch4 ?? 0) + ($trip->n2o ?? 0);

            return [
                'id'             => $trip->id,
                'date'           => $timestamp->format('Y-m-d'),
                'date_label'     => $timestamp->format('d M Y'),
                'start_time'     => optional($trip->start_time)->format('H:i'),
                'end_time'       => optional($trip->end_time)->format('H:i'),
                // Fallback untuk trip lama yang belum punya start_time/end_time
                // (dicatat sebelum kolom ini ada) - tetap tampilkan jam dari
                // created_at supaya baris riwayat tidak pernah tanpa info waktu.
                'recorded_time'  => $trip->created_at->format('H:i'),
                'distance_km'    => round($trip->distance ?? 0, 2),
                'avg_speed'      => round($trip->avg_speed ?? 0, 1),
                'traffic_condition' => $trip->traffic_condition ?? 'Tidak ada data',
                'co2'            => round($trip->co2 ?? 0, 4),
                'ch4'            => round($trip->ch4 ?? 0, 4),
                'n2o'            => round($trip->n2o ?? 0, 4),
                'total_emission' => round($totalEmission, 4),
                'start_location_name' => $trip->start_location_name,
                'end_location_name'   => $trip->end_location_name,
            ];
        });

        return response()->json([
            'message' => 'Vehicle trip history retrieved successfully',
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page'     => $paginated->perPage(),
                'total'        => $paginated->total(),
                'last_page'    => $paginated->lastPage(),
            ],
        ], 200);
    }
}
