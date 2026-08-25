<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Kepemilikan data: pengguna hanya boleh menyentuh miliknya sendiri.
 *
 * Semua pengujian di sini memakai pola yang sama - dua akun berbeda, lalu
 * akun pertama mencoba mengakses data akun kedua hanya dengan menebak ID.
 * Ini kelas kerentanan yang dikenal sebagai broken access control, dan
 * gampang lolos kalau controller cuma melakukan lookup ID polos tanpa
 * memeriksa pemiliknya.
 */
class DataOwnershipTest extends TestCase
{
    use RefreshDatabase;

    private User $pemilik;
    private User $penyusup;
    private Vehicle $kendaraan;

    protected function setUp(): void
    {
        parent::setUp();

        $this->pemilik = User::factory()->create();
        $this->penyusup = User::factory()->create();
        $this->kendaraan = Vehicle::factory()->for($this->pemilik)->create();
    }

    // ================================================================
    // Kendaraan
    // ================================================================

    public function test_pengguna_lain_tidak_bisa_melihat_detail_kendaraan_orang(): void
    {
        $this->actingAs($this->penyusup)
            ->getJson("/api/vehicles/{$this->kendaraan->id}")
            ->assertStatus(403);
    }

    public function test_pengguna_lain_tidak_bisa_mengubah_kendaraan_orang(): void
    {
        $this->actingAs($this->penyusup)
            ->postJson("/api/vehicles/{$this->kendaraan->id}", [
                'vehicle_name' => 'Dibajak',
                'fuel_type' => 'Bensin',
                'year' => 2020,
                'engine_capacity' => 1500,
                'status' => 'aktif',
                'plate_number' => 'B 0000 XX',
            ])
            ->assertStatus(403);

        $this->assertNotSame('Dibajak', $this->kendaraan->fresh()->vehicle_name);
    }

    public function test_pengguna_lain_tidak_bisa_menghapus_kendaraan_orang(): void
    {
        $this->actingAs($this->penyusup)
            ->deleteJson("/api/vehicles/{$this->kendaraan->id}")
            ->assertStatus(403);

        $this->assertDatabaseHas('vehicles', ['id' => $this->kendaraan->id]);
    }

    public function test_daftar_kendaraan_hanya_berisi_milik_sendiri(): void
    {
        Vehicle::factory()->for($this->pemilik)->create(['vehicle_name' => 'Punya Pemilik']);
        Vehicle::factory()->for($this->penyusup)->create(['vehicle_name' => 'Punya Penyusup']);

        $this->actingAs($this->penyusup)
            ->getJson('/api/vehicles')
            ->assertSuccessful()
            ->assertJsonFragment(['vehicle_name' => 'Punya Penyusup'])
            ->assertJsonMissing(['vehicle_name' => 'Punya Pemilik']);
    }

    public function test_pemilik_bisa_melihat_kendaraannya_sendiri(): void
    {
        $this->actingAs($this->pemilik)
            ->getJson("/api/vehicles/{$this->kendaraan->id}")
            ->assertSuccessful();
    }

    public function test_kendaraan_yang_tidak_ada_dijawab_404(): void
    {
        $this->actingAs($this->pemilik)
            ->getJson('/api/vehicles/999999')
            ->assertStatus(404);
    }

    // ================================================================
    // Detail perjalanan - rute GPS orang lain
    // ================================================================

    public function test_pengguna_lain_tidak_bisa_mengintip_rute_perjalanan_orang(): void
    {
        // Rute GPS mengungkap ke mana seseorang pergi - kebocoran privasi
        // yang serius kalau ID trip bisa ditebak.
        $trip = ChemTracking::factory()
            ->for($this->pemilik)
            ->for($this->kendaraan)
            ->withRoute()
            ->create();

        $this->actingAs($this->penyusup)
            ->getJson("/api/chem-track/{$trip->id}")
            ->assertStatus(404);
    }

