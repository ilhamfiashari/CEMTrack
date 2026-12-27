<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use App\Services\ActivityLogService;
use App\Services\LoginActivityLocationService;
use Carbon\Carbon;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminController extends Controller
{
    // Jumlah hari tidak aktif untuk dianggap churn.
    const CHURN_DAYS = 60;

    // Batas emisi tinggi (dalam gram) untuk klasifikasi high emission user.
    const HIGH_EMISSION_THRESHOLD = 50000; // 50kg dalam gram

    public function __construct(
        private readonly LoginActivityLocationService $loginActivityLocations,
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function dashboard(Request $request)
    {
        // 1. Filter hanya mengambil period (default: weekly)
        $period = $request->query('period', 'weekly');
        $vehicleId = $request->query('vehicle_id');
        $date = Carbon::now();

        // 2. Tentukan Start & End khusus untuk Summary Cards & Grafik
        // (rentang 3x lipat, dipakai grafik supaya ada beberapa titik data)
        if ($period === 'yearly') {
            $start = $date->copy()->subYears(2)->startOfYear();
            $end = $date->copy()->endOfYear();
        } elseif ($period === 'monthly') {
            $start = $date->copy()->subMonths(2)->startOfMonth();
            $end = $date->copy()->endOfMonth();
        } else {
            // weekly (3 minggu ke belakang)
            $start = $date->copy()->subWeeks(2)->startOfWeek();
            $end = $date->copy()->endOfWeek();
        }

        // 2B. Rentang periode SAAT INI vs SEBELUMNYA (panjang sama) khusus
        // untuk tren "naik/turun dibanding periode lalu" di Summary Cards.
        // Pakai getPeriodRange() supaya "weekly" benar-benar berarti 7 hari
        // terakhir (bukan 3 minggu seperti $start/$end di atas).
        [$trendStart, $trendEnd, $trendPrevStart, $trendPrevEnd] = $this->getPeriodRange($period);
        $trendCompareLabel = match ($period) {
            'monthly' => 'dibanding bulan lalu',
            'yearly' => 'dibanding tahun lalu',
            default => 'dibanding 7 hari lalu',
        };
        $trendPeriodLabel = match ($period) {
            'monthly' => 'bulan ini',
            'yearly' => 'tahun ini',
            default => 'minggu ini',
        };

        // ========================================================================
        // HELPER QUERY ELOQUENT (Bisa menerima parameter tanggal opsional)
        // ========================================================================
        $getAllQuery = function($startFilter = null, $endFilter = null) use ($vehicleId) {
            $q = ChemTracking::query();
            if ($startFilter && $endFilter) {
                $q->whereBetween('created_at', [$startFilter, $endFilter]);
            }
            if ($vehicleId) $q->where('vehicle_id', $vehicleId);
            return $q;
        };

        $getBensinQuery = function($startFilter = null, $endFilter = null) use ($vehicleId) {
            $q = ChemTracking::whereHas('vehicle', function($v) {
                $v->where('fuel_type', 'not like', '%solar%')
                  ->where('fuel_type', 'not like', '%diesel%');
            });
            if ($startFilter && $endFilter) {
                $q->whereBetween('created_at', [$startFilter, $endFilter]);
            }
            if ($vehicleId) $q->where('vehicle_id', $vehicleId);
            return $q;
        };

        $getDieselQuery = function($startFilter = null, $endFilter = null) use ($vehicleId) {
            $q = ChemTracking::whereHas('vehicle', function($v) {
                $v->where(function($query) {
                    $query->where('fuel_type', 'like', '%solar%')
                          ->orWhere('fuel_type', 'like', '%diesel%');
                });
            });
            if ($startFilter && $endFilter) {
                $q->whereBetween('created_at', [$startFilter, $endFilter]);
            }
            if ($vehicleId) $q->where('vehicle_id', $vehicleId);
            return $q;
        };

        // ========================================================================
        // 1. SUMMARY CARDS (TERKENA FILTER PERIOD)
        // ========================================================================
        $totalTrips = $getAllQuery($start, $end)->count();
        $totalUsers = User::where('role', 'user')->count();
        $totalVehicles = Vehicle::count();
        $avgDistance = $getAllQuery($start, $end)->avg('distance') ?? 0;
        
        $avgCo2 = ($getAllQuery($start, $end)->avg('co2') ?? 0);
        $avgCh4 = ($getAllQuery($start, $end)->avg('ch4') ?? 0);
        $avgN2o = ($getAllQuery($start, $end)->avg('n2o') ?? 0);

        // Eco Score (Menggunakan data yang difilter)
        $ch4BensinFiltered = ($getBensinQuery($start, $end)->sum('ch4') ?? 0);
        $n2oBensinFiltered = ($getBensinQuery($start, $end)->sum('n2o') ?? 0);
        $co2BensinFiltered = ($getBensinQuery($start, $end)->sum('co2') ?? 0);
        
        $ch4DieselFiltered = ($getDieselQuery($start, $end)->sum('ch4') ?? 0);
        $n2oDieselFiltered = ($getDieselQuery($start, $end)->sum('n2o') ?? 0);
        $co2DieselFiltered = ($getDieselQuery($start, $end)->sum('co2') ?? 0);

        $totalEFiltered = ($ch4BensinFiltered * 27.2) + ($n2oBensinFiltered * 273) + ($co2BensinFiltered * 0.1) 
                        + ($ch4DieselFiltered * 27.2) + ($n2oDieselFiltered * 273) + ($co2DieselFiltered * 0.1);
                
        $distanceBensinFiltered = $getBensinQuery($start, $end)->sum('distance') ?? 0;
        $distanceDieselFiltered = $getDieselQuery($start, $end)->sum('distance') ?? 0;
        
        $totalBaselineFiltered = ($distanceBensinFiltered * 2.11) + ($distanceDieselFiltered * 5.83);
        $ecoScore = $this->calculateEcoScore($totalEFiltered, $totalBaselineFiltered);

        // ========================================================================
        // 1B. TREN SUMMARY CARDS (periode 7hari/bulan/tahun TERKINI vs SEBELUMNYA)
        // ========================================================================
        $calcEcoScoreForRange = function ($rangeStart, $rangeEnd) use ($getBensinQuery, $getDieselQuery) {
            $ch4B = $getBensinQuery($rangeStart, $rangeEnd)->sum('ch4') ?? 0;
            $n2oB = $getBensinQuery($rangeStart, $rangeEnd)->sum('n2o') ?? 0;
            $co2B = $getBensinQuery($rangeStart, $rangeEnd)->sum('co2') ?? 0;
            $ch4D = $getDieselQuery($rangeStart, $rangeEnd)->sum('ch4') ?? 0;
            $n2oD = $getDieselQuery($rangeStart, $rangeEnd)->sum('n2o') ?? 0;
            $co2D = $getDieselQuery($rangeStart, $rangeEnd)->sum('co2') ?? 0;

            $totalE = ($ch4B * 27.2) + ($n2oB * 273) + ($co2B * 0.1)
                    + ($ch4D * 27.2) + ($n2oD * 273) + ($co2D * 0.1);

            $distB = $getBensinQuery($rangeStart, $rangeEnd)->sum('distance') ?? 0;
            $distD = $getDieselQuery($rangeStart, $rangeEnd)->sum('distance') ?? 0;
            $totalBaseline = ($distB * 2.11) + ($distD * 5.83);

            return $this->calculateEcoScore($totalE, $totalBaseline);
        };

        $totalTripsTrend = $getAllQuery($trendStart, $trendEnd)->count();
        $totalTripsTrendPrev = $getAllQuery($trendPrevStart, $trendPrevEnd)->count();

        $newUsersTrend = User::where('role', 'user')->whereBetween('created_at', [$trendStart, $trendEnd])->count();
        $newVehiclesTrend = Vehicle::whereBetween('created_at', [$trendStart, $trendEnd])->count();

        $totalDistanceTrend = $getAllQuery($trendStart, $trendEnd)->sum('distance') ?? 0;
        $totalDistanceTrendPrev = $getAllQuery($trendPrevStart, $trendPrevEnd)->sum('distance') ?? 0;

        $avgCo2Trend = $getAllQuery($trendStart, $trendEnd)->avg('co2') ?? 0;
        $avgCh4Trend = $getAllQuery($trendStart, $trendEnd)->avg('ch4') ?? 0;
        $avgN2oTrend = $getAllQuery($trendStart, $trendEnd)->avg('n2o') ?? 0;
        $totalCo2eTrend = $avgCo2Trend + $avgCh4Trend + $avgN2oTrend;

        $avgCo2TrendPrev = $getAllQuery($trendPrevStart, $trendPrevEnd)->avg('co2') ?? 0;
        $avgCh4TrendPrev = $getAllQuery($trendPrevStart, $trendPrevEnd)->avg('ch4') ?? 0;
        $avgN2oTrendPrev = $getAllQuery($trendPrevStart, $trendPrevEnd)->avg('n2o') ?? 0;
        $totalCo2eTrendPrev = $avgCo2TrendPrev + $avgCh4TrendPrev + $avgN2oTrendPrev;

        $ecoScoreTrend = $calcEcoScoreForRange($trendStart, $trendEnd);
        $ecoScoreTrendPrev = $calcEcoScoreForRange($trendPrevStart, $trendPrevEnd);


        // ========================================================================
        // 2. TOTAL EMISI & DISTRIBUSI GAS (ALL TIME / TANPA FILTER)
        // ========================================================================
        $co2Bensin = ($getBensinQuery()->sum('co2') ?? 0);
        $ch4Bensin = ($getBensinQuery()->sum('ch4') ?? 0);
        $n2oBensin = ($getBensinQuery()->sum('n2o') ?? 0);

        $co2Diesel = ($getDieselQuery()->sum('co2') ?? 0);
        $ch4Diesel = ($getDieselQuery()->sum('ch4') ?? 0);
        $n2oDiesel = ($getDieselQuery()->sum('n2o') ?? 0);

        $totalCo2 = $co2Bensin + $co2Diesel;
        $totalCh4 = $ch4Bensin + $ch4Diesel;
        $totalN2o = $n2oBensin + $n2oDiesel;


        // ========================================================================
        // 3. TOP KENDARAAN (ALL TIME / TANPA FILTER)
        // ========================================================================
        $vehiclesQuery = Vehicle::withCount('chemTrackings')
            ->withSum('chemTrackings', 'co2')
            ->withSum('chemTrackings', 'ch4')
            ->withSum('chemTrackings', 'n2o');
            
        if ($vehicleId) {
            $vehiclesQuery->where('id', $vehicleId);
        }

        $topVehicles = $vehiclesQuery->get()->map(function($v) {
            $co2 = (float) round($v->chem_trackings_sum_co2 ?? 0, 2);
            $ch4 = (float) round($v->chem_trackings_sum_ch4 ?? 0, 2);
            $n2o = (float) round($v->chem_trackings_sum_n2o ?? 0, 2);
            $totalRaw = $co2 + $ch4 + $n2o;

            $tripCount = $v->chem_trackings_count ?? 0;
            $avgRaw = $tripCount > 0 ? ($totalRaw / $tripCount) : 0;

            return [
                'name' => $v->vehicle_name,
                'photo' => $v->photo,
                'total_emission_kg' => (float) round($totalRaw , 2),
                'co2e_avg_kg' => (float) round($avgRaw , 2),
                // Per-gas breakdown, supaya mobile bisa menampilkan top
                // kendaraan berdasarkan gas yang dipilih (CO2/CH4/N2O),
                // bukan cuma total gabungan.
                'co2_kg' => $co2,
                'ch4_kg' => $ch4,
                'n2o_kg' => $n2o,
            ];
        })
            // Tidak dibatasi ->take(5) lagi di sini: rangking top-5 berbeda
            // untuk tiap gas, jadi seleksi top-5 dilakukan di sisi mobile
            // sesuai gas yang sedang dipilih admin.
            ->sortByDesc('total_emission_kg')->values();


        // ========================================================================
        // 3B. TOP USER (ALL TIME / TANPA FILTER)
        // ========================================================================
        $topUsers = User::where('role', 'user')
            ->withSum('chemTrackings', 'co2')
            ->withSum('chemTrackings', 'ch4')
            ->withSum('chemTrackings', 'n2o')
            ->get()
            ->map(function ($u) {
                $co2 = (float) round($u->chem_trackings_sum_co2 ?? 0, 2);
                $ch4 = (float) round($u->chem_trackings_sum_ch4 ?? 0, 2);
                $n2o = (float) round($u->chem_trackings_sum_n2o ?? 0, 2);
                $totalRaw = $co2 + $ch4 + $n2o;

                return [
                    'name' => $u->name,
                    'photo' => $u->photo,
                    'total_emission_kg' => (float) round($totalRaw, 2),
                    'co2_kg' => $co2,
                    'ch4_kg' => $ch4,
                    'n2o_kg' => $n2o,
                ];
            })
            // Sama seperti top_vehicles: tidak dibatasi 5 di sini supaya
            // mobile bisa hitung ulang top-5 sesuai gas yang dipilih.
            ->sortByDesc('total_emission_kg')->values();


        // ========================================================================
        // 4. DATA GRAFIK (TERKENA FILTER PERIOD)
        // ========================================================================
        $chartData = $this->getChartDataEloquent($period, $date, $getBensinQuery, $getDieselQuery);

        return response()->json([
            // Riwayat kecil di kartu ringkasan: periode yang sama dengan trennya.
            'summary_series' => $this->summarySeries(
                $period,
                $trendStart,
                min($trendEnd, $date->copy()->endOfDay()),
                $getAllQuery
            ),
            'summary_cards' => [
                'total_user' => $totalUsers,
                'avg_co2_kg' => (float) round($avgCo2 , 2),
                'avg_ch4_kg' => (float) round($avgCh4 , 2),
                'avg_n2o_kg' => (float) round($avgN2o , 2),
                'avg_distance_km' => (float) round($avgDistance, 2),
                'total_trips' => $totalTrips,
                'avg_eco_score_pct' => (float) round($ecoScore, 2),
                'total_distance_km' => (float) round($totalDistanceTrend, 2),
                'total_co2e_kg' => (float) round($totalCo2eTrend, 4),
                'total_vehicle' => $totalVehicles
            ],
            'summary_trends' => [
                'total_user' => [
                    'change' => (float) $newUsersTrend,
                    'is_direct_diff' => true,
                    'label' => $trendPeriodLabel
                ],
                'total_vehicle' => [
                    'change' => (float) $newVehiclesTrend,
                    'is_direct_diff' => true,
                    'label' => $trendPeriodLabel
                ],
                'total_trips' => [
                    'change' => $this->calculateChange($totalTripsTrend, $totalTripsTrendPrev, true),
                    'is_direct_diff' => true,
                    'label' => $trendPeriodLabel
                ],
                'total_distance_km' => [
                    'change' => $this->calculateChange($totalDistanceTrend, $totalDistanceTrendPrev, true),
                    'is_direct_diff' => true,
                    'label' => $trendCompareLabel
                ],
                'avg_eco_score_pct' => [
                    'change' => $this->calculateChange($ecoScoreTrend, $ecoScoreTrendPrev, true),
                    'is_direct_diff' => true,
                    'label' => $trendCompareLabel
                ],
                'avg_co2_kg' => [
                    'change' => $this->calculateChange($avgCo2Trend, $avgCo2TrendPrev),
                    'is_direct_diff' => false,
                    'label' => $trendCompareLabel
                ],
                'avg_ch4_kg' => [
                    'change' => $this->calculateChange($avgCh4Trend, $avgCh4TrendPrev),
                    'is_direct_diff' => false,
                    'label' => $trendCompareLabel
                ],
                'avg_n2o_kg' => [
                    'change' => $this->calculateChange($avgN2oTrend, $avgN2oTrendPrev),
                    'is_direct_diff' => false,
                    'label' => $trendCompareLabel
                ],
                'total_co2e_kg' => [
                    'change' => $this->calculateChange($totalCo2eTrend, $totalCo2eTrendPrev),
                    'is_direct_diff' => false,
                    'label' => $trendCompareLabel
                ]
            ],
            'total_emissions_kg' => [
                'co2' => [
                    'total' => (float) round($totalCo2 , 2),
                    'diesel' => (float) round($co2Diesel , 2),
                    'bensin' => (float) round($co2Bensin , 2)
                ],
                'ch4' => [
                    'total' => (float) round($totalCh4 , 2),
                    'diesel' => (float) round($ch4Diesel , 2),
                    'bensin' => (float) round($ch4Bensin , 2)
                ],
                'n2o' => [
                    'total' => (float) round($totalN2o , 2),
                    'diesel' => (float) round($n2oDiesel , 2),
                    'bensin' => (float) round($n2oBensin , 2)
                ]
            ],
            'distribution_per_gas_kg' => [
                'co2' => (float) $this->formatNumber($totalCo2 ),
                'ch4' => (float) $this->formatNumber($totalCh4 ),
                'n2o' => (float) $this->formatNumber($totalN2o )
            ],
            'emissions_chart' => $chartData,
            'top_vehicles' => $topVehicles,
            'top_users' => $topUsers
        ]);
    }

    /**
     * Jumlah per hari (per bulan untuk tampilan tahunan) dari awal periode
     * sampai hari ini; hari tanpa data berisi nol.
     */
    private function summarySeries($period, Carbon $start, Carbon $end, callable $trackings): array
    {
        $monthly = $period === 'yearly';
        $key = fn (string $day) => $monthly ? substr($day, 0, 7) : substr($day, 0, 10);

        $buckets = [];
        for ($day = $start->copy()->startOfDay(); $day <= $end; $monthly ? $day->addMonthNoOverflow() : $day->addDay()) {
            $buckets[$key($day->toDateString())] = 0.0;
        }

        $fill = function ($rows, string $column) use ($buckets, $key) {
            foreach ($rows as $row) {
                $bucket = $key((string) $row->day);
                if (array_key_exists($bucket, $buckets)) {
                    $buckets[$bucket] += (float) $row->{$column};
                }
            }

            return array_map(fn ($value) => round($value, 2), array_values($buckets));
        };
        $perDay = fn ($query, string $sums = '') => $query
            ->selectRaw('DATE(created_at) as day, COUNT(*) as total'.$sums)
            ->groupByRaw('DATE(created_at)')
            ->toBase()
            ->get();

        $trips = $perDay($trackings($start, $end), ', SUM(distance) as distance, SUM(co2) as co2');
        $counts = $fill($trips, 'total');

        return [
            'total_trips' => $counts,
            'total_distance_km' => $fill($trips, 'distance'),
            // Rata-rata per perjalanan; null pada hari tanpa perjalanan.
            'avg_co2_kg' => array_map(
                fn ($sum, $count) => $count > 0 ? round($sum / $count, 4) : null,
                $fill($trips, 'co2'),
                $counts
            ),
            'total_user' => $fill(
                $perDay(User::where('role', 'user')->whereBetween('created_at', [$start, $end])),
                'total'
            ),
            'total_vehicle' => $fill(
                $perDay(Vehicle::whereBetween('created_at', [$start, $end])),
                'total'
            ),
        ];
    }

    /**
     * Memproses Grafik menggunakan Eloquent
     */
    private function getChartDataEloquent($period, $date, $getBensinQuery, $getDieselQuery)
    {
        $chartData = [
            'labels' => [],
            'datasets' => [
                'co2' => ['diesel' => [], 'bensin' => []],
                'ch4' => ['diesel' => [], 'bensin' => []],
                'n2o' => ['diesel' => [], 'bensin' => []],
            ]
        ];

        if ($period === 'yearly') {

            $currentYear = $date->year;

            $startYear = max($currentYear - 2, $currentYear - 2);
            $endYear = $startYear + 2;

            for ($year = $startYear; $year <= $endYear; $year++) {

                $yearStart = $date->copy()->year($year)->startOfYear();
                $yearEnd = $date->copy()->year($year)->endOfYear();

                $chartData['labels'][] = (string) $year;

                $this->appendPeriodStatsEloquent(
                    $yearStart,
                    $yearEnd,
                    $chartData,
                    $getBensinQuery,
                    $getDieselQuery
                );
            }

        } elseif ($period === 'monthly') {

            // 3 bulan terakhir, rolling relatif ke sekarang (bukan "bulan
            // ke-N dalam tahun ini") supaya bulan berjalan selalu ikut
            // masuk walau baru masuk awal tahun.
            for ($i = 2; $i >= 0; $i--) {
                $monthStart = $date->copy()->startOfMonth()->subMonths($i);
                $monthEnd = $monthStart->copy()->endOfMonth();

                $chartData['labels'][] = $monthStart->translatedFormat('F Y');

                $this->appendPeriodStatsEloquent(
                    $monthStart,
                    $monthEnd,
                    $chartData,
                    $getBensinQuery,
                    $getDieselQuery
                );
            }

        } else {

            // weekly: 3 minggu terakhir, rolling relatif ke sekarang (bukan
            // "minggu ke-N dalam bulan ini") supaya minggu berjalan selalu
            // ikut masuk walau baru masuk awal bulan.
            for ($i = 2; $i >= 0; $i--) {
                $weekStart = $date->copy()->startOfWeek()->subWeeks($i);
                $weekEnd = $weekStart->copy()->endOfWeek();

                $chartData['labels'][] = "Minggu " . (3 - $i);

                $this->appendPeriodStatsEloquent(
                    $weekStart,
                    $weekEnd,
                    $chartData,
                    $getBensinQuery,
                    $getDieselQuery
                );
            }
        }

        return $chartData;
    }

    /**
     * Menjalankan query aggregate per interval waktu menggunakan Eloquent Sum()
     */
    private function appendPeriodStatsEloquent($start, $end, &$chartData, $getBensinQuery, $getDieselQuery)
    {
        $co2Bensin = ($getBensinQuery($start, $end)->sum('co2') ?? 0) ;
        $ch4Bensin = ($getBensinQuery($start, $end)->sum('ch4') ?? 0) ;
        $n2oBensin = ($getBensinQuery($start, $end)->sum('n2o') ?? 0) ;

        $co2Diesel = ($getDieselQuery($start, $end)->sum('co2') ?? 0) ;
        $ch4Diesel = ($getDieselQuery($start, $end)->sum('ch4') ?? 0) ;
        $n2oDiesel = ($getDieselQuery($start, $end)->sum('n2o') ?? 0) ;

        $chartData['datasets']['co2']['diesel'][] = (float) round($co2Diesel, 2);
        $chartData['datasets']['co2']['bensin'][] = (float) round($co2Bensin, 2);
        
        $chartData['datasets']['ch4']['diesel'][] = (float) round($ch4Diesel, 2);
        $chartData['datasets']['ch4']['bensin'][] = (float) round($ch4Bensin, 2);
        
        $chartData['datasets']['n2o']['diesel'][] = (float) round($n2oDiesel, 2);
        $chartData['datasets']['n2o']['bensin'][] = (float) round($n2oBensin, 2);
    }

    public function users(Request $request)
    {
        // Superadmin melihat user & admin; admin biasa hanya melihat user.
        // Akun superadmin sendiri tidak pernah ditampilkan di list manapun.
        $visibleRoles = $request->user()->role === 'superadmin'
            ? ['user', 'admin']
            : ['user'];

        // withCount('vehicles') alih-alih $user->vehicles()->count() di
        // dalam map() di bawah - yang terakhir memicu satu query TERPISAH
        // per user (N+1 nyata untuk N user cocok, bukan cuma teori).
        $users = User::whereIn('role', $visibleRoles)
            ->withCount('vehicles')
            ->get();

        $userIds = $users->pluck('id')->all();

        // Login TERAKHIR tiap user - diambil terpisah lewat satu query
        // GROUP BY (bukan N+1 per user) dari login_logs, karena bisa ada
        // banyak baris log per user (satu per event login). Dipakai untuk
        // sort "Login Terbaru"/"Login Terlama" di sisi Flutter.
        $lastLoginByUserId = \App\Models\LoginLog::whereIn('user_id', $userIds)
            ->selectRaw('user_id, MAX(logged_in_at) as last_login_at')
            ->groupBy('user_id')
            ->pluck('last_login_at', 'user_id');

        // Emisi/jarak/jumlah trip per user dihitung DI DATABASE lewat satu
        // query GROUP BY (lihat aggregateTrackingStatsByUserId) - bukan
        // eager-load seluruh baris chem_trackings lalu dijumlah di PHP
        // seperti sebelumnya, yang beban query & memori-nya bertambah
        // seiring makin banyak trip tiap user.
        $statsByUserId = $this->aggregateTrackingStatsByUserId($userIds);
        $baselineByUserId = $this->baselineByUserId($userIds);
        $onlineUserIds = $this->onlineUserIds($userIds);

        // Hitung Summary Cards
        $totalUser = $users->count();
        // Asumsi ada kolom 'is_active' bertipe boolean (default true)
        $userAktif = $users->where('is_active', true)->count();
        $userNonaktif = $users->where('is_active', false)->count();

        // Mapping data untuk List User
        $data = $users->map(function ($user) use ($lastLoginByUserId, $statsByUserId, $baselineByUserId, $onlineUserIds) {
            $stats = $statsByUserId->get($user->id);

            $totalCo2 = $stats->total_co2 ?? 0.0;
            $totalCh4 = $stats->total_ch4 ?? 0.0;
            $totalN2o = $stats->total_n2o ?? 0.0;
            $totalDistance = $stats->total_distance ?? 0.0;
            $totalPerjalanan = $stats->trip_count ?? 0;

            // Total_e adalah kombinasi LINEAR dari total co2/ch4/n2o (bukan
            // rata-rata/non-linear), jadi menjumlah per-trip lalu
            // dikombinasikan (cara lama) matematis IDENTIK dengan
            // mengombinasikan tiga total yang sudah dijumlah DB (cara baru).
            $totalE = ($totalCh4 * 27.2) + ($totalN2o * 273) + ($totalCo2 * 0.1);
            $totalBaseline = $baselineByUserId[$user->id] ?? 0.0;

            return [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'photo' => $user->photo,
                'role' => $user->role,
                'is_active' => (bool) $user->is_active,
                'is_online' => in_array($user->id, $onlineUserIds, true),
                'created_at' => $user->created_at?->toIso8601String(),
                'last_login_at' => isset($lastLoginByUserId[$user->id])
                    ? Carbon::parse($lastLoginByUserId[$user->id])->toIso8601String()
                    : null,
                'stats' => [
                    'co2_kg' => round($totalCo2, 1),
                    'ch4_kg' => round($totalCh4, 1),
                    'n2o_kg' => round($totalN2o, 1),
                    'distance_km' => round($totalDistance, 1),
                    'eco_score_pct' => round($this->calculateEcoScore($totalE, $totalBaseline), 1),
                    'vehicle_count' => $user->vehicles_count,
                    'trip_count' => $totalPerjalanan
                ]
            ];
        });

        return response()->json([
            'summary' => [
                'total_user' => $totalUser,
                'active_user' => $userAktif,
                'inactive_user' => $userNonaktif,
            ],
            'data' => $data
        ]);
    }

    /**
     * Total co2/ch4/n2o/distance/trip_count per user, dihitung DI DATABASE
     * lewat satu query GROUP BY - dipakai bersama oleh users() dan
     * searchUsers() supaya keduanya tidak perlu eager-load seluruh baris
     * chem_trackings ke PHP hanya untuk dijumlah.
     *
     * @param  array<int>  $userIds
     * @return \Illuminate\Support\Collection keyed by user_id
     */
    /**
     * User yang SEDANG login (punya minimal satu baris login_logs yang
     * token_id-nya masih ada di personal_access_tokens, lihat
     * AuthController::completeLogin()/logout() dan
     * AdminSecurityController::sessions() - definisi "aktif" yang sama
     * persis dipakai di sana) - BEDA dari kolom is_active di tabel users
     * (status akun diaktifkan/dinonaktifkan admin, independen dari sedang
     * login atau tidak). Dipakai kolom "Status" di tab "Pengguna Sistem"
     * (Keamanan & Akses), supaya "Aktif" di sana berarti sungguh-sungguh
     * sedang online, bukan sekadar akun belum dinonaktifkan.
     *
     * @param  array<int>  $userIds
     * @return array<int> user_id yang sedang punya sesi aktif
     */
    private function onlineUserIds(array $userIds): array
    {
        return \App\Models\LoginLog::whereIn('user_id', $userIds)
            ->whereNotNull('token_id')
            ->whereExists(function ($query) {
                $query->selectRaw('1')
                    ->from('personal_access_tokens')
                    ->whereColumn('personal_access_tokens.id', 'login_logs.token_id');
            })
            ->distinct()
            ->pluck('user_id')
            ->all();
    }

    private function aggregateTrackingStatsByUserId(array $userIds)
    {
        return ChemTracking::whereIn('user_id', $userIds)
            ->selectRaw(
                'user_id, ' .
                'SUM(co2) as total_co2, ' .
                'SUM(ch4) as total_ch4, ' .
                'SUM(n2o) as total_n2o, ' .
                'SUM(distance) as total_distance, ' .
                'COUNT(*) as trip_count, ' .
                'COUNT(DISTINCT vehicle_id) as vehicle_count'
            )
            ->groupBy('user_id')
            ->get()
            ->keyBy('user_id');
    }

    /**
     * Baseline eco score per user - SUM(distance * faktor bensin/diesel).
     * Faktornya bergantung pada fuel_type KENDARAAN di tiap trip (bukan
     * kolom di chem_trackings sendiri), jadi butuh join ke vehicles dan
     * tidak bisa masuk ke aggregateTrackingStatsByUserId() di atas.
     *
     * @param  array<int>  $userIds
     * @return \Illuminate\Support\Collection<int, float> keyed by user_id
     */
    private function baselineByUserId(array $userIds)
    {
        return ChemTracking::whereIn('chem_trackings.user_id', $userIds)
            ->join('vehicles', 'chem_trackings.vehicle_id', '=', 'vehicles.id')
            ->selectRaw(
                'chem_trackings.user_id, ' .
                'SUM(chem_trackings.distance * (CASE ' .
                "WHEN LOWER(vehicles.fuel_type) LIKE '%diesel%' OR LOWER(vehicles.fuel_type) LIKE '%solar%' THEN 5.83 " .
                'ELSE 2.11 END)) as total_baseline'
            )
            ->groupBy('chem_trackings.user_id')
            ->pluck('total_baseline', 'chem_trackings.user_id');
    }

    /**
     * Fungsi untuk update status (Aktif / Nonaktif) User
     */
    public function updateUserStatus(Request $request, $id)
    {
        $request->validate([
            'is_active' => 'required|boolean'
        ]);

        $caller = $request->user();
        $target = User::find($id);

        if (!$target) {
            return response()->json([
                'success' => false,
                'message' => 'User dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        // Superadmin tidak pernah bisa diubah statusnya lewat endpoint ini.
        if ($target->role === 'superadmin') {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat mengubah status superadmin.'
            ], 403);
        }

        // Admin biasa hanya boleh mengubah status user, bukan sesama admin.
        if ($caller->role === 'admin' && $target->role !== 'user') {
            return response()->json([
                'success' => false,
                'message' => 'Admin hanya dapat mengubah status user.'
            ], 403);
        }

        $target->is_active = $request->is_active;
        $target->save();

        if (! $target->is_active) {
            $target->tokens()->delete();
        }

        $this->activityLogs->record(
            $caller,
            ActivityLog::TYPE_USER_UPDATE,
            ($target->is_active ? 'Mengaktifkan' : 'Menonaktifkan').' akun pengguna '.$target->user_name,
            $request,
        );

        return response()->json([
            'success' => true,
            'message' => 'Status berhasil diperbarui.',
            'data' => [
                'id' => $target->id,
                'is_active' => (bool) $target->is_active
            ]
        ]);
    }

    /**
     * Promosi user menjadi admin, atau demosi admin kembali menjadi user.
     * Hanya superadmin yang bisa mengakses (dijaga middleware 'superadmin'
     * di routes/api.php), ditambah pengecekan target di sini sebagai
     * pertahanan berlapis.
     */
    public function updateUserRole(Request $request, $id)
    {
        $request->validate([
            'role' => 'required|in:user,admin',
        ]);

        $target = User::find($id);

        if (!$target) {
            return response()->json([
                'success' => false,
                'message' => 'User dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($target->role === 'superadmin') {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat mengubah role superadmin.'
            ], 403);
        }

        $target->role = $request->role;
        $target->save();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_USER_UPDATE,
            'Mengubah role pengguna '.$target->user_name.' menjadi '.$target->role,
            $request,
        );

        return response()->json([
            'success' => true,
            'message' => $request->role === 'admin'
                ? 'User berhasil dijadikan admin.'
                : 'Admin berhasil dijadikan user biasa.',
            'data' => [
                'id' => $target->id,
                'role' => $target->role,
            ],
        ]);
    }

    /**
     * Riwayat login (kapan & dari mana) untuk satu user - dipakai tombol
     * "Lihat" di manajemen user admin. Mengikuti aturan visibilitas yang
     * sama dengan endpoint users() lainnya: superadmin bisa lihat log user
     * & admin, admin biasa hanya bisa lihat log user (bukan sesama admin
     * atau superadmin).
     */
    public function userLoginLogs(Request $request, $id)
    {
        $caller = $request->user();
        $target = User::find($id);

        if (!$target) {
            return response()->json([
                'message' => 'User dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($target->role === 'superadmin') {
            return response()->json([
                'message' => 'Tidak dapat melihat riwayat login superadmin.'
            ], 403);
        }

        if ($caller->role === 'admin' && $target->role !== 'user') {
            return response()->json([
                'message' => 'Admin hanya dapat melihat riwayat login user.'
            ], 403);
        }

        $perPage = Pagination::perPage($request);

        $paginated = \App\Models\LoginLog::where('user_id', $target->id)
            ->orderByDesc('logged_in_at')
            ->paginate($perPage);

        $locationCache = [];
        $data = collect($paginated->items())->map(function ($log) use (&$locationCache) {
            $ip = $log->ip_address;
            if ($ip !== null && ! array_key_exists($ip, $locationCache)) {
                $locationCache[$ip] = $this->locationForLoginLog($log);
            }

            return [
                'id' => $log->id,
                'ip_address' => $ip,
                'location' => $ip !== null ? $locationCache[$ip] : $log->location,
                'user_agent' => $log->user_agent,
                'logged_in_at' => $log->logged_in_at->toIso8601String(),
                'logged_in_at_label' => $log->logged_in_at->format('d M Y, H:i'),
            ];
        });

        return response()->json([
            'user' => [
                'id' => $target->id,
                'name' => $target->name,
                'email' => $target->email,
            ],
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }

    /** Keep the admin response aligned with the account owner's history. */
    private function locationForLoginLog(\App\Models\LoginLog $log): ?string
    {
        if ($log->location !== null) {
            return $log->location;
        }

        $location = $this->loginActivityLocations->resolve($log->ip_address);
        if ($location !== null) {
            $log->forceFill(['location' => $location])->save();
        }

        return $location;
    }

    /**
     * Riwayat perjalanan (per-trip) satu user, dipakai untuk detail emisi
     * yang muncul saat baris user di-expand pada halaman admin. Hanya
     * berlaku untuk user biasa - detail ini tidak relevan/tidak diizinkan
     * untuk baris admin maupun superadmin.
     */
    public function userTrips(Request $request, $id)
    {
        $caller = $request->user();
        $target = User::find($id);

        if (! $target) {
            return response()->json([
                'message' => 'User dengan ID tersebut tidak ditemukan.',
            ], 404);
        }

        if ($target->role !== 'user') {
            return response()->json([
                'message' => 'Detail emisi hanya tersedia untuk user biasa.',
            ], 403);
        }

        if ($caller->role === 'admin' && $target->role !== 'user') {
            return response()->json([
                'message' => 'Admin hanya dapat melihat detail emisi user.',
            ], 403);
        }

        $trackings = $target->chemTrackings()
            ->with('vehicle')
            ->latest('created_at')
            ->limit(200)
            ->get();

        $data = $trackings->map(function ($t) {
            return [
                'id' => $t->id,
                'date' => optional($t->created_at)->toDateString(),
                'start_location_name' => $t->start_location_name,
                'end_location_name' => $t->end_location_name,
                'vehicle_name' => $t->vehicle?->vehicle_name,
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

    public function searchUsers(Request $request)
    {
        // Hanya menerima filter 'q' (pencarian nama/email) dari mobile
        $queryStr = $request->query('q');

        // Superadmin melihat user & admin; admin biasa hanya melihat user.
        $visibleRoles = $request->user()->role === 'superadmin'
            ? ['user', 'admin']
            : ['user'];

        // Mengambil data user berdasarkan role dan pencarian - TIDAK lagi
        // eager-load chemTrackings.vehicle di sini, lihat
        // aggregateTrackingStatsByUserId()/baselineByUserId() di bawah.
        $users = User::whereIn('role', $visibleRoles)
            ->where(function ($q) use ($queryStr) {
                if (!empty($queryStr)) {
                    $q->where('name', 'LIKE', "%$queryStr%")
                      ->orWhere('email', 'LIKE', "%$queryStr%");
                }
            })
            ->get();

        $userIds = $users->pluck('id')->all();

        // Sama seperti di users() - login terakhir per user lewat satu query
        // GROUP BY, dipakai untuk sort "Login Terbaru"/"Login Terlama" di
        // Flutter tetap berfungsi setelah hasil pencarian ini.
        $lastLoginByUserId = \App\Models\LoginLog::whereIn('user_id', $userIds)
            ->selectRaw('user_id, MAX(logged_in_at) as last_login_at')
            ->groupBy('user_id')
            ->pluck('last_login_at', 'user_id');

        // Emisi/jarak/jumlah trip/jumlah kendaraan terpakai per user lewat
        // query GROUP BY (sama seperti di users()) - bukan eager-load
        // seluruh baris chem_trackings lalu dijumlah di PHP.
        $statsByUserId = $this->aggregateTrackingStatsByUserId($userIds);
        $baselineByUserId = $this->baselineByUserId($userIds);
        $onlineUserIds = $this->onlineUserIds($userIds);

        // Hitung Summary Cards dari hasil pencarian
        $totalUser = $users->count();
        $userAktif = $users->where('is_active', true)->count();
        $userNonaktif = $users->where('is_active', false)->count();

        // Mapping data list user agar formatnya sama dengan response dari fungsi users()
        $data = $users->map(function ($user) use ($lastLoginByUserId, $statsByUserId, $baselineByUserId, $onlineUserIds) {
            $stats = $statsByUserId->get($user->id);

            $totalCo2 = $stats->total_co2 ?? 0.0;
            $totalCh4 = $stats->total_ch4 ?? 0.0;
            $totalN2o = $stats->total_n2o ?? 0.0;
            $totalDistance = $stats->total_distance ?? 0.0;
            $totalPerjalanan = $stats->trip_count ?? 0;
            $totalKendaraan = $stats->vehicle_count ?? 0;

            // Kombinasi linear dari total co2/ch4/n2o - lihat catatan di users().
            $totalE = ($totalCh4 * 27.2) + ($totalN2o * 273) + ($totalCo2 * 0.1);
            $totalBaseline = $baselineByUserId[$user->id] ?? 0.0;

            return [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'photo' => $user->photo,
                'role' => $user->role,
                'is_active' => (bool) $user->is_active,
                'is_online' => in_array($user->id, $onlineUserIds, true),
                'created_at' => $user->created_at?->toIso8601String(),
                'last_login_at' => isset($lastLoginByUserId[$user->id])
                    ? Carbon::parse($lastLoginByUserId[$user->id])->toIso8601String()
                    : null,
                'stats' => [
                    'co2_kg' => round($totalCo2, 1),
                    'ch4_kg' => round($totalCh4, 1),
                    'n2o_kg' => round($totalN2o, 1),
                    'distance_km' => round($totalDistance, 1),
                    'eco_score_pct' => round($this->calculateEcoScore($totalE, $totalBaseline), 1),
                    'vehicle_count' => $totalKendaraan,
                    'trip_count' => $totalPerjalanan
                ]
            ];
        });

        // Mengembalikan format JSON yang sama persis dengan UserManagementResponse model
        return response()->json([
            'summary' => [
                'total_user' => $totalUser,
                'active_user' => $userAktif,
                'inactive_user' => $userNonaktif,
            ],
            'data' => $data
        ]);
    }

    function delete(Request $request)
    {
        $caller = $request->user();
        $target = User::find($request->id);

        if (!$target) {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat menemukan user.'
            ], 404);
        }

        if ($target->role === 'superadmin') {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat menghapus akun superadmin.'
            ], 403);
        }

        if ($target->id === $caller->id) {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat menghapus akun sendiri.'
            ], 403);
        }

        // Admin biasa hanya boleh menghapus akun user, bukan sesama admin.
        if ($caller->role === 'admin' && $target->role !== 'user') {
            return response()->json([
                'success' => false,
                'message' => 'Admin hanya dapat menghapus akun user.'
            ], 403);
        }

        $targetUserName = $target->user_name;
        $target->tokens()->delete();
        $target->delete();

        $this->activityLogs->record(
            $caller,
            ActivityLog::TYPE_USER_DELETE,
            'Menghapus akun pengguna '.$targetUserName,
            $request,
        );

        return response()->json([
            'success' => true,
            'message' => 'User berhasil dihapus',
        ]);
    }

    function getTrendDataForHistory($period, $date, $vehicleId = null)
    {
        $trend = [];
        $baseQuery = ChemTracking::query();
        if ($vehicleId) {
            $baseQuery->where('vehicle_id', $vehicleId);
        }

        if ($period === '7days') {
            $monthStart = $date->copy()->startOfMonth();
            for ($w = 1; $w <= 4; $w++) {
                $pStart = $monthStart->copy()->addDays(($w - 1) * 7);
                if ($w === 4) {
                    $pEnd = $monthStart->copy()->endOfMonth();
                } else {
                    $pEnd = $pStart->copy()->addDays(6)->endOfDay();
                }

                $val = (clone $baseQuery)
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
            } else {
                // Rolling 7-day windows for default/7days
                $pEnd = $currentDate->subDays($i * 7)->endOfDay();
                $pStart = $pEnd->copy()->subDays(6)->startOfDay();
                $label = $pStart->format('d/m');
            }

            $val = (clone $baseQuery)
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

    private function getPeriodRange($period)
    {
        $date = Carbon::now();
        $end = $date->copy()->endOfDay();
        $start = null;
        $prevEnd = null;
        $prevStart = null;
        $periodDays = 0;

        if ($period === '7days') {
            $dayOfMonth = $date->day;
            $monthStart = $date->copy()->startOfMonth();
            if ($dayOfMonth <= 7) {
                $start = $monthStart;
                $end = $start->copy()->addDays(6)->endOfDay();
            } elseif ($dayOfMonth <= 14) {
                $start = $monthStart->copy()->addDays(7);
                $end = $start->copy()->addDays(6)->endOfDay();
            } elseif ($dayOfMonth <= 21) {
                $start = $monthStart->copy()->addDays(14);
                $end = $start->copy()->addDays(6)->endOfDay();
            } else {
                $start = $monthStart->copy()->addDays(21);
                $end = $monthStart->copy()->endOfMonth();
            }
            $periodDays = $start->diffInDays($end) + 1;
            
            $prevEnd = $start->copy()->subSecond();
            $prevStart = $prevEnd->copy()->subDays($periodDays - 1)->startOfDay();
        } elseif ($period === 'monthly') {
            $start = $date->copy()->startOfMonth();
            $periodDays = $date->daysInMonth;
            
            $prevStart = $date->copy()->subMonth()->startOfMonth();
            $prevEnd = $date->copy()->subMonth()->endOfMonth();
        } elseif ($period === 'yearly') {
            $start = $date->copy()->startOfYear();
            $end = $date->copy()->endOfYear();
            $periodDays = 365;
            
            $prevStart = $date->copy()->subYear()->startOfYear();
            $prevEnd = $date->copy()->subYear()->endOfYear();
        } else {
            // Default 7days
            $start = $date->copy()->subDays(6)->startOfDay();
            $periodDays = 7;
            
            $prevEnd = $start->copy()->subSecond();
            $prevStart = $prevEnd->copy()->subDays(6)->startOfDay();
        }

        return [$start, $end, $prevStart, $prevEnd, $periodDays];
    }

    private function calculateChange($current, $previous, $isDirectDiff = false)
    {
        if ($isDirectDiff) {
            return round($current - $previous, 2);
        }

        // Pembanding di bawah 0,005 tampil sebagai 0,00 di layar, jadi dianggap
        // "belum ada pembanding". Tanpa batas ini pembanding nyaris-nol (mis. satu
        // perjalanan sangat kecil minggu lalu) menghasilkan persentase absurd
        // seperti +390.859.226%.
        if (abs((float) $previous) < 0.005) {
            return $current > 0 ? 100.0 : 0.0;
        }

        return round((($current - $previous) / $previous) * 100, 2);
    }

    private function calculateEcoScore($totalE, $totalBaseline)
    {
        if ($totalBaseline <= 0) return 100;
        return max(0, min(100, 100 * (1 - ($totalE / $totalBaseline))));
    }

    private function formatNumber($value)
    {
        $value = (float) $value;
        if ($value >= 1000) {
            return number_format($value , 1, '.', '') . 'K';
        }
        return number_format($value, 1, '.', '');
    }
}
