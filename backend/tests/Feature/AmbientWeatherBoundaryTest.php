<?php

namespace Tests\Feature;

use App\Services\AmbientWeatherService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Factory;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AmbientWeatherBoundaryTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        Http::swap(new Factory);
        Http::preventStrayRequests();
        config(['services.ambient_weather.url' => 'https://api.open-meteo.com/v1/forecast']);
        $this->withServerVariables(['REMOTE_ADDR' => '8.8.8.8']);
    }

    public function test_out_of_range_geolocation_skips_forecast_and_reuses_negative_cache(): void
    {
        Http::fake([
            'ipapi.co/*' => Http::response(['latitude' => 91, 'longitude' => 106]),
        ]);

        $this->getJson('/api/ambient-weather')->assertOk()
            ->assertExactJson(['available' => false]);
        $this->getJson('/api/ambient-weather')->assertOk()
            ->assertExactJson(['available' => false]);

        Http::assertSentCount(1);
    }

    public function test_observation_at_freshness_boundary_normalizes_optional_values(): void
    {
        $this->freezeTime(function (): void {
            config(['services.ambient_weather.api_key' => 'weather-test-key']);
            Http::fake([
                'ipapi.co/*' => Http::response(['latitude' => -5.36, 'longitude' => 105.31]),
                'api.open-meteo.com/*' => Http::response([
                    'current' => [
                        'time' => now()->subSeconds(5400)->timestamp,
                        'weather_code' => 61,
                        'temperature_2m' => 'unknown',
                        'cloud_cover' => 190,
                        'precipitation' => -5,
                        'wind_speed_10m' => 110,
                        'wind_gusts_10m' => 140,
                        'wind_direction_10m' => 400,
                        'is_day' => 0,
                    ],
                    'daily' => ['sunrise' => ['unknown', 100], 'sunset' => [200, null]],
                ]),
            ]);

            $this->getJson('/api/ambient-weather')->assertOk()
                ->assertJsonPath('available', true)
                ->assertJsonPath('temperature', null)
                ->assertJsonPath('cloud_cover', 100)
                ->assertJsonPath('precipitation', 0)
                ->assertJsonPath('wind_speed', 100)
                ->assertJsonPath('wind_gusts', 120)
                ->assertJsonPath('wind_direction', 360)
                ->assertJsonPath('is_day', false)
                ->assertJsonPath('location', null)
                ->assertJsonPath('sunrise', [100])
                ->assertJsonPath('sunset', [200]);

            Http::assertSent(function ($request): bool {
                if (parse_url($request->url(), PHP_URL_HOST) !== 'api.open-meteo.com') {
                    return false;
                }

                parse_str(parse_url($request->url(), PHP_URL_QUERY) ?? '', $query);

                return ($query['latitude'] ?? null) === '-5.4'
                    && ($query['longitude'] ?? null) === '105.3'
                    && ($query['apikey'] ?? null) === 'weather-test-key';
            });
        });
    }

    public function test_forecast_connection_failure_degrades_gracefully(): void
    {
        Http::fake([
            'ipapi.co/*' => Http::response(['latitude' => -5.3, 'longitude' => 105.3]),
            'api.open-meteo.com/*' => Http::failedConnection(),
        ]);

        $this->getJson('/api/ambient-weather')->assertOk()
            ->assertJsonPath('available', false)
            ->assertJsonPath('approximate', true);
    }

    public function test_geolocation_cache_exception_degrades_gracefully(): void
    {
        Cache::shouldReceive('get')->with('ambient-geo:'.hash('sha256', '8.8.8.8'))
            ->once()->andThrow(new \RuntimeException('Cache unavailable'));
        Http::fake();

        $result = app(AmbientWeatherService::class)->current('8.8.8.8');

        $this->assertSame(['available' => false], $result);
        Http::assertNothingSent();
    }
}
