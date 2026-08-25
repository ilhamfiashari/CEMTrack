<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\ChemTracking;
use App\Models\Vehicle;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class PredictionController extends Controller
{
    /**
     * Endpoint web/mobile server-side inference: GET /admin/ai-report
     */
    public function getPredictionData(Request $request)
    {
        $request->validate([
            'period' => 'required|string|in:weekly,monthly,yearly',
            'model_type' => 'required|string|in:LSTM,N-BEATS',
        ]);

        // Gunakan persis preprocessing yang dipakai endpoint raw/mobile agar
        // hasil web dan mobile tetap memiliki input 24x23 yang sama.
        $rawResponse = $this->getRawPredictionData($request);
        $raw = $rawResponse->getData(true);
        $features = range(1, 23);
        $toMatrix = fn (array $timesteps) => array_map(
            fn (array $step) => array_map(
                fn (int $feature) => (float) $step['f'.$feature],
                $features,
            ),
            $timesteps,
        );

        try {
            $http = Http::acceptJson()->timeout(30);
            $token = config('services.ai_inference.token');
            if (is_string($token) && $token !== '') {
                $http = $http->withHeaders(['X-Internal-Token' => $token]);
            }

            $inference = $http->post(
                rtrim(config('services.ai_inference.url'), '/').'/predict',
                [
                    'model_type' => $request->query('model_type'),
                    'data_bensin' => $toMatrix($raw['data_bensin']),
                    'data_diesel' => $toMatrix($raw['data_diesel']),
                    'scalers' => $raw['scalers'],
                ],
            )->throw()->json();

            if (! is_array($inference)
                || ! isset($inference['bensin'], $inference['diesel'])) {
                throw new \RuntimeException('Invalid response from AI inference service.');
            }

            return response()->json($this->formatAiReport($inference, $raw));
        } catch (\Throwable $exception) {
            Log::error('AI inference service unavailable', [
                'error' => $exception->getMessage(),
            ]);

            return response()->json([
                'message' => 'Layanan prediksi AI sedang tidak tersedia. Silakan coba lagi beberapa saat lagi.',
            ], 503);
        }
    }

    private function formatAiReport(array $inference, array $raw): array
    {
        $bensin = $inference['bensin'];
        $diesel = $inference['diesel'];
        $sumFirstFour = fn (string $key) => array_map(
            fn (int $index) => (float) $bensin[$key][$index] + (float) $diesel[$key][$index],
            range(0, 3),
        );
        $lastCombined = fn (string $key) =>
            (float) $bensin[$key][array_key_last($bensin[$key])]
            + (float) $diesel[$key][array_key_last($diesel[$key])];

        $co2 = (float) $bensin['co2'] + (float) $diesel['co2'];
        $ch4 = (float) $bensin['ch4'] + (float) $diesel['ch4'];
        $n2o = (float) $bensin['n2o'] + (float) $diesel['n2o'];

        return [
            'total_prediction' => $co2 + $ch4 + $n2o,
            'co2_prediction' => $co2,
            'ch4_prediction' => $ch4,
            'n2o_prediction' => $n2o,
            'bensin_prediction' => (float) $bensin['co2'] + (float) $bensin['ch4'] + (float) $bensin['n2o'],
            'diesel_prediction' => (float) $diesel['co2'] + (float) $diesel['ch4'] + (float) $diesel['n2o'],
            'bensin_co2_prediction' => (float) $bensin['co2'],
            'bensin_ch4_prediction' => (float) $bensin['ch4'],
            'bensin_n2o_prediction' => (float) $bensin['n2o'],
            'diesel_co2_prediction' => (float) $diesel['co2'],
            'diesel_ch4_prediction' => (float) $diesel['ch4'],
            'diesel_n2o_prediction' => (float) $diesel['n2o'],
            'bensin_daily' => array_map('floatval', $bensin['daily_totals']),
            'diesel_daily' => array_map('floatval', $diesel['daily_totals']),
            'co2_daily' => $sumFirstFour('co2_daily'),
            'ch4_daily' => $sumFirstFour('ch4_daily'),
            'n2o_daily' => $sumFirstFour('n2o_daily'),
            'actual_co2_daily' => [$lastCombined('actual_co2_daily')],
            'actual_ch4_daily' => [$lastCombined('actual_ch4_daily')],
            'actual_n2o_daily' => [$lastCombined('actual_n2o_daily')],
            'recommendations' => $raw['recommendations'],
            'xai_bensin' => $raw['xai_bensin'],
            'xai_diesel' => $raw['xai_diesel'],
        ];
    }

    /**
     * Endpoint: GET /admin/ai-report/raw
     */
    public function getRawPredictionData(Request $request)
    {
        $request->validate([
            'period' => 'required|string|in:weekly,monthly,yearly'
        ]);

        $period = $request->query('period');

        // 1. Tentukan StartTime dan EndTime berdasarkan period
        $endTime = Carbon::now();
        $startTime = match($period) {
            'weekly' => Carbon::now()->subDays(3)->startOfDay(),
            'monthly' => Carbon::now()->subMonths(2)->startOfMonth(),
            'yearly' => Carbon::now()->subYears(2)->startOfYear(),
            default => Carbon::now()->subDays(3)->startOfDay(),
        };

        // 2. Hitung Interval dalam detik untuk 24 Bin
        $intervalInSeconds = $endTime->diffInSeconds($startTime) / 24;

        // 3. Query Min/Max Database untuk Normalisasi Global
        $bounds = $this->getDatabaseBounds();

        // 4. Ambil semua data pada rentang waktu
        $allTrackings = ChemTracking::with('vehicle')
            ->whereBetween('created_at', [$startTime, $endTime])
            ->get();

        // 5. Pisahkan Bensin dan Diesel
        $trackingsBensin = $allTrackings->filter(function ($t) {
            $type = strtolower($t->vehicle->fuel_type ?? 'bensin');
            return !str_contains($type, 'solar') && !str_contains($type, 'diesel');
        });

        $trackingsDiesel = $allTrackings->filter(function ($t) {
            $type = strtolower($t->vehicle->fuel_type ?? 'bensin');
            return str_contains($type, 'solar') || str_contains($type, 'diesel');
        });

        // 6. Proses Binning
        $dataBensin = $this->createBins($trackingsBensin, $startTime, $intervalInSeconds, $bounds, 0.0);
        $dataDiesel = $this->createBins($trackingsDiesel, $startTime, $intervalInSeconds, $bounds, 1.0);

        // 7. Siapkan Respons
        return response()->json([
            'status' => 'success',
            'data_bensin' => $dataBensin,
            'data_diesel' => $dataDiesel,
            'scalers' => [
                'co2_max' => (float) $bounds['max_co2'],
                'co2_min' => (float) $bounds['min_co2'],
                'ch4_max' => (float) $bounds['max_ch4'],
                'ch4_min' => (float) $bounds['min_ch4'],
                'n2o_max' => (float) $bounds['max_n2o'],
                'n2o_min' => (float) $bounds['min_n2o'],
            ],
            'recommendations' => [
                [
                    "title" => "Optimasi Rute Kendaraan Diesel",
                    "description" => "Terdapat peningkatan emisi pada armada diesel. Hindari rute kemacetan.",
                    "priority" => "Sedang"
                ],
                [
                    "title" => "Perawatan Berkala Mesin Bensin",
                    "description" => "Lakukan pengecekan berkala untuk kendaraan bensin yang memiliki efisiensi bahan bakar rendah.",
                    "priority" => "Tinggi"
                ]
            ],
            // Sumber: analisis KernelSHAP pada model N-BEATS di notebook training
            // (FW_REVISI_[10_4]_(BENSIN)/(DIESEL)_EMISSION_PREDICTION.ipynb, sel
            // "XAI - SHAP"). Tiap gas (CO2/CH4/N2O) punya driver dominan yang
            // berbeda, jadi 1 slot di sini = fitur ber-|SHAP value| tertinggi
            // untuk gas tsb (bukan rata-rata gabungan), diberi nomor fitur (fN)
            // sesuai urutan F1-F23 di createBins()/applyLagAndRolling().
            'xai_bensin' => [
                // CO2: tahun_range_enc_t1, mean|SHAP|=0.0154 (f8)
                [ "feature" => "Tahun Kendaraan (f8) - CO2", "impact" => 0.20 ],
                // CH4: ch4_emisi_lag24_t3, mean|SHAP|=0.0488 (f17) - dominan,
                // pola autoregresif kuat (emisi 24 jam lalu paling prediktif)
                [ "feature" => "Riwayat CH4 24 Jam Lalu (f17)", "impact" => 0.62 ],
                // N2O: ch4_emisi_roll7_t12, mean|SHAP|=0.0147 (f19) - korelasi
                // silang, tren CH4 mingguan memengaruhi prediksi N2O
                [ "feature" => "Tren CH4 Mingguan (f19) - N2O", "impact" => 0.18 ],
            ],
            // Catatan diesel: SHAP untuk driver #1 CO2 & N2O bernilai jauh di
            // atas fitur lain (indikasi ill-conditioned KernelSHAP akibat
            // multikolinearitas tinggi), sehingga tidak ada angka mean|SHAP|
            // presisi di notebook untuk keduanya - impact di sini estimasi
            // relatif (dominan > CH4), bukan skala mean|SHAP| langsung seperti
            // bensin. CH4 diesel memakai nilai asli dari notebook (0.0115).
            'xai_diesel' => [
                // CO2: co_emisi_roll7_t0 (f15) - dominan/ekstrem, tidak stabil
                [ "feature" => "Tren CO2 Mingguan (f15)", "impact" => 0.45 ],
                // N2O: euro_enc_t0 (f10) - dominan/ekstrem, tidak stabil.
                // NB: f10 (euro_enc) saat ini di-hardcode 0.0 di processBinBase()
                // karena data standar Euro kendaraan belum tersedia - jadi
                // meski SHAP bilang ini driver utama N2O diesel, backend belum
                // benar-benar menghitungnya dari data real.
                [ "feature" => "Standar Euro Kendaraan (f10) - N2O", "impact" => 0.35 ],
                // CH4: n2o_emisi_roll7_t14, mean|SHAP|=0.0115 (f23)
                [ "feature" => "Tren N2O Mingguan (f23) - CH4", "impact" => 0.20 ],
            ]
        ]);
    }

    /**
     * Memproses trackings menjadi 24 bin (termasuk lag & rolling features)
     */
    private function createBins(Collection $trackings, Carbon $startTime, $intervalInSeconds, $bounds, float $bbm_enc)
    {
        $binsData = [];
        $rawAverages = []; // Menyimpan rata-rata mentah untuk lag/rolling (co2, ch4, n2o)

        // Pass 1: Hitung F1-F11 dan simpan rata-rata mentah emisi
        for ($i = 0; $i < 24; $i++) {
            $binStart = $startTime->copy()->addSeconds($i * $intervalInSeconds);
            $binEnd = $startTime->copy()->addSeconds(($i + 1) * $intervalInSeconds);

            $binItems = $trackings->filter(function ($t) use ($binStart, $binEnd) {
                return $t->created_at >= $binStart && $t->created_at < $binEnd;
            });

            // Hitung rata-rata mentah emisi untuk bin ini
            $rawCo2 = $binItems->isEmpty() ? 0 : $binItems->avg('co2');
            $rawCh4 = $binItems->isEmpty() ? 0 : $binItems->avg('ch4');
            $rawN2o = $binItems->isEmpty() ? 0 : $binItems->avg('n2o');

            $rawAverages[] = [
                'co2' => $rawCo2,
                'ch4' => $rawCh4,
                'n2o' => $rawN2o,
            ];

            $binsData[] = $this->processBinBase($binItems, $binStart, $bounds, $bbm_enc);
        }

        // Pass 2: Terapkan Lag & Rolling (F12-F23)
        return $this->applyLagAndRolling($binsData, $rawAverages, $bounds);
    }

    /**
     * Helper: Menghitung F1-F11 untuk satu bin
     */
    private function processBinBase($binItems, Carbon $binStart, $bounds, float $bbm_enc)
    {
        // Fitur Waktu (F2-F6) - Tetap dihitung meskipun bin kosong
        $f2 = $binStart->hour / 23.0; // 0-23
        $f3 = $binStart->day / 31.0; // 1-31 -> dipetakan menjadi proporsi
        $f4 = $binStart->month / 12.0; // 1-12
        $f5 = $binStart->weekOfYear / 52.0; // 1-52
        $f6 = 1.0; // hari_ke sesuai instruksi

        if ($binItems->isEmpty()) {
            return [
                "f1" => 0.0, "f2" => round($f2, 4), "f3" => round($f3, 4), 
                "f4" => round($f4, 4), "f5" => round($f5, 4), "f6" => round($f6, 4),
                "f7" => 0.0, "f8" => 0.0, "f9" => 0.0, "f10" => 0.0, "f11" => $bbm_enc,
            ];
        }

        // F1: Distance (SUM per bin -> Normalize)
        $sumDistance = $binItems->sum('distance');
        $f1 = $this->minMaxScale($sumDistance, $bounds['min_dist'], $bounds['max_dist']);

        // F7: Engine Capacity Encoded (<1000=0, 1000-1500=1, >1500=2 -> dipetakan 0-1 jadi /2) -> Average
        $avgF7 = $binItems->avg(function ($t) {
            $cc = $t->vehicle->engine_capacity ?? 0;
            if ($cc > 1500) return 1.0; // 2/2
            if ($cc >= 1000) return 0.5; // 1/2
            return 0.0; // 0/2
        });

        // F8: Year Encoded (<2010=0, 2010-2015=1, >2015=2 -> dipetakan 0-1 jadi /2) -> Average
        $avgF8 = $binItems->avg(function ($t) {
            $year = $t->vehicle->year ?? 0;
            if ($year > 2015) return 1.0; // 2/2
            if ($year >= 2010) return 0.5; // 1/2
            return 0.0; // 0/2
        });

        return [
            "f1" => round($f1, 4),
            "f2" => round($f2, 4),
            "f3" => round($f3, 4),
            "f4" => round($f4, 4),
            "f5" => round($f5, 4),
            "f6" => round($f6, 4),
            "f7" => round($avgF7, 4),
            "f8" => round($avgF8, 4),
            "f9" => 0.0,  // kategori_enc (Hardcoded)
            "f10" => 0.0, // euro_enc (Hardcoded)
            "f11" => $bbm_enc,
        ];
    }

    /**
     * Helper: Menghitung Lag & Rolling (F12-F23) berdasarkan rata-rata mentah emisi
     */
    private function applyLagAndRolling(array $binsData, array $rawAverages, $bounds)
    {
        $result = [];

        for ($i = 0; $i < 24; $i++) {
            // Helper untuk mengambil history
            $getHistory = function($key, $offset) use ($rawAverages, $i) {
                $idx = $i - $offset;
                if ($idx < 0) return 0.0;
                return $rawAverages[$idx][$key];
            };

            // Helper untuk mengambil rata-rata rolling
            $getRolling = function($key, $window) use ($rawAverages, $i) {
                $sum = 0;
                $count = 0;
                for ($w = 0; $w < $window; $w++) {
                    $idx = $i - $w;
                    if ($idx >= 0) {
                        $sum += $rawAverages[$idx][$key];
                        $count++;
                    }
                }
                return $count > 0 ? ($sum / $count) : 0.0;
            };

            // Lag 1
            $rawCo2Lag1 = $getHistory('co2', 1);
            $rawCh4Lag1 = $getHistory('ch4', 1);
            $rawN2oLag1 = $getHistory('n2o', 1);

            // Lag 24 (Fallback ke Lag 1 karena kita hanya mengambil 24 bin data)
            $rawCo2Lag24 = $getHistory('co2', 24) ?: $rawCo2Lag1;
            $rawCh4Lag24 = $getHistory('ch4', 24) ?: $rawCh4Lag1;
            $rawN2oLag24 = $getHistory('n2o', 24) ?: $rawN2oLag1;

            // Rolling 3 (Current + 2 previous)
            $rawCo2Roll3 = $getRolling('co2', 3);
            $rawCh4Roll3 = $getRolling('ch4', 3);
            $rawN2oRoll3 = $getRolling('n2o', 3);

            // Rolling 7 (Current + 6 previous)
            $rawCo2Roll7 = $getRolling('co2', 7);
            $rawCh4Roll7 = $getRolling('ch4', 7);
            $rawN2oRoll7 = $getRolling('n2o', 7);

            // Scale semua fitur
            $item = $binsData[$i];
            
            // F12-F15: CO2
            $item["f12"] = round($this->minMaxScale($rawCo2Lag1, $bounds['min_co2'], $bounds['max_co2']), 4);
            $item["f13"] = round($this->minMaxScale($rawCo2Lag24, $bounds['min_co2'], $bounds['max_co2']), 4);
            $item["f14"] = round($this->minMaxScale($rawCo2Roll3, $bounds['min_co2'], $bounds['max_co2']), 4);
            $item["f15"] = round($this->minMaxScale($rawCo2Roll7, $bounds['min_co2'], $bounds['max_co2']), 4);

            // F16-F19: CH4
            $item["f16"] = round($this->minMaxScale($rawCh4Lag1, $bounds['min_ch4'], $bounds['max_ch4']), 4);
            $item["f17"] = round($this->minMaxScale($rawCh4Lag24, $bounds['min_ch4'], $bounds['max_ch4']), 4);
            $item["f18"] = round($this->minMaxScale($rawCh4Roll3, $bounds['min_ch4'], $bounds['max_ch4']), 4);
            $item["f19"] = round($this->minMaxScale($rawCh4Roll7, $bounds['min_ch4'], $bounds['max_ch4']), 4);

            // F20-F23: N2O
            $item["f20"] = round($this->minMaxScale($rawN2oLag1, $bounds['min_n2o'], $bounds['max_n2o']), 4);
            $item["f21"] = round($this->minMaxScale($rawN2oLag24, $bounds['min_n2o'], $bounds['max_n2o']), 4);
            $item["f22"] = round($this->minMaxScale($rawN2oRoll3, $bounds['min_n2o'], $bounds['max_n2o']), 4);
            $item["f23"] = round($this->minMaxScale($rawN2oRoll7, $bounds['min_n2o'], $bounds['max_n2o']), 4);

            $result[] = $item;
        }

        return $result;
    }

    /**
     * Helper: Menghitung nilai Min dan Max dari database 
     */
    private function getDatabaseBounds()
    {
        $trackingBounds = ChemTracking::selectRaw('
            MIN(distance) as min_dist, MAX(distance) as max_dist,
            MIN(co2) as min_co2, MAX(co2) as max_co2,
            MIN(ch4) as min_ch4, MAX(ch4) as max_ch4,
            MIN(n2o) as min_n2o, MAX(n2o) as max_n2o
        ')->first();

        return [
            'min_dist' => $trackingBounds->min_dist ?? 0,
            'max_dist' => $trackingBounds->max_dist ?? 500,
            'min_co2'  => $trackingBounds->min_co2 ?? 0,
            'max_co2'  => $trackingBounds->max_co2 ?? 100,
            'min_ch4'  => $trackingBounds->min_ch4 ?? 0,
            'max_ch4'  => $trackingBounds->max_ch4 ?? 10,
            'min_n2o'  => $trackingBounds->min_n2o ?? 0,
            'max_n2o'  => $trackingBounds->max_n2o ?? 10,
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
