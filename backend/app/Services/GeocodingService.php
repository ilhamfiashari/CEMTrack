<?php

namespace App\Services;

use Illuminate\Http\Client\Pool;
use Illuminate\Http\Client\Response;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class GeocodingService
{
    // Nominatim usage policy: identify the app via User-Agent dan batasi ke 1 request/detik.
    private const ENDPOINT = 'https://nominatim.openstreetmap.org/reverse';
    private const USER_AGENT = 'ChemTrackApp/1.0 (contact: firman.ashari@if.itera.ac.id)';

    // Endpoint publik Nominatim (gratis, shared, rate-limited) diukur
    // langsung dari server konsisten butuh ~5.1-5.8 detik untuk merespons -
    // sedikit DI ATAS timeout lama (5 detik), sehingga geocoding SELALU
    // timeout dan start/end location name tidak pernah tersimpan. Dinaikkan
    // ke 8 detik supaya request normal (yang memang lambat karena sifat
    // endpoint gratis ini) sempat selesai, bukan cuma menaikkan toleransi
    // untuk kasus lambat yang jarang terjadi.
    private const REQUEST_TIMEOUT_SECONDS = 8;

    /**
     * Ubah koordinat GPS menjadi nama lokasi singkat (nama POI jika ada,
     * fallback ke nama jalan/kelurahan). Return null kalau gagal, supaya
     * penyimpanan tracking tidak pernah gagal hanya karena geocoding error.
     */
    public function reverseGeocode(float $lat, float $lng): ?string
    {
        try {
            $response = Http::withHeaders(['User-Agent' => self::USER_AGENT])
                ->timeout(self::REQUEST_TIMEOUT_SECONDS)
                ->get(self::ENDPOINT, [
                    'format' => 'jsonv2',
                    'lat' => $lat,
                    'lon' => $lng,
                    'zoom' => 18,
                    'addressdetails' => 1,
                ]);

            if (! $response->successful()) {
                return null;
            }

            $result = $response->json();

            return $this->extractLocationName($result);
        } catch (\Throwable $e) {
            Log::warning('Reverse geocoding failed', ['lat' => $lat, 'lng' => $lng, 'error' => $e->getMessage()]);

            return null;
        }
    }

    /**
     * Versi batch dari reverseGeocode() - mengirim semua request ke Nominatim
     * SEKALIGUS (concurrent lewat Http::pool) alih-alih satu per satu.
     * Dipakai saat menyimpan trip (lokasi awal & akhir) supaya waktu
     * simpan tidak dua kali lipat lebih lama hanya karena dua panggilan
     * geocoding dijalankan berurutan - baru terasa jelas untuk trip yang
     * memang punya kedua titik (kasus paling umum saat trip selesai).
     *
     * @param  array<int, array{lat: float, lng: float}>  $coordinates
     * @return array<int, string|null> nama lokasi, urutannya sama dengan $coordinates
     */
    public function reverseGeocodeMany(array $coordinates): array
    {
        if (empty($coordinates)) {
            return [];
        }

        try {
            $responses = Http::pool(fn (Pool $pool) => array_map(
                fn (array $coord) => $pool->withHeaders(['User-Agent' => self::USER_AGENT])
                    ->timeout(self::REQUEST_TIMEOUT_SECONDS)
                    ->get(self::ENDPOINT, [
                        'format' => 'jsonv2',
                        'lat' => $coord['lat'],
                        'lon' => $coord['lng'],
                        'zoom' => 18,
                        'addressdetails' => 1,
                    ]),
                $coordinates
            ));
        } catch (\Throwable $e) {
            Log::warning('Reverse geocoding batch failed', ['error' => $e->getMessage()]);

            return array_fill(0, count($coordinates), null);
        }

        return array_map(function ($response) {
            if (! $response instanceof Response || ! $response->successful()) {
                return null;
            }

            return $this->extractLocationName($response->json());
        }, $responses);
    }

    private function extractLocationName(?array $result): ?string
    {
        if (! $result) {
            return null;
        }

        // 'name' hanya terisi kalau titiknya cocok dengan POI bernama
        // (mis. kampus, gedung, taman). Kalau tidak, jatuh ke komponen
        // alamat yang paling spesifik yang tersedia.
        //
        // PENTING: untuk titik yang BUKAN POI bernama (mis. ruas jalan tanpa
        // nama - kasus paling umum untuk titik akhir perjalanan yang berhenti
        // di tengah jalan), Nominatim mengembalikan "name": "" yaitu STRING
        // KOSONG, bukan null. Operator ?? tidak menganggap string kosong
        // sebagai "tidak ada", jadi versi sebelumnya berhenti di situ dan
        // menyimpan nama lokasi kosong - yang di aplikasi tampil sebagai
        // kolom lokasi yang melompong. Karena itu kandidat disaring manual.
        $address = $result['address'] ?? [];

        $candidates = [
            $result['name'] ?? null,
            $address['amenity'] ?? null,
            $address['building'] ?? null,
            $address['road'] ?? null,
            $address['suburb'] ?? null,
            $address['city_district'] ?? null,
            $address['village'] ?? null,
            $address['city'] ?? null,
            $address['county'] ?? null,
            // Cadangan terakhir: bagian pertama display_name (mis.
            // "Sumberagung, Lampung Selatan, ..." -> "Sumberagung"), supaya
            // titik yang komponen alamatnya tidak lazim pun tetap dapat nama.
            explode(',', (string) ($result['display_name'] ?? ''))[0],
        ];

        foreach ($candidates as $candidate) {
            if (is_string($candidate) && trim($candidate) !== '') {
                return trim($candidate);
            }
        }

        return null;
    }
}
