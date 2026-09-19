<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/**
 * Resolves a human-readable location for a login IP address.
 *
 * This is intentionally IP geolocation, not device GPS: a login request
 * cannot safely claim a GPS position and a browser may not grant location
 * permission. The result therefore describes the network's approximate
 * city/country and must never be represented as an exact user location.
 */
class LoginActivityLocationService
{
    private const LOCAL_NETWORK_LABEL = 'Jaringan lokal / pengembangan';

    /**
     * Return a useful label immediately for addresses that cannot be
     * geolocated on the public internet. Public IPs are resolved when the
     * activity list is read so a successful login is never delayed by a
     * third-party geolocation service.
     */
    public function initialLocation(?string $ip): ?string
    {
        if (! $ip) {
            return null;
        }

        return $this->isPublicIp($ip) ? null : self::LOCAL_NETWORK_LABEL;
    }

    /**
     * Resolve an approximate city/country from a public IP. A cached value is
     * used for repeated logins from the same network and null is returned if
     * the provider is unavailable; activity history itself must still load.
     */
    public function resolve(?string $ip): ?string
    {
        if (! $ip) {
            return null;
        }

        if (! $this->isPublicIp($ip)) {
            return self::LOCAL_NETWORK_LABEL;
        }

        $cacheKey = 'login-ip-location:'.hash('sha256', $ip);

        try {
            return Cache::remember($cacheKey, now()->addDays(30), fn (): ?string => $this->lookup($ip));
        } catch (\Throwable) {
            // Cache is only an optimization. A cache outage must not turn
            // account activity into a 500 response.
            return $this->lookup($ip);
        }
    }

    private function isPublicIp(?string $ip): bool
    {
        return (bool) ($ip && filter_var(
            $ip,
            FILTER_VALIDATE_IP,
            FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE,
        ));
    }

    private function lookup(string $ip): ?string
    {
        try {
            $response = Http::timeout(2)->get("https://ipapi.co/{$ip}/json/");
            if (! $response->successful()) {
                return null;
            }

            $data = $response->json();
            if (! is_array($data) || isset($data['error'])) {
                return null;
            }

            $city = $data['city'] ?? null;
            $region = $data['region'] ?? null;
            $country = $data['country_name'] ?? null;
            $parts = array_values(array_filter([$city, $region, $country]));

            return $parts !== [] ? implode(', ', array_unique($parts)) : null;
        } catch (\Throwable) {
            return null;
        }
    }
}
