<?php

namespace Tests\Fuzz;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Random\Engine\Mt19937;
use Random\Randomizer;
use Tests\TestCase;

class TripDetailPropertyTest extends TestCase
{
    use RefreshDatabase;

    public function test_trip_detail_preserves_route_and_derives_average_speed_from_distance(): void
    {
        $seed = FuzzGenerator::seedFromEnv(20261205);
        $random = new Randomizer(new Mt19937($seed + 2));
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();
        $this->actingAs($user, 'sanctum');

        for ($index = 0; $index < 24; $index++) {
            $minutes = $index === 0 ? 0 : $random->getInt(1, 720);
            $hundredths = $random->getInt(0, 25000);
            $distance = $hundredths / 100;
            $duration = sprintf('%02d:%02d:00', intdiv($minutes, 60), $minutes % 60);
            $route = null;
            if ($index % 3 !== 0) {
                $route = [
                    ['lat' => $random->getInt(-900, 900) / 10, 'lng' => $random->getInt(-1800, 1800) / 10],
                    ['lat' => $random->getInt(-900, 900) / 10, 'lng' => $random->getInt(-1800, 1800) / 10],
                ];
            }
            $trip = ChemTracking::factory()->for($user)->for($vehicle)->create([
                'duration' => $duration,
                'distance' => $distance,
                'avg_speed' => 7,
                'route_points' => $route,
            ]);

            $response = $this->getJson("/api/chem-track/{$trip->id}")
                ->assertOk()
                ->assertJsonPath('id', $trip->id)
                ->assertJsonPath('duration_minutes', $minutes);

            $context = "seed={$seed} case={$index}";
            // Dihitung dengan bilangan bulat (6 * d / m, setengah ke atas)
            // supaya pembandingnya tidak ikut membawa galat pecahan.
            $expected = $minutes === 0 ? 0 : intdiv(12 * $hundredths + $minutes, 2 * $minutes) / 10;
            $this->assertEqualsWithDelta($expected, $response->json('avg_speed_kmh'), 0.00001, $context);
            $this->assertEqualsWithDelta($distance, $response->json('distance_km'), 0.00001, $context);
            $this->assertEquals($route ?? [], $response->json('route_points'), $context);
        }
    }

    /**
     * 10,65 km/jam harus menjadi 10,7 dari jarak dan durasi mana pun.
     * Pasangan pertama meleset kalau dihitung jarak * 60 / menit, yang
     * kedua kalau dihitung jarak / (menit / 60).
     */
    public function test_a_speed_that_falls_on_a_half_is_rounded_up(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();
        $this->actingAs($user, 'sanctum');

        foreach ([[0.71, '00:04:00'], [2.13, '00:12:00']] as [$distance, $duration]) {
            $trip = ChemTracking::factory()->for($user)->for($vehicle)->create([
                'duration' => $duration,
                'distance' => $distance,
            ]);

            $this->getJson("/api/chem-track/{$trip->id}")
                ->assertOk()
                ->assertJsonPath('avg_speed_kmh', 10.7);
        }
    }
}
