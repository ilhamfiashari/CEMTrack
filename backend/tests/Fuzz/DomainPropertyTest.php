<?php

namespace Tests\Fuzz;

use App\Models\MaintenanceSetting;
use App\Support\Pagination;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Random\Engine\Mt19937;
use Random\Randomizer;
use Tests\TestCase;

class DomainPropertyTest extends TestCase
{
    private const CASES = 256;

    public function test_numeric_page_sizes_respect_the_configured_limit(): void
    {
        $seed = FuzzGenerator::seedFromEnv(20261205);
        $random = new Randomizer(new Mt19937($seed));

        for ($index = 0; $index < self::CASES; $index++) {
            $max = $random->getInt(1, 100);
            $default = $random->getInt(1, $max);
            $number = $random->getInt(-2000, 3000) / 10;
            $asText = $random->getInt(0, 1) === 1;
            $raw = $asText ? number_format($number, 1, '.', '') : $number;
            $context = "seed={$seed} case={$index}";

            $actual = Pagination::perPage(new Request(['per_page' => $raw]), $default, $max);

            $this->assertGreaterThanOrEqual(1, $actual, $context);
            $this->assertLessThanOrEqual($max, $actual, $context);
            if ($number >= 1 && $number <= $max) {
                $this->assertSame((int) $number, $actual, $context);
            }
            $this->assertSame(
                $default,
                Pagination::perPage(new Request(['per_page' => ['size' => $raw]]), $default, $max),
                $context,
            );
        }
    }

    public function test_maintenance_snapshot_obeys_time_order_and_enabled_flag(): void
    {
        $seed = FuzzGenerator::seedFromEnv(20261205);
        $random = new Randomizer(new Mt19937($seed + 1));
        $epoch = CarbonImmutable::parse('2026-12-05T12:00:00Z');

        try {
            for ($index = 0; $index < self::CASES; $index++) {
                $start = $random->getInt(-600, 600);
                $finish = $start + $random->getInt(1, 7200);
                $hasEnd = $random->getInt(0, 4) > 0;
                $enabled = $random->getInt(0, 3) > 0;
                $offsets = [$start - 1, $start, $finish - 1, $finish, $finish + 1];
                $nowOffset = $offsets[$random->getInt(0, count($offsets) - 1)];
                $now = $epoch->addSeconds($nowOffset);
                $context = "seed={$seed} case={$index}";

                Cache::put(MaintenanceSetting::CACHE_KEY, [
                    'enabled' => $enabled,
                    'starts_at' => $epoch->addSeconds($start)->toIso8601String(),
                    'ends_at' => $hasEnd ? $epoch->addSeconds($finish)->toIso8601String() : null,
                    'message' => 'Jadwal uji',
                ], 60);

                $snapshot = MaintenanceSetting::publicPayload($now);
                $this->assertSame($enabled && $nowOffset < $start, $snapshot['scheduled'], $context);
                $this->assertSame(
                    $enabled && $nowOffset >= $start && (! $hasEnd || $nowOffset < $finish),
                    $snapshot['active'],
                    $context,
                );
                $this->assertSame($now->toIso8601String(), $snapshot['server_time'], $context);
                $this->assertSame($enabled ? 'Jadwal uji' : null, $snapshot['message'], $context);
            }
        } finally {
            MaintenanceSetting::forgetCache();
        }
    }
}
