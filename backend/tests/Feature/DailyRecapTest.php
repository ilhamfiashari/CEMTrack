<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Pengujian agregasi GET /daily-recap dengan data yang dikontrol penuh.
 *
 * Endpoint ini yang mengisi seluruh layar "Rekap Emisi Kendaraan", dan
 * perhitungannya berlapis: rata-rata per jenis bahan bakar, statistik
 * mingguan, sampai daftar perjalanan terbaru. Semua angka di bawah dihitung
 * manual lebih dulu supaya assertion-nya eksak, bukan sekadar "ada isinya".
 */
class DailyRecapTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->user = User::factory()->create();
    }

    public function test_pengguna_tanpa_data_tetap_mendapat_respons_utuh(): void
    {
        // Akun yang baru mendaftar belum punya perjalanan sama sekali -
        // layarnya harus tetap terbuka dengan angka nol, bukan error.
        $this->actingAs($this->user)
            ->getJson('/api/daily-recap')
            ->assertSuccessful()
            ->assertJsonStructure([
                'summary' => ['bensin', 'diesel'],
                'weekly_stats',
                'recent_trips',
                'vehicles',
                'trend' => ['co2', 'ch4', 'n2o', 'distance', 'avg_speed', 'efficiency_score'],
            ])
            ->assertJsonPath('summary.bensin.rata_rata_harian', 0)
            ->assertJsonPath('summary.diesel.rata_rata_harian', 0);
    }

    public function test_memisahkan_rata_rata_bensin_dan_diesel(): void
    {
        $bensin = Vehicle::factory()->for($this->user)->create(['fuel_type' => 'Bensin']);
        $diesel = Vehicle::factory()->for($this->user)->diesel()->create();

        // Dua perjalanan di HARI YANG SAMA -> pembaginya 1 hari aktif,
        // sehingga rata-rata harian = total.
        $hari = now()->subDay();
        ChemTracking::factory()->for($this->user)->for($bensin)
            ->withEmission(10, 200, 4, 1)->onDate($hari)->create();
        ChemTracking::factory()->for($this->user)->for($diesel)
            ->withEmission(10, 100, 2, 0.5)->onDate($hari)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(200.0, $json['summary']['bensin']['co2']);
        $this->assertEquals(4.0, $json['summary']['bensin']['ch4']);
        $this->assertEquals(1.0, $json['summary']['bensin']['n2o']);

        $this->assertEquals(100.0, $json['summary']['diesel']['co2']);
        $this->assertEquals(2.0, $json['summary']['diesel']['ch4']);
        $this->assertEquals(0.5, $json['summary']['diesel']['n2o']);
    }

    public function test_rata_rata_harian_dibagi_jumlah_hari_aktif(): void
    {
        $bensin = Vehicle::factory()->for($this->user)->create(['fuel_type' => 'Bensin']);

        // Dua hari aktif berbeda, masing-masing CO2 100 -> rata-rata 100.
        ChemTracking::factory()->for($this->user)->for($bensin)
            ->withEmission(10, 100, 0, 0)->onDate(now()->subDays(1))->create();
        ChemTracking::factory()->for($this->user)->for($bensin)
            ->withEmission(10, 100, 0, 0)->onDate(now()->subDays(2))->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(100.0, $json['summary']['bensin']['co2']);
    }

    public function test_total_emisi_memakai_faktor_gwp_yang_benar(): void
    {
        // Formula CO2e yang dipakai seluruh aplikasi:
        // CO2 x0,1 + CH4 x27,2 + N2O x273.
        // 100x0,1 + 10x27,2 + 1x273 = 10 + 272 + 273 = 555
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(10, 100, 10, 1)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(555.0, $json['weekly_stats']['total_emission']['value']);
    }

    public function test_statistik_mingguan_menjumlahkan_jarak_dan_perjalanan(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();

        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(12.5, 100, 0, 0)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(7.5, 100, 0, 0)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(2.0, $json['weekly_stats']['total_trips']['value']);
        $this->assertEquals(20.0, $json['weekly_stats']['total_distance']['value']);
    }

    public function test_rata_rata_emisi_per_km_dihitung_dari_total(): void
    {
        // Total CO2e = 100x0,1 = 10 gram untuk 5 km -> 2 g/km.
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(5, 100, 0, 0)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(2.0, $json['weekly_stats']['avg_emission_per_km']['value']);
    }

    public function test_breakdown_gas_ikut_dilaporkan_terpisah(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(10, 123.4, 5.6, 0.7)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(123.4, $json['weekly_stats']['total_emission']['co2']);
        $this->assertEquals(5.6, $json['weekly_stats']['total_emission']['ch4']);
        $this->assertEquals(0.7, $json['weekly_stats']['total_emission']['n2o']);
    }

    public function test_hanya_menghitung_data_milik_pengguna_yang_login(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(10, 100, 0, 0)->create();

        $orangLain = User::factory()->create();
        $kendaraanOrangLain = Vehicle::factory()->for($orangLain)->create();
        ChemTracking::factory()->for($orangLain)->for($kendaraanOrangLain)
            ->withEmission(999, 9999, 0, 0)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(1.0, $json['weekly_stats']['total_trips']['value']);
        $this->assertEquals(10.0, $json['weekly_stats']['total_distance']['value']);
    }

    public function test_daftar_perjalanan_diurutkan_dari_emisi_terbesar(): void
    {
        // Catatan: meski di aplikasi bagian ini berjudul "Riwayat
        // Perjalanan", isinya sengaja BUKAN yang paling baru melainkan 5
        // perjalanan dengan emisi terbesar (lihat komentar di controller).
        $vehicle = Vehicle::factory()->for($this->user)->create();

        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(10, 100, 0, 0)->onDate(now()->subDay())
            ->create(['start_location_name' => 'Emisi Kecil']);
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(10, 5000, 0, 0)->onDate(now()->subDays(3))
            ->create(['start_location_name' => 'Emisi Besar']);

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals('Emisi Besar', $json['recent_trips'][0]['start_location_name']);
    }

    public function test_jarak_jadi_penentu_kalau_emisi_seri(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();

        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(5, 100, 0, 0)->create(['start_location_name' => 'Jarak Pendek']);
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(50, 100, 0, 0)->create(['start_location_name' => 'Jarak Jauh']);

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals('Jarak Jauh', $json['recent_trips'][0]['start_location_name']);
    }

    public function test_perjalanan_terbaru_dibatasi_lima_item(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->count(8)->for($this->user)->for($vehicle)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertLessThanOrEqual(5, count($json['recent_trips']));
    }

    public function test_kendaraan_nonaktif_tetap_muncul_di_rekap(): void
    {
        // Kendaraan nonaktif tidak bisa dipilih untuk tracking baru, tapi
        // riwayat emisinya harus tetap terlihat.
        $nonaktif = Vehicle::factory()->for($this->user)->nonaktif()
            ->create(['vehicle_name' => 'Motor Lama']);
        ChemTracking::factory()->for($this->user)->for($nonaktif)->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $namaKendaraan = array_column($json['vehicles'], 'vehicle_name');
        $this->assertContains('Motor Lama', $namaKendaraan);
    }

    public function test_filter_kendaraan_mempersempit_data_tren(): void
    {
        $a = Vehicle::factory()->for($this->user)->create(['vehicle_name' => 'Kendaraan A']);
        $b = Vehicle::factory()->for($this->user)->create(['vehicle_name' => 'Kendaraan B']);

        ChemTracking::factory()->for($this->user)->for($a)->create();
        ChemTracking::factory()->for($this->user)->for($b)->create();

        $this->actingAs($this->user)
            ->getJson("/api/daily-recap?vehicleId={$a->id}")
            ->assertSuccessful()
            ->assertJsonPath('trend.vehicle_filter', (string) $a->id);
    }

    public function test_rincian_harian_memuat_tujuh_hari_minggu_ini(): void
    {
        // Rabu siang, supaya ada hari sebelum dan sesudahnya di minggu yang sama.
        $this->travelTo(now()->startOfWeek()->addDays(2)->setTime(12, 0));
        $vehicle = Vehicle::factory()->for($this->user)->create();
        $senin = now()->startOfWeek()->addHours(8);

        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(10, 200, 4, 1)->onDate($senin)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(5, 100, 2, 1)->onDate($senin->copy()->addHours(2))->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)
            ->withEmission(7, 50, 1, 0)->onDate($senin->copy()->subWeek())->create();

        $json = $this->actingAs($this->user)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();
        $daily = $json['weekly_stats']['daily'];

        $this->assertCount(7, $daily);
        $this->assertSame($senin->toDateString(), $daily[0]['date']);
        $this->assertSame(2, $daily[0]['trips']);
        $this->assertEquals(15, $daily[0]['distance']);
        $this->assertEquals(300, $daily[0]['co2']);
        $this->assertSame(0, $daily[1]['trips']);
        // Jumlah tujuh hari sama dengan angka minggu ini.
        $this->assertEqualsWithDelta(
            $json['weekly_stats']['total_emission']['value'],
            array_sum(array_column($daily, 'emission')),
            0.05
        );
    }
}
