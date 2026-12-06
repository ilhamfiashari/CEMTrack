<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use App\Services\GeocodingService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TripHistoryRegressionTest extends TestCase
{
    use RefreshDatabase;

    public function test_filtered_totals_stay_constant_across_pages_and_sort_order(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();
        $secondVehicle = Vehicle::factory()->for($user)->create();
        $factory = ChemTracking::factory()->for($user)->for($vehicle);
        $first = $factory->withEmission(3, 100, 0, 0)->onDate('2026-12-04 08:00:00')
            ->create(['start_location_name' => 'Terminal Utara', 'duration' => '00:10:00']);
        $second = $factory->withEmission(5, 200, 1, 0)->onDate('2026-12-04 09:00:00')
            ->create(['end_location_name' => 'Terminal Selatan', 'duration' => '00:20:00']);
        $factory->onDate('2026-12-03 08:00:00')->create(['start_location_name' => 'Terminal Lama']);
        $factory->onDate('2026-12-04 10:00:00')->create(['end_location_name' => 'Pasar']);
        $factory->for($secondVehicle)->onDate('2026-12-04 10:00:00')
            ->create(['end_location_name' => 'Terminal Timur']);

        $this->actingAs($user, 'sanctum');
        $url = '/api/trips?'.http_build_query([
            'vehicle_id' => $vehicle->id,
            'start_date' => '2026-12-04',
            'end_date' => '2026-12-04',
            'q' => 'Terminal',
            'per_page' => 1,
        ]);
        foreach ([[1, 'asc', $first], [2, 'asc', $second], [1, 'desc', $second]] as [$page, $sort, $trip]) {
            $response = $this->getJson("{$url}&page={$page}&sort={$sort}")->assertOk()
                ->assertJsonCount(1, 'data')
                ->assertJsonPath('data.0.id', $trip->id)
                ->assertJsonPath('meta.total', 2)
                ->assertJsonPath('meta.totals.trips', 2)
                ->assertJsonPath('meta.totals.duration_minutes', 30);

            $this->assertEquals(8.0, $response->json('meta.totals.distance_km'));
            $this->assertEqualsWithDelta(57.2, $response->json('meta.totals.emission_gram'), 0.00001);
        }
    }

    public function test_geocoding_keeps_device_name_when_only_one_lookup_succeeds(): void
    {
        $this->mock(GeocodingService::class)->shouldReceive('reverseGeocodeMany')
            ->once()
            ->with([['lat' => -5.4, 'lng' => 105.2], ['lat' => -5.5, 'lng' => 105.3]])
            ->andReturn([null, '  Tujuan dari penyedia  ']);
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();

        $response = $this->actingAs($user, 'sanctum')->postJson('/api/chem-track', [
            'vehicle_id' => $vehicle->id,
            'distance' => 5,
            'duration' => '00:15:00',
            'co2' => 50,
            'ch4' => 0,
            'n2o' => 0,
            'traffic_condition' => 'Tidak Macet',
            'start_lat' => -5.4,
            'start_lng' => 105.2,
            'end_lat' => -5.5,
            'end_lng' => 105.3,
            'start_location_name' => 'Awal dari perangkat',
            'end_location_name' => 'Tujuan dari perangkat',
        ])->assertCreated()
            ->assertJsonPath('data.start_location_name', 'Awal dari perangkat')
            ->assertJsonPath('data.end_location_name', 'Tujuan dari penyedia');

        $this->getJson('/api/chem-track/'.$response->json('data.id'))->assertOk()
            ->assertJsonPath('start_location_name', 'Awal dari perangkat')
            ->assertJsonPath('end_location_name', 'Tujuan dari penyedia');
    }

    public function test_owner_and_admin_receive_the_same_legacy_trip_detail(): void
    {
        $user = User::factory()->create();
        $admin = User::factory()->create(['role' => 'admin']);
        $vehicle = Vehicle::factory()->for($user)->create();
        $trip = ChemTracking::factory()->for($user)->for($vehicle)->create([
            'duration' => '00:00:00',
            'start_lat' => 0,
            'start_lng' => 0,
            'route_points' => null,
        ]);

        $owner = $this->actingAs($user, 'sanctum')->getJson("/api/chem-track/{$trip->id}")->assertOk();
        $staff = $this->actingAs($admin, 'sanctum')->getJson("/api/admin/chem-track/{$trip->id}")->assertOk();

        $this->assertSame($owner->json(), $staff->json());
        $this->assertSame([], $owner->json('route_points'));
        $this->assertSame(0, $owner->json('duration_minutes'));
        $this->assertContains($owner->json('start_lat'), [0, 0.0]);
        $this->assertContains($owner->json('start_lng'), [0, 0.0]);
        $this->assertEquals(0, $owner->json('avg_speed_kmh'));
    }
}
