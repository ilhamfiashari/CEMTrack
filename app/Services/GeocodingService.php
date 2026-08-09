<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class GeocodingService
{
    // Nominatim usage policy: identify the app via User-Agent dan batasi ke 1 request/detik.
    private const ENDPOINT = 'https://nominatim.openstreetmap.org/reverse';
    private const USER_AGENT = 'ChemTrackApp/1.0 (contact: firman.ashari@if.itera.ac.id)';

    /**
     * Ubah koordinat GPS menjadi nama lokasi singkat (nama POI jika ada,
     * fallback ke nama jalan/kelurahan). Return null kalau gagal, supaya
     * penyimpanan tracking tidak pernah gagal hanya karena geocoding error.
     */
    public function reverseGeocode(float $lat, float $lng): ?string
    {
        try {
            $response = Http::withHeaders(['User-Agent' => self::USER_AGENT])
                ->timeout(5)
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

    private function extractLocationName(?array $result): ?string
    {
        if (! $result) {
            return null;
        }

        // 'name' hanya terisi kalau titiknya cocok dengan POI bernama
        // (mis. kampus, gedung, taman). Kalau tidak, jatuh ke komponen
        // alamat yang paling spesifik yang tersedia.
        $address = $result['address'] ?? [];

        return $result['name']
            ?? $address['amenity']
            ?? $address['building']
            ?? $address['road']
            ?? $address['suburb']
            ?? $address['city_district']
            ?? $address['village']
            ?? $address['city']
            ?? null;
    }
}
