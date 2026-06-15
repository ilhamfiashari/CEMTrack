<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\ChemTracking;
use App\Models\Vehicle;
use Carbon\Carbon;

class PredictionController extends Controller
{
    /**
     * Endpoint: GET /admin/ai-report/raw
     */
    public function getRawPredictionData(Request $request)
    {
        $request->validate([
            'period' => 'required|string|in:weekly,monthly,yearly',
            'vehicle_id' => 'nullable|integer'
        ]);

        $period = $request->query('period');
        $vehicleId = $request->query('vehicle_id');

        // 1. Tentukan StartTime dan EndTime berdasarkan period
        $endTime = Carbon::now();
        $startTime = match($period) {
            'weekly' => Carbon::now()->subDays(7),
            'monthly' => Carbon::now()->subDays(30),
            'yearly' => Carbon::now()->subDays(365),
            default => Carbon::now()->subDays(7),
        };

        // 2. Hitung Interval dalam detik untuk 24 Bin
        $intervalInSeconds = $endTime->diffInSeconds($startTime) / 24;

        // 3. Query Min/Max Database untuk Normalisasi Global (Sekali Query agar optimal)
        $bounds = $this->getDatabaseBounds();

        // 4. Ambil semua data pada rentang waktu sekaligus (Mencegah N+1 Query dalam loop)
        $query = ChemTracking::with('vehicle')
            ->whereBetween('created_at', [$startTime, $endTime]);

        if (!empty($vehicleId)) {
            $query->where('vehicle_id', $vehicleId);
        }

        $allTrackings = $query->get();

        // 5. Algoritma Pembagian Waktu (Binning 24 Timesteps)
        $data = [];
        for ($i = 0; $i < 24; $i++) {
            $binStart = $startTime->copy()->addSeconds($i * $intervalInSeconds);
            $binEnd = $startTime->copy()->addSeconds(($i + 1) * $intervalInSeconds);

            // Filter data yang masuk ke dalam Bin waktu ini
            $binItems = $allTrackings->filter(function ($t) use ($binStart, $binEnd) {
                return $t->created_at >= $binStart && $t->created_at < $binEnd;
            });

            // Jika Kosong -> Zero Padding Object
            if ($binItems->isEmpty()) {
                $data[] = $this->generateZeroPad();
                continue;
            }

            // Jika Ada Data -> Lakukan Kalkulasi SUM, AVG, dan Normalisasi
            $data[] = $this->processBin($binItems, $bounds);
        }

        return response()->json([
            'status' => 'success',
            'data' => $data
        ]);
    }

    /**
     * Helper: Memproses sekumpulan data dalam satu Bin Waktu
     */
    private function processBin($binItems, $bounds)
    {
        // F1: Distance (SUM per bin -> Normalize)
        $sumDistance = $binItems->sum('distance');
        $f1 = $this->minMaxScale($sumDistance, $bounds['min_dist'], $bounds['max_dist']);

        // F2: Duration (Convert HH:mm:ss -> Seconds -> SUM -> Normalize)
        $sumDurationSeconds = $binItems->sum(function ($t) {
            return $this->timeToSeconds($t->duration);
        });
        $f2 = $this->minMaxScale($sumDurationSeconds, $bounds['min_dur'], $bounds['max_dur']);

        // F3: Fuel Type (Bensin=0.0, Diesel=1.0) -> Average
        $avgF3 = $binItems->avg(function ($t) {
            $type = strtolower($t->vehicle->fuel_type ?? 'bensin');
            return (str_contains($type, 'solar') || str_contains($type, 'diesel')) ? 1.0 : 0.0;
        });

        // F4: Year (Normalize Range 2000 - 2030) -> Average
        $avgF4 = $binItems->avg(function ($t) {
            return max(0.0, min(1.0, (($t->vehicle->year ?? 2000) - 2000) / 30));
        });

        // F5: Engine Capacity -> Normalize -> Average
        $avgF5 = $binItems->avg(function ($t) use ($bounds) {
            return $this->minMaxScale($t->vehicle->engine_capacity ?? 0, $bounds['min_cap'], $bounds['max_cap']);
        });

        // F6: Fuel Consumption -> Normalize -> Average
        $avgF6 = $binItems->avg(function ($t) use ($bounds) {
            return $this->minMaxScale($t->vehicle->fuel_consumption ?? 0, $bounds['min_cons'], $bounds['max_cons']);
        });

        // F7: Traffic Condition -> Map -> Average
        $avgF7 = $binItems->avg(function ($t) {
            $traffic = strtolower($t->traffic_condition ?? 'lancar');
            if ($traffic === 'macet') return 1.0;
            if ($traffic === 'padat') return 0.5;
            return 0.0; // lancar
        });

        // F8, F9, F10: Emissions -> Average -> Normalize
        $avgCo2 = $binItems->avg('co2');
        $avgCh4 = $binItems->avg('ch4');
        $avgN2o = $binItems->avg('n2o');
        
        $f8 = $this->minMaxScale($avgCo2, $bounds['min_co2'], $bounds['max_co2']);
        $f9 = $this->minMaxScale($avgCh4, $bounds['min_ch4'], $bounds['max_ch4']);
        $f10 = $this->minMaxScale($avgN2o, $bounds['min_n2o'], $bounds['max_n2o']);

        // F11: Fuel Variant -> Encode -> Average
        $avgF11 = $binItems->avg(function ($t) {
            $variantMap = [
                'pertalite' => 0.2, 'pertamax' => 0.4, 'pertamax turbo' => 0.6,
                'biosolar' => 0.8, 'dexlite' => 1.0
            ];
            return $variantMap[strtolower($t->vehicle->fuel_variant ?? '')] ?? 0.1;
        });

        return [
            "f1" => round($f1, 4),
            "f2" => round($f2, 4),
            "f3" => round($avgF3, 4),
            "f4" => round($avgF4, 4),
            "f5" => round($avgF5, 4),
            "f6" => round($avgF6, 4),
            "f7" => round($avgF7, 4),
            "f8" => round($f8, 4),
            "f9" => round($f9, 4),
            "f10" => round($f10, 4),
            "f11" => round($avgF11, 4),
            "f12" => 0.0, "f13" => 0.0, "f14" => 0.0, "f15" => 0.0,
            "f16" => 0.0, "f17" => 0.0, "f18" => 0.0, "f19" => 0.0,
            "f20" => 0.0, "f21" => 0.0, "f22" => 0.0, "f23" => 0.0,
        ];
    }

