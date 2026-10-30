<?php

namespace Tests\Feature;

use App\Models\MaintenanceSetting;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Factory;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AmbientWeatherTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        // Replace the base suite's catch-all Nominatim response.
        Http::swap(new Factory);
        Http::preventStrayRequests();
    }

    private function providers(int $code = 65): void
    {
        Http::preventStrayRequests();
        Http::fake([
            'ipapi.co/*' => Http::response([
                'latitude' => -5.36, 'longitude' => 105.31, 'city' => 'Bandar Lampung',
            ]),
            'api.open-meteo.com/*' => Http::response([
                'current' => [
                    'time' => now()->timestamp, 'weather_code' => $code,
                    'temperature_2m' => 27.1, 'cloud_cover' => 95,
                    'precipitation' => 8.2, 'wind_speed_10m' => 8,
                    'wind_gusts_10m' => 15, 'wind_direction_10m' => 230,
                    'is_day' => 1,
                ],
                'daily' => [
                    'sunrise' => [now()->startOfDay()->addHours(6)->timestamp],
                    'sunset' => [now()->startOfDay()->addHours(18)->timestamp],
                ],
            ]),
        ]);
    }

    private function publicClient(): static
    {
        return $this->withServerVariables(['REMOTE_ADDR' => '8.8.8.8']);
    }

    public function test_public_weather_is_normalized_cached_and_has_no_ip_or_coordinates(): void
    {
        Cache::flush();
        $this->providers();
        $response = $this->publicClient()->getJson('/api/ambient-weather')->assertOk()
            ->assertJsonPath('available', true)
            ->assertJsonPath('weather_code', 65)
            ->assertJsonPath('location', 'Bandar Lampung')
            ->assertJsonPath('approximate', true)
            ->assertJsonPath('wind_speed', 8);
        $this->assertArrayNotHasKey('ip', $response->json());
        $this->assertArrayNotHasKey('latitude', $response->json());
        $this->assertArrayNotHasKey('longitude', $response->json());
        $this->publicClient()->getJson('/api/ambient-weather')->assertOk();
        Http::assertSentCount(2);
        Http::assertSent(fn ($request) => str_contains($request->url(), 'open-meteo.com')
            && $request['timeformat'] === 'unixtime' && $request['wind_speed_unit'] === 'ms');
    }

    public function test_weather_remains_available_during_maintenance(): void
    {
        Cache::flush();
        $this->providers(95);
        MaintenanceSetting::current()->fill(['is_enabled' => true, 'ends_at' => now()->addHour()])->save();
        MaintenanceSetting::forgetCache();
        $this->publicClient()->getJson('/api/ambient-weather')->assertOk()
            ->assertJsonPath('weather_code', 95);
        $this->getJson('/api/user')->assertStatus(503);
    }

    public function test_private_network_does_not_use_the_servers_location_or_spoofed_query(): void
    {
        Http::fake();
        $this->getJson('/api/ambient-weather?ip=8.8.8.8&latitude=1&longitude=2')->assertOk()
            ->assertExactJson(['available' => false]);
        Http::assertNothingSent();
    }

    public function test_provider_failure_is_non_blocking_and_not_reported_as_clear_weather(): void
    {
        Cache::flush();
        Http::fake(['ipapi.co/*' => Http::response(['error' => true], 429)]);
        $this->publicClient()->getJson('/api/ambient-weather')->assertOk()
            ->assertExactJson(['available' => false]);
    }

    public function test_stale_observations_are_rejected(): void
    {
        Cache::flush();
        Http::fake([
            'ipapi.co/*' => Http::response(['latitude' => -5.3, 'longitude' => 105.3]),
            'api.open-meteo.com/*' => Http::response([
                'current' => ['time' => now()->subHours(2)->timestamp, 'weather_code' => 71],
            ]),
        ]);
        $this->publicClient()->getJson('/api/ambient-weather')->assertOk()
            ->assertJsonPath('available', false);
    }

    public function test_weather_upstream_outage_is_cached(): void
    {
        Cache::flush();
        Http::fake([
            'ipapi.co/*' => Http::response(['latitude' => -5.3, 'longitude' => 105.3]),
            'api.open-meteo.com/*' => Http::response([], 503),
        ]);
        $this->publicClient()->getJson('/api/ambient-weather')->assertOk()->assertJsonPath('available', false);
        $this->publicClient()->getJson('/api/ambient-weather')->assertOk()->assertJsonPath('available', false);
        Http::assertSentCount(2);
    }

    public function test_geolocation_failure_retries_after_one_minute_without_sliding_expiry(): void
    {
        Cache::flush();
        Http::fake([
            'ipapi.co/*' => Http::sequence()->push([], 429)
                ->push(['latitude' => -5.3, 'longitude' => 105.3]),
            'api.open-meteo.com/*' => Http::response([
                'current' => ['time' => now()->timestamp, 'weather_code' => 0],
            ]),
        ]);
        $this->publicClient()->getJson('/api/ambient-weather')->assertJsonPath('available', false);
        $this->travel(45)->seconds();
        $this->publicClient()->getJson('/api/ambient-weather')->assertJsonPath('available', false);
        $this->travel(20)->seconds();
        $this->publicClient()->getJson('/api/ambient-weather')->assertJsonPath('available', true);
        Http::assertSentCount(3);
    }
}
