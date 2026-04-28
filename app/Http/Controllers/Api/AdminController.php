<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ChemTracking;
use App\Models\User;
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
        $period = $request->query('period', '7days');
        $vehicleId = $request->query('vehicle_id');

        [$start, $end, $prevStart, $prevEnd, $periodDays] = $this->getPeriodRange($period);

        return response()->json([
            'summary' => $this->getSummary(),
            'stats' => $this->getStats($start, $end, $prevStart, $prevEnd, $vehicleId),
            'distribution' => $this->getDistribution($start, $end, $vehicleId, $periodDays)
        ]);
    }

    public function users(Request $request)
    {
        $period = $request->query('period', '7days');
        $vehicleId = $request->query('vehicle_id');
        $perPage = $request->query('per_page', 10);

        [$start, $end] = $this->getPeriodRange($period);

        $users = User::where('role', 'user')
            ->with(['chemTrackings' => function ($query) use ($start, $end, $vehicleId) {
                $query->whereBetween('created_at', [$start, $end]);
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
                $isDiesel = str_contains(strtolower($t->fuel_type), 'diesel');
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
                $query->whereBetween('created_at', [$start, $end]);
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
                $isDiesel = str_contains(strtolower($t->fuel_type), 'diesel');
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
        $currQuery = ChemTracking::whereBetween('created_at', [$start, $end]);
        if ($vehicleId) $currQuery->where('vehicle_id', $vehicleId);
        
        $currStats = (clone $currQuery)->select(
            DB::raw('SUM(co2) as total_co2'),
            DB::raw('COUNT(DISTINCT user_id) as user_count'),
            DB::raw('AVG(distance) as avg_distance'),
            DB::raw('SUM((COALESCE(ch4, 0) * 27.2) + (COALESCE(n2o, 0) * 273) + (COALESCE(co2, 0) * 0.1)) as total_e'),
            DB::raw('SUM(CASE WHEN LOWER(fuel_type) LIKE "%diesel%" THEN distance * 5.83 ELSE distance * 2.11 END) as total_baseline')
        )->first();
        
        $currAvgEmission = ($currStats && $currStats->user_count > 0) ? ($currStats->total_co2 / $currStats->user_count) : 0;
        $currNewUsers = User::where('role', 'user')->whereBetween('created_at', [$start, $end])->count();
        $currAvgDistance = $currStats->avg_distance ?? 0;
        $currEcoScore = $this->calculateEcoScore($currStats->total_e ?? 0, $currStats->total_baseline ?? 0);

        // Previous Stats
        $prevQuery = ChemTracking::whereBetween('created_at', [$prevStart, $prevEnd]);
        if ($vehicleId) $prevQuery->where('vehicle_id', $vehicleId);

        $prevStats = (clone $prevQuery)->select(
            DB::raw('SUM(co2) as total_co2'),
            DB::raw('COUNT(DISTINCT user_id) as user_count'),
            DB::raw('AVG(distance) as avg_distance'),
            DB::raw('SUM((COALESCE(ch4, 0) * 27.2) + (COALESCE(n2o, 0) * 273) + (COALESCE(co2, 0) * 0.1)) as total_e'),
            DB::raw('SUM(CASE WHEN LOWER(fuel_type) LIKE "%diesel%" THEN distance * 5.83 ELSE distance * 2.11 END) as total_baseline')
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

    private function getPeriodRange($period)
    {
        $end = Carbon::now()->endOfDay();
        $start = null;
        $prevEnd = null;
        $prevStart = null;
        $periodDays = 0;

        if ($period === 'monthly') {
            $start = Carbon::now()->startOfMonth();
            $periodDays = Carbon::now()->daysInMonth;
            
            $prevStart = Carbon::now()->subMonth()->startOfMonth();
            $prevEnd = Carbon::now()->subMonth()->endOfMonth();
        } else {
            // Default 7days
            $start = Carbon::now()->subDays(6)->startOfDay();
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
        $value = (double) $value;
        if ($value >= 1000) {
            return number_format($value / 1000, 1, '.', '') . 'K';
        }
        return number_format($value, 1, '.', '');
    }
}
