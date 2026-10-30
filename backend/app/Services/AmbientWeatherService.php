<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/** Weather for decorative public backgrounds, using approximate network location. */
class AmbientWeatherService
{
    public function current(?string $ip): array
    {
        $unavailable = ['available' => false];
        // Never geolocate the server in place of a local/private client.
        if (! $ip || ! filter_var($ip, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE)) {
            return $unavailable;
        }

        try {
            $locationKey = 'ambient-geo:'.hash('sha256', $ip);
            $location = Cache::get($locationKey);
            if (! is_array($location)) {
                $location = $this->locate($ip);
                Cache::put($locationKey, $location, $location === [] ? 60 : 86400);
            }
            if ($location === []) {
                return $unavailable;
            }

            $key = 'ambient-weather:'.$location['latitude'].':'.$location['longitude'];
            $weather = Cache::remember($key, 600, fn (): array => $this->forecast($location));

            // Neither the client's IP nor coordinates are exposed in this API.
            return $weather + ['location' => $location['name'], 'approximate' => true];
        } catch (\Throwable) {
            // An optional weather dependency must never prevent authentication.
            return $unavailable;
        }
    }

    private function locate(string $ip): array
    {
        try {
            $response = Http::connectTimeout(2)->timeout(3)->get("https://ipapi.co/{$ip}/json/");
            $data = $response->json();
            if (! $response->successful() || ! is_array($data) || ! empty($data['error'])
                || ! is_numeric($data['latitude'] ?? null) || ! is_numeric($data['longitude'] ?? null)
                || abs((float) $data['latitude']) > 90 || abs((float) $data['longitude']) > 180) {
                return [];
            }

            return [
                'latitude' => round((float) $data['latitude'], 1),
                'longitude' => round((float) $data['longitude'], 1),
                'name' => is_string($data['city'] ?? null) ? mb_substr($data['city'], 0, 80) : null,
            ];
        } catch (\Throwable) {
            return [];
        }
    }

    private function forecast(array $location): array
    {
        try {
            $parameters = [
                'latitude' => $location['latitude'],
                'longitude' => $location['longitude'],
                'current' => 'temperature_2m,weather_code,cloud_cover,precipitation,wind_speed_10m,wind_direction_10m,wind_gusts_10m,is_day',
                'daily' => 'sunrise,sunset',
                'forecast_days' => 2,
                'timezone' => 'auto',
                'timeformat' => 'unixtime',
                'wind_speed_unit' => 'ms',
            ];
            $apiKey = config('services.ambient_weather.api_key');
            if ($apiKey) {
                $parameters['apikey'] = $apiKey;
            }
            $response = Http::connectTimeout(2)->timeout(4)->get(
                config('services.ambient_weather.url', 'https://api.open-meteo.com/v1/forecast'),
                $parameters,
            );
            $data = $response->json();
            $current = is_array($data) ? ($data['current'] ?? null) : null;
            if (! $response->successful() || ! is_array($current)
                || ! is_numeric($current['weather_code'] ?? null) || ! is_numeric($current['time'] ?? null)
                || abs(now()->timestamp - (int) $current['time']) > 5400) {
                return ['available' => false];
            }
            $number = static fn (string $key, float $min, float $max): ?float => is_numeric($current[$key] ?? null) && is_finite((float) $current[$key])
                    ? max($min, min($max, (float) $current[$key])) : null;

            return [
                'available' => true,
                'weather_code' => (int) $current['weather_code'],
                'observed_at' => (int) $current['time'],
                'temperature' => $number('temperature_2m', -100, 70),
                'cloud_cover' => $number('cloud_cover', 0, 100),
                'precipitation' => $number('precipitation', 0, 200),
                'wind_speed' => $number('wind_speed_10m', 0, 100),
                'wind_gusts' => $number('wind_gusts_10m', 0, 120),
                'wind_direction' => $number('wind_direction_10m', 0, 360),
                'is_day' => ($current['is_day'] ?? null) === 1,
                'sunrise' => array_values(array_filter($data['daily']['sunrise'] ?? [], 'is_numeric')),
                'sunset' => array_values(array_filter($data['daily']['sunset'] ?? [], 'is_numeric')),
                'source' => 'https://open-meteo.com/',
            ];
        } catch (\Throwable) {
            return ['available' => false];
        }
    }
}
