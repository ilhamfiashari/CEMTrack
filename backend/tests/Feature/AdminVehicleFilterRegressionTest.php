<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminVehicleFilterRegressionTest extends TestCase
{
    use RefreshDatabase;

    public function test_vehicle_status_and_sorting_keep_their_defaults_and_supported_values(): void
    {
        $admin = User::factory()->create(['role' => 'superadmin']);
        $owner = User::factory()->create();
        $active = Vehicle::factory()->for($owner)->create(['status' => 'aktif', 'vehicle_name' => 'Armada Utara']);
        $inactive = Vehicle::factory()->for($owner)->create(['status' => 'nonaktif', 'vehicle_name' => 'Armada Selatan']);
        ChemTracking::factory()->for($owner)->for($active)->create(['distance' => 8]);
        ChemTracking::factory()->for($owner)->for($inactive)->create(['distance' => 2]);

        $this->actingAs($admin, 'sanctum')
            ->getJson('/api/admin/vehicles?'.http_build_query([
                'q' => 'Armada', 'status' => 'Semua Status', 'sort_by' => 'distance', 'sort_order' => 'ASC',
            ]))
            ->assertOk()
            ->assertJsonPath('sort.applied', 'distance')
            ->assertJsonPath('sort.order', 'asc')
            ->assertJsonPath('data.0.id', $inactive->id)
            ->assertJsonPath('data.1.id', $active->id)
            ->assertJsonPath('summary.total_vehicles', 2);

        $this->getJson('/api/admin/vehicles?status=AKTIF')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $active->id)
            ->assertJsonPath('sort.applied', null)
            ->assertJsonPath('sort.order', 'desc')
            ->assertJsonPath('summary.total_vehicles', 2);
    }
}