    public function test_pemilik_bisa_melihat_detail_perjalanannya(): void
    {
        $trip = ChemTracking::factory()
            ->for($this->pemilik)
            ->for($this->kendaraan)
            ->withRoute()
            ->create();

        $this->actingAs($this->pemilik)
            ->getJson("/api/chem-track/{$trip->id}")
            ->assertSuccessful()
            ->assertJsonPath('id', $trip->id)
            ->assertJsonPath('start_location_name', 'Institut Teknologi Sumatera');
    }

    public function test_koordinat_dikembalikan_sebagai_angka_bukan_teks(): void
    {
        // Kolom decimal di MySQL dikembalikan Eloquent sebagai string.
        // Tanpa cast eksplisit di controller, aplikasi Flutter gagal
        // mengurainya dan popup rute tidak bisa dibuka.
        $trip = ChemTracking::factory()
            ->for($this->pemilik)
            ->for($this->kendaraan)
            ->withRoute()
            ->create();

        $data = $this->actingAs($this->pemilik)
            ->getJson("/api/chem-track/{$trip->id}")
            ->assertSuccessful()
            ->json();

        $this->assertIsFloat($data['start_lat']);
        $this->assertIsFloat($data['start_lng']);
        $this->assertIsFloat($data['end_lat']);
        $this->assertIsFloat($data['end_lng']);
    }

    public function test_trip_lama_tanpa_rute_mengembalikan_array_kosong(): void
    {
        $trip = ChemTracking::factory()
            ->for($this->pemilik)
            ->for($this->kendaraan)
            ->create();

        $this->actingAs($this->pemilik)
            ->getJson("/api/chem-track/{$trip->id}")
            ->assertSuccessful()
            ->assertJsonPath('route_points', []);
    }

    // ================================================================
    // Menyimpan perjalanan baru
    // ================================================================

    public function test_tidak_bisa_menyimpan_perjalanan_atas_nama_kendaraan_orang(): void
    {
        $this->actingAs($this->penyusup)
            ->postJson('/api/chem-track', [
                'vehicle_id' => $this->kendaraan->id,
                'distance' => 10,
                'duration' => '00:30:00',
                'co2' => 100,
                'ch4' => 2,
                'n2o' => 0.5,
                'traffic_condition' => 'Tidak Macet',
            ])
            ->assertStatus(404);

        $this->assertDatabaseCount('chem_trackings', 0);
    }

    public function test_pemilik_bisa_menyimpan_perjalanan_kendaraannya(): void
    {
        $this->actingAs($this->pemilik)
            ->postJson('/api/chem-track', [
                'vehicle_id' => $this->kendaraan->id,
                'distance' => 10,
                'duration' => '00:30:00',
                'co2' => 100,
                'ch4' => 2,
                'n2o' => 0.5,
                'traffic_condition' => 'Tidak Macet',
            ])
            ->assertStatus(201);

        $this->assertDatabaseHas('chem_trackings', [
            'user_id' => $this->pemilik->id,
            'vehicle_id' => $this->kendaraan->id,
        ]);
    }

    // ================================================================
    // Notifikasi
    // ================================================================

    public function test_tidak_bisa_menandai_notifikasi_orang_lain_sebagai_dibaca(): void
    {
        $trip = ChemTracking::factory()
            ->for($this->pemilik)
            ->for($this->kendaraan)
            ->create();

        $this->actingAs($this->penyusup)
            ->postJson("/api/notifications/{$trip->id}/read")
            ->assertStatus(404);

        $this->assertNull($trip->fresh()->read_at);
    }

    public function test_hitungan_notifikasi_belum_dibaca_hanya_milik_sendiri(): void
    {
        ChemTracking::factory()->count(3)->for($this->pemilik)->for($this->kendaraan)->create();

        $this->actingAs($this->penyusup)
            ->getJson('/api/notifications/unread-count')
            ->assertSuccessful()
            ->assertJsonPath('data.count', 0);

        $this->actingAs($this->pemilik)
            ->getJson('/api/notifications/unread-count')
            ->assertSuccessful()
            ->assertJsonPath('data.count', 3);
    }
}