    /**
     * Helper: Menghitung nilai Min dan Max dari database 
     * Sebagai acuan skala global (Requirement #4)
     */
    private function getDatabaseBounds()
    {
        $trackingBounds = ChemTracking::selectRaw('
            MIN(distance) as min_dist, MAX(distance) as max_dist,
            MIN(co2) as min_co2, MAX(co2) as max_co2,
            MIN(ch4) as min_ch4, MAX(ch4) as max_ch4,
            MIN(n2o) as min_n2o, MAX(n2o) as max_n2o
        ')->first();

        $vehicleBounds = Vehicle::selectRaw('
            MIN(engine_capacity) as min_cap, MAX(engine_capacity) as max_cap,
            MIN(fuel_consumption) as min_cons, MAX(fuel_consumption) as max_cons
        ')->first();

        return [
            'min_dist' => $trackingBounds->min_dist ?? 0,
            'max_dist' => $trackingBounds->max_dist ?? 500,
            // Asumsi durasi maksimum dalam satu bin waktu penuh adalah 86400 detik (24 jam)
            'min_dur'  => 0, 
            'max_dur'  => 86400, 
            'min_co2'  => $trackingBounds->min_co2 ?? 0,
            'max_co2'  => $trackingBounds->max_co2 ?? 100,
            'min_ch4'  => $trackingBounds->min_ch4 ?? 0,
            'max_ch4'  => $trackingBounds->max_ch4 ?? 10,
            'min_n2o'  => $trackingBounds->min_n2o ?? 0,
            'max_n2o'  => $trackingBounds->max_n2o ?? 10,
            'min_cap'  => $vehicleBounds->min_cap ?? 1000,
            'max_cap'  => $vehicleBounds->max_cap ?? 5000,
            'min_cons' => $vehicleBounds->min_cons ?? 0,
            'max_cons' => $vehicleBounds->max_cons ?? 30,
        ];
    }

    /**
     * Helper: Konversi format HH:mm:ss ke total detik
     */
    private function timeToSeconds($timeStr)
    {
        if (empty($timeStr)) return 0;
        
        $parts = explode(':', $timeStr);
        if (count($parts) === 3) { // HH:mm:ss
            return ($parts[0] * 3600) + ($parts[1] * 60) + $parts[2];
        } elseif (count($parts) === 2) { // mm:ss
            return ($parts[0] * 60) + $parts[1];
        }
        
        return (float) $timeStr; // Jika sudah dalam format numerik
    }

    /**
     * Helper: Template Zero Padding untuk Bin Kosong
     */
    private function generateZeroPad()
    {
        return [
            "f1" => 0.0, "f2" => 0.0, "f3" => 0.0, "f4" => 0.0,
            "f5" => 0.0, "f6" => 0.0, "f7" => 0.0, "f8" => 0.0,
            "f9" => 0.0, "f10" => 0.0, "f11" => 0.0, "f12" => 0.0,
            "f13" => 0.0, "f14" => 0.0, "f15" => 0.0, "f16" => 0.0,
            "f17" => 0.0, "f18" => 0.0, "f19" => 0.0, "f20" => 0.0,
            "f21" => 0.0, "f22" => 0.0, "f23" => 0.0
        ];
    }

    /**
     * Helper: Min-Max Scaling Logic
     */
    private function minMaxScale($value, $min, $max)
    {
        if ($max - $min <= 0) return 0.0;
        $scaled = ($value - $min) / ($max - $min);
        return max(0.0, min(1.0, $scaled)); // Di-clip agar tidak melebihi batas 1.0
    }
}