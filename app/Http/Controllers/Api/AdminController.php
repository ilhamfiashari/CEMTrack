<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminController extends Controller
{
    // Jumlah hari tidak aktif untuk dianggap churn.
    const CHURN_DAYS = 60;

    // Batas emisi tinggi (dalam gram) untuk klasifikasi high emission user.
    const HIGH_EMISSION_THRESHOLD = 50000; // 50kg dalam gram

    public function dashboard(Request $request)
    {
        // 1. Filter hanya mengambil period (default: weekly)
        $period = $request->query('period', 'weekly');
        $vehicleId = $request->query('vehicle_id');
        $date = Carbon::now();

        // 2. Tentukan Start & End khusus untuk Summary Cards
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
            $totalRaw = ($v->chem_trackings_sum_co2 ?? 0) + 
                        ($v->chem_trackings_sum_ch4 ?? 0) + 
                        ($v->chem_trackings_sum_n2o ?? 0);
            
            $tripCount = $v->chem_trackings_count ?? 0;
            $avgRaw = $tripCount > 0 ? ($totalRaw / $tripCount) : 0;

            return [
                'name' => $v->vehicle_name,
                'photo' => $v->photo,
                'total_emission_kg' => (float) round($totalRaw / 1000, 2),
                'co2e_avg_kg' => (float) round($avgRaw / 1000, 2),
            ];
        })->sortByDesc('total_emission_kg')->take(5)->values();


        // ========================================================================
        // 4. DATA GRAFIK (TERKENA FILTER PERIOD)
        // ========================================================================
        $chartData = $this->getChartDataEloquent($period, $date, $getBensinQuery, $getDieselQuery);

        return response()->json([
            'summary_cards' => [
                'total_user' => $totalUsers,
                'avg_co2_kg' => (float) round($avgCo2 / 1000, 2),
                'avg_ch4_kg' => (float) round($avgCh4 / 1000, 2),
                'avg_n2o_kg' => (float) round($avgN2o / 1000, 2),
                'avg_distance_km' => (float) round($avgDistance, 2),
                'total_trips' => $totalTrips,
                'avg_eco_score_pct' => (float) round($ecoScore, 2)
            ],
            'total_emissions_kg' => [
                'co2' => [
                    'total' => (float) round($totalCo2 / 1000, 2),
                    'diesel' => (float) round($co2Diesel / 1000, 2),
                    'bensin' => (float) round($co2Bensin / 1000, 2)
                ],
                'ch4' => [
                    'total' => (float) round($totalCh4 / 1000, 2),
                    'diesel' => (float) round($ch4Diesel / 1000, 2),
                    'bensin' => (float) round($ch4Bensin / 1000, 2)
                ],
                'n2o' => [
                    'total' => (float) round($totalN2o / 1000, 2),
                    'diesel' => (float) round($n2oDiesel / 1000, 2),
                    'bensin' => (float) round($n2oBensin / 1000, 2)
                ]
            ],
            'distribution_per_gas_kg' => [
                'co2' => (double) $this->formatNumber($totalCo2 / 1000),
                'ch4' => (double) $this->formatNumber($totalCh4 / 1000),
                'n2o' => (double) $this->formatNumber($totalN2o / 1000)
            ],
            'emissions_chart' => $chartData,
            'top_vehicles' => $topVehicles
        ]);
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

                $chartData['labels'][] = $year;

                $this->appendPeriodStatsEloquent(
                    $yearStart,
                    $yearEnd,
                    $chartData,
                    $getBensinQuery,
                    $getDieselQuery
                );
            }

        } elseif ($period === 'monthly') {

            $currentMonth = $date->month;

            if ($currentMonth <= 3) {
                $startMonth = 1;
                $endMonth = 3;
            } else {
                $startMonth = $currentMonth - 2;
                $endMonth = $currentMonth;
            }

            for ($month = $startMonth; $month <= $endMonth; $month++) {

                $monthStart = $date->copy()->month($month)->startOfMonth();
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

            // weekly
            $currentWeek = $date->weekOfMonth;

            if ($currentWeek <= 3) {
                $startWeek = 1;
                $endWeek = 3;
            } else {
                $startWeek = $currentWeek - 2;
                $endWeek = $currentWeek;
            }

            for ($week = $startWeek; $week <= $endWeek; $week++) {

                $weekStart = $date->copy()
                    ->startOfMonth()
                    ->startOfWeek()
                    ->addWeeks($week - 1);

                $weekEnd = $weekStart->copy()->endOfWeek();

                $chartData['labels'][] = "Minggu {$week}";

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
        $co2Bensin = ($getBensinQuery($start, $end)->sum('co2') ?? 0) / 1000;
        $ch4Bensin = ($getBensinQuery($start, $end)->sum('ch4') ?? 0) / 1000;
        $n2oBensin = ($getBensinQuery($start, $end)->sum('n2o') ?? 0) / 1000;

        $co2Diesel = ($getDieselQuery($start, $end)->sum('co2') ?? 0) / 1000;
        $ch4Diesel = ($getDieselQuery($start, $end)->sum('ch4') ?? 0) / 1000;
        $n2oDiesel = ($getDieselQuery($start, $end)->sum('n2o') ?? 0) / 1000;

        $chartData['datasets']['co2']['diesel'][] = (float) round($co2Diesel, 2);
        $chartData['datasets']['co2']['bensin'][] = (float) round($co2Bensin, 2);
        
        $chartData['datasets']['ch4']['diesel'][] = (float) round($ch4Diesel, 2);
        $chartData['datasets']['ch4']['bensin'][] = (float) round($ch4Bensin, 2);
        
        $chartData['datasets']['n2o']['diesel'][] = (float) round($n2oDiesel, 2);
        $chartData['datasets']['n2o']['bensin'][] = (float) round($n2oBensin, 2);
    }

    public function users(Request $request)
    {
        $period = $request->query('period', '7days');
        $vehicleId = $request->query('vehicle_id');
        $perPage = $request->query('per_page', 10);

        [$start, $end] = $this->getPeriodRange($period);

        $users = User::where('role', 'user')
            ->with(['chemTrackings' => function ($query) use ($start, $end, $vehicleId) {
                $query->whereBetween('created_at', [$start, $end])
                    ->with('vehicle');
                if ($vehicleId) {
                    $query->where('vehicle_id', $vehicleId);
                }
            }])
            ->paginate($perPage);

        $data = collect($users->items())->map(function ($user) {
            $totalCo2 = $user->chemTrackings->sum('co2');
            $totalDistance = $user->chemTrackings->sum('distance');

            $totalE = $user->chemTrackings->sum(function($t) {
                return ($t->ch4 * 27.2) + ($t->n2o * 273) + ($t->co2 * 0.1);
            });
            $totalBaseline = $user->chemTrackings->sum(function($t) {
                $isDiesel = str_contains(strtolower($t->vehicle?->fuel_type ?? ''), 'solar');
                return $t->distance * ($isDiesel ? 5.83 : 2.11);
            });

            return [
                'name' => $user->name,
                'email' => $user->email,
                'total_co2_kg' => $this->formatNumber($totalCo2 / 1000),
                'total_distance_km' => $this->formatNumber($totalDistance),
                'eco_score' => $this->formatNumber($this->calculateEcoScore($totalE, $totalBaseline))
            ];
        });

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $users->currentPage(),
                'per_page' => $users->perPage(),
                'total' => $users->total(),
                'last_page' => $users->lastPage()
            ]
        ]);
    }

    public function searchUsers(Request $request)
    {
        $queryStr = $request->query('q');
        $period = $request->query('period', '7days');
        $vehicleId = $request->query('vehicle_id');

        [$start, $end] = $this->getPeriodRange($period);

        $users = User::where('role', 'user')
            ->where(function ($q) use ($queryStr) {
                $q->where('name', 'LIKE', "%$queryStr%")
                  ->orWhere('email', 'LIKE', "%$queryStr%");
            })
            ->with(['chemTrackings' => function ($query) use ($start, $end, $vehicleId) {
                $query->whereBetween('created_at', [$start, $end])
                    ->with('vehicle');
                if ($vehicleId) {
                    $query->where('vehicle_id', $vehicleId);
                }
            }])
            ->limit(20)
            ->get();

        $data = $users->map(function ($user) {
            $totalCo2 = $user->chemTrackings->sum('co2');
            $totalDistance = $user->chemTrackings->sum('distance');

            $totalE = $user->chemTrackings->sum(function($t) {
                return ($t->ch4 * 27.2) + ($t->n2o * 273) + ($t->co2 * 0.1);
            });
            $totalBaseline = $user->chemTrackings->sum(function($t) {
                $isDiesel = str_contains(strtolower($t->vehicle?->fuel_type ?? ''), 'solar');
                return $t->distance * ($isDiesel ? 5.83 : 2.11);
            });

            return [
                'name' => $user->name,
                'email' => $user->email,
                'total_co2_kg' => $this->formatNumber($totalCo2 / 1000),
                'total_distance_km' => $this->formatNumber($totalDistance),
                'eco_score' => $this->formatNumber($this->calculateEcoScore($totalE, $totalBaseline))
            ];
        });

        return response()->json(['data' => $data]);
    }

    private function getSummary()
    {
        $totalUsers = User::where('role', 'user')->count();
        $activeUsers = ChemTracking::distinct('user_id')->count('user_id');
        $totalEmissions = ChemTracking::sum('co2');

        return [
            'total_users' => $this->formatNumber($totalUsers),
            'active_users' => $activeUsers,
            'total_emissions' => $this->formatNumber($totalEmissions / 1000)
        ];
    }

    private function getStats($start, $end, $prevStart, $prevEnd, $vehicleId)
    {
        // Current Stats
        $currQuery = ChemTracking::query()
            ->join('vehicles', 'chemTrackings.vehicle_id', '=', 'vehicles.id')
            ->whereBetween('chemTrackings.created_at', [$start, $end]);
        if ($vehicleId) $currQuery->where('chemTrackings.vehicle_id', $vehicleId);

        $currStats = (clone $currQuery)->select(
            DB::raw('SUM(chemTrackings.co2) as total_co2'),
            DB::raw('COUNT(DISTINCT chemTrackings.user_id) as user_count'),
            DB::raw('AVG(chemTrackings.distance) as avg_distance'),
            DB::raw('SUM((COALESCE(chemTrackings.ch4, 0) * 27.2) + (COALESCE(chemTrackings.n2o, 0) * 273) + (COALESCE(chemTrackings.co2, 0) * 0.1)) as total_e'),
            DB::raw('SUM(CASE WHEN LOWER(vehicles.fuel_type) LIKE "%solar%" THEN chemTrackings.distance * 5.83 ELSE chemTrackings.distance * 2.11 END) as total_baseline')
        )->first();
        
        $currAvgEmission = ($currStats && $currStats->user_count > 0) ? ($currStats->total_co2 / $currStats->user_count) : 0;
        $currNewUsers = User::where('role', 'user')->whereBetween('created_at', [$start, $end])->count();
        $currAvgDistance = $currStats->avg_distance ?? 0;
        $currEcoScore = $this->calculateEcoScore($currStats->total_e ?? 0, $currStats->total_baseline ?? 0);

        // Previous Stats
        $prevQuery = ChemTracking::query()
            ->join('vehicles', 'chemTrackings.vehicle_id', '=', 'vehicles.id')
            ->whereBetween('chemTrackings.created_at', [$prevStart, $prevEnd]);
        if ($vehicleId) $prevQuery->where('chemTrackings.vehicle_id', $vehicleId);

        $prevStats = (clone $prevQuery)->select(
            DB::raw('SUM(chemTrackings.co2) as total_co2'),
            DB::raw('COUNT(DISTINCT chemTrackings.user_id) as user_count'),
            DB::raw('AVG(chemTrackings.distance) as avg_distance'),
            DB::raw('SUM((COALESCE(chemTrackings.ch4, 0) * 27.2) + (COALESCE(chemTrackings.n2o, 0) * 273) + (COALESCE(chemTrackings.co2, 0) * 0.1)) as total_e'),
            DB::raw('SUM(CASE WHEN LOWER(vehicles.fuel_type) LIKE "%solar%" THEN chemTrackings.distance * 5.83 ELSE chemTrackings.distance * 2.11 END) as total_baseline')
        )->first();
        
        $prevAvgEmission = ($prevStats && $prevStats->user_count > 0) ? ($prevStats->total_co2 / $prevStats->user_count) : 0;
        $prevNewUsers = User::where('role', 'user')->whereBetween('created_at', [$prevStart, $prevEnd])->count();
        $prevAvgDistance = $prevStats->avg_distance ?? 0;
        $prevEcoScore = $this->calculateEcoScore($prevStats->total_e ?? 0, $prevStats->total_baseline ?? 0);

        return [
            'avg_emission' => [
                'value' => $this->formatNumber($currAvgEmission / 1000),
                'change' => $this->calculateChange($currAvgEmission, $prevAvgEmission)
            ],
            'new_users' => [
                'value' => (string) $currNewUsers,
                'change' => $this->calculateChange($currNewUsers, $prevNewUsers)
            ],
            'avg_distance' => [
                'value' => $this->formatNumber($currAvgDistance),
                'change' => $this->calculateChange($currAvgDistance, $prevAvgDistance)
            ],
            'eco_score' => [
                'value' => $this->formatNumber($currEcoScore),
                'change' => $this->calculateChange($currEcoScore, $prevEcoScore, true)
            ]
        ];
    }

    private function getDistribution($start, $end, $vehicleId, $periodDays)
    {
        $query = ChemTracking::whereBetween('created_at', [$start, $end]);
        if ($vehicleId) $query->where('vehicle_id', $vehicleId);

        $userEmissions = (clone $query)
            ->select('user_id', DB::raw('SUM(co2) as total_co2'))
            ->groupBy('user_id')
            ->get();

        $totalTrackingUsers = $userEmissions->count();
        $highEmissionCount = $userEmissions->where('total_co2', '>', self::HIGH_EMISSION_THRESHOLD)->count();
        $ecoUsersCount = $userEmissions->where('total_co2', '<', self::HIGH_EMISSION_THRESHOLD)->count();

        $highEmissionPct = $totalTrackingUsers > 0 ? ($highEmissionCount / $totalTrackingUsers * 100) : 0;
        
        $totalTrips = (clone $query)->count();
        $tripsPerDay = $periodDays > 0 ? ($totalTrips / $periodDays) : 0;

        // Churn calculation
        $totalEverTracked = ChemTracking::distinct('user_id')->count('user_id');
        $churnDate = Carbon::now()->subDays(self::CHURN_DAYS);
        
        $activeRecentlyCount = ChemTracking::where('created_at', '>=', $churnDate)
            ->distinct('user_id')
            ->count('user_id');
            
        $churnedCount = $totalEverTracked - $activeRecentlyCount;
        $churnRate = $totalEverTracked > 0 ? ($churnedCount / $totalEverTracked * 100) : 0;

        return [
            'high_emission_users_pct' => $this->formatNumber($highEmissionPct),
            'trips_per_day' => $this->formatNumber($tripsPerDay),
            'eco_users_count' => $ecoUsersCount,
            'churn_rate' => $this->formatNumber($churnRate)
        ];
    }

    private function getAggregatedHistoryData($period, $date, $vehicleId = null)
    {
        $query = ChemTracking::query();
        if ($vehicleId) {
            $query->where('vehicle_id', $vehicleId);
        }

        $subPeriods = 0;
        $start = null;
        $end = null;

        switch ($period) {
            case '7days':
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
                // Default 7 days
                $start = $date->copy()->subDays(6)->startOfDay();
                $end = $date->copy()->endOfDay();
                $subPeriods = 7;
        }

        $trackings = $query->whereBetween('created_at', [$start, $end])->with('vehicle')->get();
        $totalCo2 = $trackings->sum('co2');
        $avgCo2PerDay = $subPeriods > 0 ? $totalCo2 / $subPeriods : 0;
        
        $activeVehiclesCount = $trackings->unique('vehicle_id')->count();
        $trendData = $this->getTrendDataForHistory($period, $date, $vehicleId);
        $emissionsPerVehicle = $this->getEmissionsPerVehicle($trackings, $totalCo2);

        return [
            'period' => $period,
            'total_co2' => $totalCo2,
            'avg_co2_per_day' => round($avgCo2PerDay, 4),
            'active_vehicles' => $activeVehiclesCount,
            'trend_emisi_co2' => $trendData,
            'emisi_per_kendaraan' => $emissionsPerVehicle
        ];
    }

    private function getTrendDataForHistory($period, $date, $vehicleId = null)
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
            $diff = round($current - $previous, 1);
            if ($diff == 0) return '0.0';
            return ($diff > 0 ? '+' : '') . number_format($diff, 1, '.', '');
        }

        if ($previous == 0) {
            return $current > 0 ? '+100.0' : '0.0';
        }

        $change = round((($current - $previous) / $previous) * 100, 1);
        if ($change == 0) return '0.0';
        return ($change > 0 ? '+' : '') . number_format($change, 1, '.', '');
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
            return number_format($value / 1000, 1, '.', '') . 'K';
        }
        return number_format($value, 1, '.', '');
    }
}
