<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Aturan validasi input. Fokusnya pada nilai yang tidak masuk akal secara
 * fisik (jarak negatif, kecepatan 500 km/jam) dan payload yang bisa
 * disalahgunakan untuk membebani server.
 */
class ValidationTest extends TestCase
{
    use RefreshDatabase;

    private User $user;
    private Vehicle $vehicle;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create();
        $this->vehicle = Vehicle::factory()->for($this->user)->create();
    }

    private function trip(array $override = []): array
    {
        return array_merge([
            'vehicle_id' => $this->vehicle->id,
            'distance' => 10,
            'duration' => '00:30:00',
            'co2' => 100,
            'ch4' => 2,
            'n2o' => 0.5,
            'traffic_condition' => 'Tidak Macet',
        ], $override);
    }

    // ================================================================
    // Menyimpan perjalanan
    // ================================================================

    public static function nilaiTidakMasukAkalProvider(): array
    {
        return [
            'jarak negatif'           => ['distance', -5],
            'jarak tak wajar'         => ['distance', 999999],
            'CO2 negatif'             => ['co2', -1],
            'CH4 negatif'             => ['ch4', -1],
            'N2O negatif'             => ['n2o', -1],
            'kecepatan rata2 negatif' => ['avg_speed', -10],
            'kecepatan rata2 ekstrem' => ['avg_speed', 500],
            'kecepatan maks ekstrem'  => ['max_speed', 500],
            'lintang di luar bumi'    => ['start_lat', 200],
            'bujur di luar bumi'      => ['start_lng', 200],
        ];
    }

    #[DataProvider('nilaiTidakMasukAkalProvider')]
    public function test_menolak_nilai_yang_tidak_masuk_akal(string $field, $value): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $this->trip([$field => $value]))
            ->assertStatus(422)
            ->assertJsonValidationErrors($field);
    }

    public static function fieldWajibProvider(): array
    {
        return [
            ['vehicle_id'],
            ['distance'],
            ['duration'],
            ['co2'],
            ['ch4'],
            ['n2o'],
            ['traffic_condition'],
        ];
    }

    #[DataProvider('fieldWajibProvider')]
    public function test_field_wajib_tidak_boleh_kosong(string $field): void
    {
        $payload = $this->trip();
        unset($payload[$field]);

        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $payload)
            ->assertStatus(422)
            ->assertJsonValidationErrors($field);
    }

    public function test_menolak_kendaraan_yang_tidak_terdaftar(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $this->trip(['vehicle_id' => 999999]))
            ->assertStatus(422)
            ->assertJsonValidationErrors('vehicle_id');
    }

    public function test_waktu_selesai_tidak_boleh_mendahului_waktu_mulai(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $this->trip([
                'start_time' => '2026-08-20 10:00:00',
                'end_time' => '2026-08-20 09:00:00',
            ]))
            ->assertStatus(422)
            ->assertJsonValidationErrors('end_time');
    }

    public function test_membatasi_jumlah_titik_rute(): void
    {
        // Tanpa batas, satu request bisa dipakai menyuntikkan payload
        // sebesar apa pun ke database.
        $terlaluBanyak = array_fill(0, 2001, ['lat' => -5.35, 'lng' => 105.31]);

        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $this->trip(['route_points' => $terlaluBanyak]))
            ->assertStatus(422)
            ->assertJsonValidationErrors('route_points');
    }

    public function test_menolak_titik_rute_dengan_koordinat_tidak_valid(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $this->trip([
                'route_points' => [['lat' => 500, 'lng' => 105.31]],
            ]))
            ->assertStatus(422);
    }

    public function test_menerima_perjalanan_dengan_rute_lengkap(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/chem-track', $this->trip([
                'start_time' => '2026-08-20 09:00:00',
                'end_time' => '2026-08-20 09:30:00',
                'avg_speed' => 25.5,
                'max_speed' => 60.0,
                'route_points' => [
                    ['lat' => -5.3599, 'lng' => 105.3129],
                    ['lat' => -5.3971, 'lng' => 105.2668],
                ],
            ]))
            ->assertStatus(201);

        $this->assertDatabaseCount('chem_trackings', 1);
    }

    // ================================================================
    // Kendaraan
    // ================================================================

    public function test_kendaraan_menolak_jenis_bahan_bakar_di_luar_daftar(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/vehicles', [
                'vehicle_name' => 'Mobil Listrik',
                'fuel_type' => 'Listrik',
                'year' => 2024,
                'engine_capacity' => 1,
                'status' => 'aktif',
                'plate_number' => 'B 1 EV',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('fuel_type');
    }

    public function test_kendaraan_menolak_tahun_di_masa_depan_jauh(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/vehicles', [
                'vehicle_name' => 'Mobil Masa Depan',
                'fuel_type' => 'Bensin',
                'year' => 2999,
                'engine_capacity' => 1500,
                'status' => 'aktif',
                'plate_number' => 'B 1 XX',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('year');
    }

    public function test_kendaraan_menolak_status_di_luar_daftar(): void
    {
        $this->actingAs($this->user)
            ->postJson('/api/vehicles', [
                'vehicle_name' => 'Avanza',
                'fuel_type' => 'Bensin',
                'year' => 2020,
                'engine_capacity' => 1500,
                'status' => 'entahlah',
                'plate_number' => 'B 2 XX',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors('status');
    }

    public function test_kendaraan_baru_otomatis_dimiliki_pembuatnya(): void
    {
        // user_id tidak diambil dari request - kalaupun client mengirim
        // user_id orang lain, kendaraan tetap tercatat atas nama pembuatnya.
        $orangLain = User::factory()->create();

        $this->actingAs($this->user)
            ->postJson('/api/vehicles', [
                'vehicle_name' => 'Avanza',
                'fuel_type' => 'Bensin',
                'year' => 2020,
                'engine_capacity' => 1500,
                'status' => 'aktif',
                'plate_number' => 'B 3 XX',
                'user_id' => $orangLain->id,
            ])
            ->assertStatus(201);

        $this->assertDatabaseHas('vehicles', [
            'plate_number' => 'B 3 XX',
            'user_id' => $this->user->id,
        ]);
    }

    // ================================================================
    // Reverse geocoding
    // ================================================================

    public function test_geocode_menolak_koordinat_di_luar_jangkauan(): void
    {
        $this->actingAs($this->user)
            ->getJson('/api/geocode/reverse?lat=200&lng=105')
            ->assertStatus(422)
            ->assertJsonValidationErrors('lat');
    }

    public function test_geocode_menolak_permintaan_tanpa_koordinat(): void
    {
        $this->actingAs($this->user)
            ->getJson('/api/geocode/reverse')
            ->assertStatus(422);
    }
}
