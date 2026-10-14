<?php

namespace App\Services;

use App\Models\LoginLog;
use App\Models\User;

/**
 * Menilai apakah sebuah login layak ditandai "tidak lazim" dibanding
 * riwayat login sukses sebelumnya milik akun yang sama.
 *
 * Sinyal utamanya IP: login dari IP yang sudah pernah dipakai sebelumnya
 * tidak pernah ditandai, berapa pun lamanya jeda - jaringan rumah/kantor
 * yang IP publiknya statis seharusnya tidak terus-menerus memicu alarm.
 * Untuk IP baru, levelnya ditentukan dari kecocokan negara dengan login
 * terakhir (lewat LoginActivityLocationService, yang sudah di-cache 30 hari
 * per IP) - beda negara dianggap "tinggi", masih senegara dianggap "sedang".
 * Login pertama seumur hidup akun tidak pernah ditandai (tidak ada riwayat
 * untuk dibandingkan).
 */
class LoginAnomalyService
{
    private const HISTORY_LIMIT = 50;

    public function __construct(private readonly LoginActivityLocationService $locations) {}

    /** @return array{is_unusual: bool, risk_level: ?string} */
    public function evaluate(User $user, ?string $ip): array
    {
        $none = ['is_unusual' => false, 'risk_level' => null];

        if (! $ip) {
            return $none;
        }

        $priorIps = LoginLog::where('user_id', $user->id)
            ->whereNotNull('ip_address')
            ->orderByDesc('logged_in_at')
            ->limit(self::HISTORY_LIMIT)
            ->pluck('ip_address');

        // Login pertama akun ini: tidak ada dasar pembanding.
        if ($priorIps->isEmpty()) {
            return $none;
        }

        if ($priorIps->contains($ip)) {
            return $none;
        }

        $currentCountry = $this->countryOf($this->locations->resolve($ip));
        $recentCountry = $this->countryOf($this->locations->resolve($priorIps->first()));

        $riskLevel = ($currentCountry !== null && $currentCountry === $recentCountry)
            ? 'medium'
            : 'high';

        return ['is_unusual' => true, 'risk_level' => $riskLevel];
    }

    private function countryOf(?string $location): ?string
    {
        if (! $location) {
            return null;
        }

        $parts = array_map('trim', explode(',', $location));
        $country = end($parts);

        return $country !== '' ? $country : null;
    }
}
