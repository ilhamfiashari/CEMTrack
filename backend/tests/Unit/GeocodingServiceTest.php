<?php

namespace Tests\Unit;

use App\Services\GeocodingService;
use Illuminate\Http\Client\Factory;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use Tests\TestCase;

class GeocodingServiceTest extends TestCase
{
    private GeocodingService $service;

    protected function setUp(): void
    {
        parent::setUp();
        Http::swap(new Factory);
        Http::preventStrayRequests();
        $this->service = new GeocodingService;
    }

    public function test_named_point_of_interest_has_priority_over_address_components(): void
    {
        Http::fake([
            '*' => Http::response([
                'name' => 'Gedung Kuliah Umum',
                'address' => ['road' => 'Jalan Terusan Ryacudu'],
            ]),
        ]);

        $this->assertSame(
            'Gedung Kuliah Umum',
            $this->service->reverseGeocode(-5.3599, 105.3129),
        );
        Http::assertSent(fn (Request $request) => $request['lat'] === -5.3599
            && $request['lon'] === 105.3129
            && $request->hasHeader('User-Agent')
        );
    }

    public function test_address_fallback_uses_most_specific_available_component(): void
    {
        Http::fake([
            '*' => Http::response([
                'address' => [
                    'road' => 'Jalan Uji',
                    'city' => 'Bandar Lampung',
                ],
            ]),
        ]);

        $this->assertSame('Jalan Uji', $this->service->reverseGeocode(-5.3, 105.3));
    }

    public function test_blank_name_falls_through_to_address_components(): void
    {
        // Nominatim mengembalikan "name": "" (bukan null) untuk titik yang
        // bukan POI bernama - kasus paling umum untuk titik akhir perjalanan
        // yang berhenti di tengah jalan. Dulu string kosong ini dianggap
        // sebagai nama yang sah sehingga lokasi tersimpan melompong.
        Http::fake([
            '*' => Http::response([
                'name' => '',
                'display_name' => 'Sumberagung, Lampung Selatan, Lampung, Indonesia',
                'address' => [
                    'village' => 'Sumberagung',
                    'county' => 'Lampung Selatan',
                ],
            ]),
        ]);

        $this->assertSame('Sumberagung', $this->service->reverseGeocode(-5.5, 105.5));
    }

    public function test_display_name_is_used_when_no_address_component_matches(): void
    {
        Http::fake([
            '*' => Http::response([
                'name' => '   ',
                'display_name' => 'Way Huwi, Lampung Selatan, Indonesia',
                'address' => ['country' => 'Indonesia'],
            ]),
        ]);

        $this->assertSame('Way Huwi', $this->service->reverseGeocode(-5.35, 105.31));
    }

    public function test_empty_or_unsuccessful_response_returns_null(): void
    {
        Http::fakeSequence()
            ->push([], 200)
            ->push(['message' => 'busy'], 503);

        $this->assertNull($this->service->reverseGeocode(-5.3, 105.3));
        $this->assertNull($this->service->reverseGeocode(-5.3, 105.3));
    }

    public function test_transport_exception_is_contained_and_returns_null(): void
    {
        Http::fake(fn () => throw new RuntimeException('network unavailable'));

        $this->assertNull($this->service->reverseGeocode(-5.3, 105.3));
    }
}
