<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/**
 * IDOR / otorisasi tingkat objek (CWE-639, CWE-862, CWE-863): pengguna B tidak
 * boleh membaca atau mengubah objek milik pengguna A meski menebak ID-nya.
 */
class ObjectAuthorizationTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;

    private User $intruder;

    protected function setUp(): void
    {
        parent::setUp();
        $this->owner = User::factory()->create(['password' => Hash::make('Password123')]);
        $this->intruder = User::factory()->create(['password' => Hash::make('Password123')]);
    }

    private function ownersVehicle(): Vehicle
    {
        return Vehicle::create([
            'user_id' => $this->owner->id, 'vehicle_name' => 'Milik A', 'fuel_type' => 'Bensin', 'year' => 2016,
            'engine_capacity' => 1500, 'status' => 'aktif', 'plate_number' => 'B1234XYZ',
        ]);
    }

    public function test_tidak_bisa_menghapus_passkey_milik_orang_lain(): void
    {
        $passkey = $this->owner->passkeys()->create([
            'credential_id' => 'kredensial-milik-a', 'credential_data' => '{}', 'name' => 'A',
        ]);

        $this->actingAs($this->intruder, 'sanctum')
            ->deleteJson('/api/passkeys/'.$passkey->id, ['current_password' => 'Password123'])
            ->assertNotFound();

        $this->assertDatabaseHas('passkeys', ['id' => $passkey->id]);
    }

    public function test_ringkasan_riwayat_kendaraan_orang_lain_ditolak(): void
    {
        $vehicle = $this->ownersVehicle();
        ChemTracking::create([
            'user_id' => $this->owner->id, 'vehicle_id' => $vehicle->id, 'distance' => 5, 'duration' => '00:10:00',
            'co2' => 100, 'ch4' => 1, 'n2o' => 1, 'start_time' => now()->subHour(), 'end_time' => now(),
        ]);

        $response = $this->actingAs($this->intruder, 'sanctum')
            ->postJson('/api/vehicle-history-summary', ['vehicle_id' => $vehicle->id]);

        $this->assertContains($response->status(), [403, 404, 422]);
        $this->assertStringNotContainsString('Milik A', (string) $response->getContent());
    }

    public function test_detail_perjalanan_orang_lain_ditolak(): void
    {
        $vehicle = $this->ownersVehicle();
        $trip = ChemTracking::create([
            'user_id' => $this->owner->id, 'vehicle_id' => $vehicle->id, 'distance' => 5, 'duration' => '00:10:00',
            'co2' => 100, 'ch4' => 1, 'n2o' => 1, 'start_time' => now()->subHour(), 'end_time' => now(),
        ]);

        $response = $this->actingAs($this->intruder, 'sanctum')->getJson('/api/chem-track/'.$trip->id);

        // 404 (bukan 403) juga diterima: tidak membocorkan bahwa ID itu ada.
        $this->assertContains($response->status(), [403, 404]);
    }

    public function test_pemilik_tetap_bisa_mengakses_objeknya_sendiri(): void
    {
        $vehicle = $this->ownersVehicle();
        $trip = ChemTracking::create([
            'user_id' => $this->owner->id, 'vehicle_id' => $vehicle->id, 'distance' => 5, 'duration' => '00:10:00',
            'co2' => 100, 'ch4' => 1, 'n2o' => 1, 'start_time' => now()->subHour(), 'end_time' => now(),
        ]);

        $this->actingAs($this->owner, 'sanctum')->getJson('/api/vehicles/'.$vehicle->id)->assertOk();
        $this->actingAs($this->owner, 'sanctum')->getJson('/api/chem-track/'.$trip->id)->assertOk();
    }

    public function test_pengguna_biasa_tidak_bisa_memanjat_hak_lewat_endpoint_profil_atau_peran(): void
    {
        // Mass assignment: field 'role'/'is_active' dikirim lewat endpoint profil harus diabaikan.
        $this->actingAs($this->intruder, 'sanctum')
            ->postJson('/api/user', ['name' => 'Baru', 'role' => 'superadmin', 'is_active' => 0, 'email' => 'x@y.z', 'provider' => 'google', 'mfa_method' => 'passkey'])
            ->assertSuccessful();

        $fresh = $this->intruder->fresh();
        $this->assertSame('user', $fresh->role);
        $this->assertTrue((bool) $fresh->is_active);
        $this->assertNotSame('x@y.z', $fresh->email);
        $this->assertNull($fresh->mfa_method);
    }
}
