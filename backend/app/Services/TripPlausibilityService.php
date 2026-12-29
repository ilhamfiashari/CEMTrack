<?php

namespace App\Services;

/**
 * Menolak perjalanan yang tidak mungkin ditempuh mobil atau motor.
 *
 * Aplikasi sudah membuang titik yang ditandai sebagai lokasi tiruan, tetapi
 * tanda itu bisa disembunyikan (ponsel yang di-root, peramban, permintaan yang
 * dibuat sendiri). Pemeriksaan di sini tidak bergantung pada kejujuran klien.
 */
class TripPlausibilityService
{
    /** Rata-rata SELURUH perjalanan; kecepatan sesaat boleh lebih tinggi. */
    private const MAX_AVERAGE_KMH = 200;

    /** Perjalanan sependek ini bisa salah hitung hanya karena GPS bergoyang. */
    private const MIN_CHECKED_KM = 1.0;

    /**
     * Rute yang dikirim dijarangkan sampai 2000 titik, jadi sedikit lebih
     * pendek dari jarak yang dihitung aplikasi.
     */
    private const ROUTE_TOLERANCE = 1.5;

    private const ROUTE_SLACK_KM = 1.0;

    /** @param array<string, mixed> $trip */
    public function isPlausible(array $trip): bool
    {
        $km = (float) $trip['distance'];
        if ($km < self::MIN_CHECKED_KM) {
            return true;
        }

        $seconds = $this->seconds((string) $trip['duration']);
        // Durasi yang formatnya tidak dikenal tidak dipakai menuduh siapa pun.
        if ($seconds !== null && $km > self::MAX_AVERAGE_KMH * $seconds / 3600) {
            return false;
        }

        $route = $trip['route_points'] ?? [];

        return count($route) < 2
            || $km <= $this->kilometers($route) * self::ROUTE_TOLERANCE + self::ROUTE_SLACK_KM;
    }

    private function seconds(string $duration): ?int
    {
        if (! preg_match('/^(\d+):(\d{1,2}):(\d{1,2})$/', $duration, $m)) {
            return null;
        }

        return (int) $m[1] * 3600 + (int) $m[2] * 60 + (int) $m[3];
    }

    /** @param array<int, array{lat: mixed, lng: mixed}> $route */
    private function kilometers(array $route): float
    {
        $km = 0.0;
        $previous = null;
        foreach ($route as $point) {
            $lat = deg2rad((float) $point['lat']);
            $lng = deg2rad((float) $point['lng']);
            if ($previous !== null) {
                [$fromLat, $fromLng] = $previous;
                $a = sin(($lat - $fromLat) / 2) ** 2
                    + cos($fromLat) * cos($lat) * sin(($lng - $fromLng) / 2) ** 2;
                $km += 6371 * 2 * asin(min(1, sqrt($a)));
            }
            $previous = [$lat, $lng];
        }

        return $km;
    }
}
