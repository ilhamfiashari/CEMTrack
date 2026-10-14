<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\LoginLog;
use Carbon\Carbon;
use Illuminate\Http\Request;

/**
 * "Grafik Jumlah Kunjungan User" pada Dashboard Admin - total login dan
 * jumlah pengguna unik per periode, dihitung dari login_logs (satu-satunya
 * catatan "kunjungan" nyata yang dimiliki aplikasi ini - CEMTrack adalah
 * aplikasi internal berbasis login, bukan situs publik, jadi tidak ada
 * konsep traffic source/referrer).
 *
 * Agregasi dilakukan per-bucket dengan loop PHP (bukan GROUP BY DATE(...)
 * di SQL) supaya tetap portabel antara MySQL (produksi) dan SQLite
 * (dev/test) - pola yang sama dipakai AdminController::getChartDataEloquent().
 */
class AdminDashboardVisitsController extends Controller
{
    public function index(Request $request)
    {
        $period = $request->query('period', 'weekly');
        $now = Carbon::now();

        [$labels, $buckets] = match ($period) {
            // translatedFormat() pakai token gaya date()/DateTime::format()
            // (D/l/M, bukan token ICU EEE/MMM), dilokalkan lewat
            // app.locale ('id' secara default - lihat .env.example).
            'monthly' => $this->dailyBuckets($now, 30, 'd/m'),
            'yearly' => $this->monthlyBuckets($now, 12),
            default => $this->dailyBuckets($now, 7, 'D, d M'),
        };

        $totalVisits = [];
        $uniqueUsers = [];

        foreach ($buckets as [$start, $end]) {
            $query = LoginLog::whereBetween('logged_in_at', [$start, $end]);
            $totalVisits[] = (clone $query)->count();
            $uniqueUsers[] = (clone $query)->distinct('user_id')->count('user_id');
        }

        $maxVisits = $totalVisits === [] ? 0 : max($totalVisits);
        $peakIndex = $maxVisits > 0 ? array_search($maxVisits, $totalVisits, true) : null;
        $average = $totalVisits === [] ? 0 : array_sum($totalVisits) / count($totalVisits);

        // Tren: bucket paruh kedua dibanding paruh pertama pada rentang yang
        // sama, bukan dibanding periode kalender sebelumnya - lebih murah
        // (tidak perlu query rentang tambahan) dan cukup untuk indikator
        // naik/turun di kartu ringkasan.
        $half = intdiv(count($totalVisits), 2);
        $firstHalfAvg = $half > 0 ? array_sum(array_slice($totalVisits, 0, $half)) / $half : 0;
        $secondHalfAvg = $half > 0 ? array_sum(array_slice($totalVisits, $half)) / (count($totalVisits) - $half) : 0;
        $trendPct = $firstHalfAvg > 0 ? round((($secondHalfAvg - $firstHalfAvg) / $firstHalfAvg) * 100, 1) : null;

        return response()->json([
            'data' => [
                'period' => $period,
                'labels' => $labels,
                'total_visits' => $totalVisits,
                'unique_users' => $uniqueUsers,
                'summary' => [
                    'peak_label' => $peakIndex !== null && $peakIndex !== false ? $labels[$peakIndex] : null,
                    'peak_value' => $peakIndex !== null && $peakIndex !== false ? $totalVisits[$peakIndex] : 0,
                    'average' => round($average, 1),
                    'trend_pct' => $trendPct,
                ],
            ],
        ]);
    }

    /** @return array{0: array<int, string>, 1: array<int, array{0: Carbon, 1: Carbon}>} */
    private function dailyBuckets(Carbon $now, int $days, string $labelFormat): array
    {
        $labels = [];
        $buckets = [];

        for ($i = $days - 1; $i >= 0; $i--) {
            $day = $now->copy()->subDays($i);
            $labels[] = $day->translatedFormat($labelFormat);
            $buckets[] = [$day->copy()->startOfDay(), $day->copy()->endOfDay()];
        }

        return [$labels, $buckets];
    }

    /** @return array{0: array<int, string>, 1: array<int, array{0: Carbon, 1: Carbon}>} */
    private function monthlyBuckets(Carbon $now, int $months): array
    {
        $labels = [];
        $buckets = [];

        for ($i = $months - 1; $i >= 0; $i--) {
            $month = $now->copy()->subMonths($i);
            $labels[] = $month->translatedFormat('M Y');
            $buckets[] = [$month->copy()->startOfMonth(), $month->copy()->endOfMonth()];
        }

        return [$labels, $buckets];
    }
}
