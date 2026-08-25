<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Memastikan fondasi pengujian berbasis database benar-benar jalan:
 * migration lengkap, factory bisa insert, dan relasi antar model
 * tersambung. Kalau test ini merah, seluruh feature test lain otomatis
 * ikut merah - jadi ini tempat pertama yang dicek.
 */
class SmokeTest extends TestCase
{
    use RefreshDatabase;

    public function test_seluruh_migration_berhasil_dijalankan(): void
    {
        $this->assertTrue(\Schema::hasTable('users'));
        $this->assertTrue(\Schema::hasTable('vehicles'));
        $this->assertTrue(\Schema::hasTable('chem_trackings'));
        $this->assertTrue(\Schema::hasColumn('chem_trackings', 'route_points'));
        $this->assertTrue(\Schema::hasColumn('users', 'is_active'));
    }

    public function test_factory_user_vehicle_dan_tracking_saling_tersambung(): void
    {
        $user = User::factory()->create();
        $vehicle = Vehicle::factory()->for($user)->create();
        ChemTracking::factory()->for($user)->for($vehicle)->create();

        $this->assertSame(1, $user->vehicles()->count());
        $this->assertSame(1, $user->chemTrackings()->count());
        $this->assertSame($vehicle->id, $user->chemTrackings()->first()->vehicle->id);
    }

    public function test_role_superadmin_bisa_disimpan(): void
    {
        // Kolom role awalnya enum('admin','user'); nilai 'superadmin' baru
        // ditambahkan lewat migration terpisah. Ini memastikan migration
        // tersebut benar-benar ikut terpakai di database pengujian.
        $user = User::factory()->superadmin()->create();

        $this->assertSame('superadmin', $user->fresh()->role);
    }

    public function test_route_points_disimpan_sebagai_array(): void
    {
        $trip = ChemTracking::factory()->withRoute()->create();

        $this->assertIsArray($trip->fresh()->route_points);
        $this->assertCount(3, $trip->fresh()->route_points);
    }
}
