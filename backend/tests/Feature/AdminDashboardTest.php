<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Pengujian agregasi GET /admin/dashboard - angka gabungan seluruh
 * pengguna yang tampil di panel admin.
 *
 * Bedanya dengan daily-recap: endpoint ini menghitung lintas pengguna dan
 * banyak angkanya dibatasi rentang periode, jadi data uji sengaja dibuat
 * dengan tanggal yang eksplisit.
 */
class AdminDashboardTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->admin()->create();
    }

    public function test_dashboard_kosong_tidak_error(): void
    {
        $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()
            ->assertJsonStructure([
                'summary_cards' => [
                    'total_user', 'total_trips', 'total_vehicle',
                    'avg_co2_kg', 'avg_eco_score_pct', 'total_distance_km',
                ],
                'summary_trends',
                'emissions_chart',
                'top_vehicles',
            ]);
    }

    public function test_menghitung_jumlah_pengguna_biasa(): void
    {
        User::factory()->count(3)->create();
        User::factory()->admin()->create();   // admin tidak ikut dihitung
        User::factory()->superadmin()->create();

        $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()
            ->assertJsonPath('summary_cards.total_user', 3);
    }

    public function test_menghitung_total_kendaraan_dan_perjalanan(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();

        ChemTracking::factory()->count(4)->for($user)->for($vehicle)->create();

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()->json();

        $this->assertEquals(1, $json['summary_cards']['total_vehicle']);
        $this->assertEquals(4, $json['summary_cards']['total_trips']);
    }

    public function test_menjumlahkan_jarak_seluruh_pengguna(): void
    {
        $a = User::factory()->create();
        $b = User::factory()->create();

        ChemTracking::factory()->for($a)->for(Vehicle::factory()->for($a))
            ->withEmission(30, 100, 0, 0)->create();
        ChemTracking::factory()->for($b)->for(Vehicle::factory()->for($b))
            ->withEmission(20, 100, 0, 0)->create();

        $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()
            ->assertJsonPath('summary_cards.total_distance_km', 50);
    }

    public function test_memisahkan_emisi_bensin_dan_diesel_di_grafik(): void
    {
        $user = User::factory()->create();
        $bensin = Vehicle::factory()->for($user)->create(['fuel_type' => 'Bensin']);
        $diesel = Vehicle::factory()->for($user)->diesel()->create();

        ChemTracking::factory()->for($user)->for($bensin)
            ->withEmission(10, 300, 0, 0)->create();
        ChemTracking::factory()->for($user)->for($diesel)
            ->withEmission(10, 700, 0, 0)->create();

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()->json();

        $this->assertEquals(1000.0, $json['distribution_per_gas_kg']['co2']);
    }

    public function test_kendaraan_teratas_diurutkan_dari_emisi_terbesar(): void
    {
        $user = User::factory()->create();
        $kecil = Vehicle::factory()->for($user)->create(['vehicle_name' => 'Emisi Kecil']);
        $besar = Vehicle::factory()->for($user)->create(['vehicle_name' => 'Emisi Besar']);

        ChemTracking::factory()->for($user)->for($kecil)
            ->withEmission(10, 100, 0, 0)->create();
        ChemTracking::factory()->for($user)->for($besar)
            ->withEmission(10, 9000, 0, 0)->create();

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()->json();

        $this->assertEquals('Emisi Besar', $json['top_vehicles'][0]['name']);
    }

    public function test_filter_kendaraan_membatasi_perhitungan(): void
    {
        $user = User::factory()->create();
        $a = Vehicle::factory()->for($user)->create();
        $b = Vehicle::factory()->for($user)->create();

        ChemTracking::factory()->for($user)->for($a)->withEmission(10, 100, 0, 0)->create();
        ChemTracking::factory()->for($user)->for($b)->withEmission(90, 100, 0, 0)->create();

        $this->actingAs($this->admin)
            ->getJson("/api/admin/dashboard?vehicle_id={$a->id}")
            ->assertSuccessful()
            ->assertJsonPath('summary_cards.total_trips', 1);
    }

    public function test_eco_score_berada_di_rentang_nol_sampai_seratus(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();

        // Emisi sengaja dibuat sangat besar supaya rumusnya menghasilkan
        // nilai negatif sebelum di-clamp.
        ChemTracking::factory()->for($user)->for($vehicle)
            ->withEmission(1, 99999, 9999, 9999)->create();

        $skor = $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard')
            ->assertSuccessful()
            ->json('summary_cards.avg_eco_score_pct');

        $this->assertGreaterThanOrEqual(0, $skor);
        $this->assertLessThanOrEqual(100, $skor);
    }

    public function test_periode_tidak_valid_tetap_dilayani(): void
    {
        // Parameter period tidak divalidasi ketat - nilai asing jatuh ke
        // cabang default (mingguan), bukan menyebabkan error.
        $this->actingAs($this->admin)
            ->getJson('/api/admin/dashboard?period=entahlah')
            ->assertSuccessful();
    }

    public function test_riwayat_perjalanan_pengguna_bisa_dilihat_admin(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();
        ChemTracking::factory()->count(2)->for($user)->for($vehicle)->create();

        $this->actingAs($this->admin)
            ->getJson("/api/admin/users/{$user->id}/trips")
            ->assertSuccessful()
            ->assertJsonCount(2, 'data');
    }

    public function test_riwayat_login_pengguna_tercatat_dan_bisa_dilihat(): void
    {
        $user = User::factory()->create();
        \App\Models\LoginLog::create([
            'user_id' => $user->id,
            'ip_address' => '127.0.0.1',
            'user_agent' => 'PHPUnit',
            'logged_in_at' => now(),
        ]);

        $this->actingAs($this->admin)
            ->getJson("/api/admin/users/{$user->id}/login-logs")
            ->assertSuccessful()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.ip_address', '127.0.0.1')
            ->assertJsonPath('data.0.location', 'Jaringan lokal / pengembangan');
    }

    public function test_admin_tidak_bisa_melihat_riwayat_perjalanan_admin_lain(): void
    {
        $adminLain = User::factory()->admin()->create();

        $this->actingAs($this->admin)
            ->getJson("/api/admin/users/{$adminLain->id}/trips")
            ->assertStatus(403);
    }

    public function test_riwayat_kecil_kartu_ringkasan_mengikuti_periode(): void
    {
        $this->travelTo(now()->setDate(2026, 5, 20)->setTime(12, 0));
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();
        ChemTracking::factory()->count(2)->for($user)->for($vehicle)
            ->withEmission(10, 100, 1, 1)->onDate(now())->create();
        ChemTracking::factory()->for($user)->for($vehicle)
            ->withEmission(4, 100, 1, 1)->onDate(now()->subDays(3))->create();

        $weekly = $this->actingAs($this->admin)->getJson('/api/admin/dashboard')
            ->assertSuccessful()->json('summary_series');
        $this->assertCount(7, $weekly['total_trips']);
        $this->assertEquals(2, $weekly['total_trips'][6]);
        $this->assertEquals(20, $weekly['total_distance_km'][6]);
        $this->assertEquals(4, $weekly['total_distance_km'][3]);
        $this->assertEquals(100, $weekly['avg_co2_kg'][6]);
        $this->assertNull($weekly['avg_co2_kg'][5]);
        $this->assertEquals(1, $weekly['total_user'][6]);
        $this->assertEquals(1, $weekly['total_vehicle'][6]);

        $monthly = $this->getJson('/api/admin/dashboard?period=monthly')
            ->assertSuccessful()->json('summary_series');
        $this->assertCount(20, $monthly['total_trips']);

        $yearly = $this->getJson('/api/admin/dashboard?period=yearly')
            ->assertSuccessful()->json('summary_series');
        $this->assertCount(5, $yearly['total_trips']);
        $this->assertEquals(3, $yearly['total_trips'][4]);
    }
}
