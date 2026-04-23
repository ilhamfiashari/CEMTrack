<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ChemTracking;
use App\Models\Vehicle;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class ChemTrackingController extends Controller
{
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'vehicle_id' => 'required|exists:vehicles,id',
            'fuel_type' => 'required|string',
            'year' => 'required|integer',
            'engine_capacity' => 'required|integer',
            'fuel_consumption' => 'required|integer',
            'distance' => 'required|numeric',
            'duration' => 'required|string', // HH:MM:SS
            'co2' => 'required|numeric',
            'ch4' => 'required|numeric',
            'n2o' => 'required|numeric',
            'traffic_condition' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $tracking = $request->user()->chemTrackings()->create($request->all());

        return response()->json([
            'message' => 'Tracking data saved successfully',
            'data' => $tracking
        ], 201);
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
        foreach ($trackings as $item) {
            $parts = explode(':', $item->duration);
            $totalSeconds += ($parts[0] * 3600) + ($parts[1] * 60) + $parts[2];
        }

        $h = floor($totalSeconds / 3600);
        $m = floor(($totalSeconds % 3600) / 60);
        $s = $totalSeconds % 60;
        $totalTime = sprintf('%02d:%02d:%02d', $h, $m, $s);

        return [
            'total_distance' => $trackings->sum('distance'),
            'total_time' => $totalTime,
            'total_co2' => $trackings->sum('co2'),
            'total_ch4' => $trackings->sum('ch4'),
            'total_n2o' => $trackings->sum('n2o'),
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
}
