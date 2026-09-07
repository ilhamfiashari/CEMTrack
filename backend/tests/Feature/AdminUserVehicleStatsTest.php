<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * GET /admin/users, /admin/users/search, dan /admin/vehicles sebelumnya
 * meng-eager-load seluruh baris chem_trackings per user/kendaraan lalu
 * menjumlahkannya di PHP (termasuk closure per-trip untuk eco score) -
 * direfaktor jadi agregasi GROUP BY di database untuk kecepatan. Tes ini
 * memastikan angka co2/ch4/n2o/jarak/jumlah trip/jumlah kendaraan/eco
 * score hasil refactor tetap identik dengan kalkulasi manual, termasuk
 * kasus satu user dengan kendaraan bensin DAN diesel sekaligus (baseline
 * eco score berbeda per jenis bahan bakar).
 */
class AdminUserVehicleStatsTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->admin()->create();
    }

    public function test_users_endpoint_mengagregasi_emisi_dan_eco_score_lintas_kendaraan(): void
    {
        $user = User::factory()->create(['name' => 'Budi Santoso']);
        $petrol = Vehicle::factory()->for($user)->create(['fuel_type' => 'Bensin']);
        $diesel = Vehicle::factory()->for($user)->create(['fuel_type' => 'Solar']);

        ChemTracking::factory()->for($user)->for($petrol)->create([
            'co2' => 10, 'ch4' => 1, 'n2o' => 0.5, 'distance' => 20,
        ]);
        ChemTracking::factory()->for($user)->for($diesel)->create([
            'co2' => 5, 'ch4' => 0.5, 'n2o' => 0.2, 'distance' => 10,
        ]);

        $totalCo2 = 15.0;
        $totalCh4 = 1.5;
        $totalN2o = 0.7;
        $totalDistance = 30.0;
        $totalE = ($totalCh4 * 27.2) + ($totalN2o * 273) + ($totalCo2 * 0.1);
        // Baseline: trip bensin pakai 2.11, trip diesel pakai 5.83.
        $totalBaseline = (20 * 2.11) + (10 * 5.83);
        $expectedEcoScore = round(max(0, min(100, 100 * (1 - ($totalE / $totalBaseline)))), 1);

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/users')
            ->assertSuccessful()
            ->json();

        $row = collect($json['data'])->firstWhere('id', $user->id);

        $this->assertNotNull($row);
        $this->assertEquals(2, $row['stats']['vehicle_count']);
        $this->assertEquals(2, $row['stats']['trip_count']);
        $this->assertEquals(round($totalCo2, 1), $row['stats']['co2_kg']);
        $this->assertEquals(round($totalCh4, 1), $row['stats']['ch4_kg']);
        $this->assertEquals(round($totalN2o, 1), $row['stats']['n2o_kg']);
        $this->assertEquals(round($totalDistance, 1), $row['stats']['distance_km']);
        $this->assertEquals($expectedEcoScore, $row['stats']['eco_score_pct']);
    }

    public function test_search_users_endpoint_menghasilkan_agregasi_yang_sama_dengan_users(): void
    {
        $user = User::factory()->create(['name' => 'Unique Searchable Name']);
        $vehicle = Vehicle::factory()->for($user)->create(['fuel_type' => 'Bensin']);
        ChemTracking::factory()->for($user)->for($vehicle)->create([
            'co2' => 8, 'ch4' => 2, 'n2o' => 1, 'distance' => 15,
        ]);

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/users/search?q=Unique Searchable')
            ->assertSuccessful()
            ->json();

        $row = collect($json['data'])->firstWhere('id', $user->id);

        $this->assertNotNull($row);
        $this->assertEquals(1, $row['stats']['vehicle_count']);
        $this->assertEquals(1, $row['stats']['trip_count']);
        $this->assertEquals(8.0, $row['stats']['co2_kg']);
        $this->assertEquals(15.0, $row['stats']['distance_km']);
    }

    public function test_users_dengan_nol_trip_tidak_error_dan_eco_score_seratus(): void
    {
        User::factory()->create();

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/users')
            ->assertSuccessful()
            ->json();

        $this->assertNotEmpty($json['data']);
        foreach ($json['data'] as $row) {
            $this->assertEquals(0, $row['stats']['trip_count']);
            $this->assertEquals(100.0, $row['stats']['eco_score_pct']);
        }
    }

    public function test_vehicles_endpoint_mengagregasi_metrik_dari_chem_trackings(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create(['vehicle_name' => 'Avanza Test']);

        ChemTracking::factory()->for($user)->for($vehicle)->create([
            'co2' => 4, 'ch4' => 1, 'n2o' => 0.5, 'distance' => 10,
        ]);
        ChemTracking::factory()->for($user)->for($vehicle)->create([
            'co2' => 6, 'ch4' => 1, 'n2o' => 0.5, 'distance' => 10,
        ]);

        $json = $this->actingAs($this->admin)
            ->getJson('/api/admin/vehicles')
            ->assertSuccessful()
            ->json();

        $row = collect($json['data'])->firstWhere('id', $vehicle->id);

        $this->assertNotNull($row);
        $this->assertEquals(2, $row['metrics']['trip_count']);
        $this->assertEquals(10.0, $row['metrics']['co2_kg']);
        $this->assertEquals(20.0, $row['metrics']['distance_km']);
        $this->assertEquals(13.0, $row['metrics']['total_emission_kg']);
    }
}
