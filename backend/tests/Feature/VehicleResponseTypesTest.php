<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Aplikasi mengirim tahun dan kapasitas mesin sebagai form multipart (semua
 * berupa teks). Respons tetap harus berupa ANGKA, karena klien mem-parse
 * `year`/`engine_capacity` sebagai num - sebelumnya respons menggemakan teks
 * "2016" dan aplikasi gagal dengan "type 'String' is not a subtype of 'num'"
 * tepat setelah kendaraan berhasil disimpan.
 */
class VehicleResponseTypesTest extends TestCase
{
    use RefreshDatabase;

    private function payload(array $override = []): array
    {
        return $override + [
            'vehicle_name' => 'Avanza Uji',
            'fuel_type' => 'Bensin',
            'year' => '2016',
            'engine_capacity' => '1500',
            'status' => 'aktif',
            'plate_number' => 'B1234XYZ',
        ];
    }

    public function test_menambah_kendaraan_mengembalikan_tahun_dan_kapasitas_sebagai_angka(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user, 'sanctum')
            ->post('/api/vehicles', $this->payload(), ['Accept' => 'application/json'])
            ->assertCreated();

        $data = $response->json('data');
        $this->assertSame(2016, $data['year']);
        $this->assertSame(1500, $data['engine_capacity']);
    }

    public function test_mengubah_kendaraan_mengembalikan_tahun_dan_kapasitas_sebagai_angka(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::create($this->payload(['year' => 2010, 'engine_capacity' => 1200, 'user_id' => $user->id]));

        $response = $this->actingAs($user, 'sanctum')
            ->post('/api/vehicles/'.$vehicle->id, $this->payload(['year' => '2018', 'engine_capacity' => '1800']), ['Accept' => 'application/json'])
            ->assertSuccessful();

        $data = $response->json('data');
        $this->assertSame(2018, $data['year']);
        $this->assertSame(1800, $data['engine_capacity']);
    }

    public function test_daftar_dan_detail_kendaraan_tetap_berupa_angka(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::create($this->payload(['user_id' => $user->id]));

        $list = $this->actingAs($user, 'sanctum')->getJson('/api/vehicles')->assertOk()->json('data');
        $this->assertSame(2016, $list[0]['year']);
        $this->assertSame(1500, $list[0]['engine_capacity']);

        $detail = $this->actingAs($user, 'sanctum')->getJson('/api/vehicles/'.$vehicle->id)->assertOk()->json('data');
        $this->assertSame(2016, $detail['year']);
        $this->assertSame(1500, $detail['engine_capacity']);
    }
}
