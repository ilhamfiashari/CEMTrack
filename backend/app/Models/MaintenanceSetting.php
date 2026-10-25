<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;

/**
 * Status mode maintenance (satu baris, id = 1).
 *
 * Penegakannya SEPENUHNYA di server (App\Http\Middleware\EnforceMaintenance
 * dan AuthController::completeLogin); tampilan di aplikasi hanyalah
 * cerminannya. Status dibaca lewat snapshot ber-cache pendek supaya setiap
 * request API tidak menambah query ke database.
 */
class MaintenanceSetting extends Model
{
    public const CACHE_KEY = 'maintenance:snapshot';

    /** Detik. Perubahan dari panel admin menghapus cache seketika; ini hanya jaring pengaman. */
    private const CACHE_TTL = 10;

    /** Batas tertinggi rentang maintenance yang bisa dijadwalkan (hari). */
    public const MAX_DURATION_DAYS = 14;

    public const MESSAGE_MAX_LENGTH = 300;

    protected $fillable = ['is_enabled', 'starts_at', 'ends_at', 'message', 'updated_by'];

    protected function casts(): array
    {
        return [
            'is_enabled' => 'boolean',
            'starts_at' => 'immutable_datetime',
            'ends_at' => 'immutable_datetime',
        ];
    }

    public static function current(): self
    {
        $row = self::query()->find(1);
        if ($row === null) {
            // id sengaja bukan $fillable, jadi diisi eksplisit: snapshot()
            // selalu membaca baris id = 1, bukan "baris pertama apa pun".
            $row = new self();
            $row->forceFill(['id' => 1, 'is_enabled' => false])->save();
        }

        return $row;
    }

    public static function forgetCache(): void
    {
        Cache::forget(self::CACHE_KEY);
    }

    /**
     * @return array{enabled: bool, starts_at: ?string, ends_at: ?string, message: ?string}
     */
    public static function snapshot(): array
    {
        return Cache::remember(self::CACHE_KEY, self::CACHE_TTL, function (): array {
            $row = self::query()->find(1);

            return [
                'enabled' => (bool) $row?->is_enabled,
                'starts_at' => $row?->starts_at?->toIso8601String(),
                'ends_at' => $row?->ends_at?->toIso8601String(),
                'message' => $row?->message,
            ];
        });
    }

    /** Aktif bila saklar menyala dan sekarang berada di dalam jendela waktunya. */
    public static function isActive(?CarbonImmutable $now = null): bool
    {
        $s = self::snapshot();
        if (! $s['enabled']) {
            return false;
        }

        $now ??= CarbonImmutable::now();
        if ($s['starts_at'] !== null && $now->lt(CarbonImmutable::parse($s['starts_at']))) {
            return false;
        }

        // Lewat waktu berakhir = berakhir sendiri, tanpa perlu ada yang mematikan.
        return $s['ends_at'] === null || $now->lt(CarbonImmutable::parse($s['ends_at']));
    }

    /**
     * Payload untuk endpoint publik. Hanya berisi apa yang perlu diketahui
     * pengunjung - tidak ada identitas admin atau data internal.
     *
     * @return array<string, mixed>
     */
    public static function publicPayload(?CarbonImmutable $now = null): array
    {
        $now ??= CarbonImmutable::now();
        $s = self::snapshot();
        $active = self::isActive($now);

        return [
            'active' => $active,
            'scheduled' => $s['enabled'] && ! $active
                && $s['starts_at'] !== null
                && $now->lt(CarbonImmutable::parse($s['starts_at'])),
            'starts_at' => $s['enabled'] ? $s['starts_at'] : null,
            'ends_at' => $s['enabled'] ? $s['ends_at'] : null,
            'message' => $s['enabled'] ? $s['message'] : null,
            // Dikirim supaya klien dengan jam perangkat yang meleset tetap
            // menghitung sisa waktu dengan benar.
            'server_time' => $now->toIso8601String(),
        ];
    }

    /** Respons 503 standar untuk permintaan yang diblokir selama maintenance. */
    public static function blockedResponse(): JsonResponse
    {
        $now = CarbonImmutable::now();
        $payload = self::publicPayload($now);
        $retry = 60;
        if ($payload['ends_at'] !== null) {
            $retry = max(15, min(3600, (int) $now->diffInSeconds(CarbonImmutable::parse($payload['ends_at']), false)));
        }

        return response()->json([
            'message' => 'Sistem sedang dalam pemeliharaan. Silakan coba lagi nanti.',
            'maintenance' => true,
            'maintenance_status' => $payload,
        ], 503)->header('Retry-After', (string) $retry);
    }
}
