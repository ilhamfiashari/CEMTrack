<?php

namespace Tests\Feature;

use App\Models\ActivityLog;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Perjalanan yang tidak mungkin ditempuh kendaraan (GPS palsu yang lolos dari
 * aplikasi, atau permintaan yang dibuat sendiri) tidak boleh masuk rekap emisi.
 */
class FakeGpsTest extends TestCase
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

    private function save(array $override = [])
    {
        return $this->actingAs($this->user)->postJson('/api/chem-track', array_merge([
            'vehicle_id' => $this->vehicle->id,
            'distance' => 10,
            'duration' => '00:30:00',
            'co2' => 100,
            'ch4' => 2,
            'n2o' => 0.5,
            'traffic_condition' => 'Tidak Macet',
        ], $override));
    }

    public function test_menolak_perjalanan_yang_lebih_cepat_dari_kendaraan(): void
    {
        $this->save(['distance' => 150, 'duration' => '00:10:00'])->assertStatus(422);

        $this->assertDatabaseCount('chem_trackings', 0);
        $this->assertDatabaseHas('activity_logs', [
            'user_id' => $this->user->id,
            'type' => ActivityLog::TYPE_FAKE_GPS,
            'status' => 'failed',
        ]);
    }

    public function test_menolak_jarak_jauh_dalam_nol_detik(): void
    {
        $this->save(['distance' => 5, 'duration' => '00:00:00'])->assertStatus(422);
    }

    public function test_menerima_perjalanan_tol_yang_cepat(): void
    {
        $this->save(['distance' => 120, 'duration' => '01:00:00', 'max_speed' => 160])
            ->assertStatus(201);
    }

    public function test_perjalanan_pendek_tidak_ditolak_karena_gps_bergoyang(): void
    {
        $this->save(['distance' => 0.4, 'duration' => '00:00:03'])->assertStatus(201);
    }

    public function test_menolak_jarak_yang_jauh_melebihi_rutenya(): void
    {
        $this->save([
            'distance' => 60,
            'duration' => '01:00:00',
            'route_points' => [
                ['lat' => -5.3599, 'lng' => 105.3129],
                ['lat' => -5.3600, 'lng' => 105.3130],
            ],
        ])->assertStatus(422);
    }

    public function test_loncatan_yang_tidak_dihitung_aplikasi_tetap_diterima(): void
    {
        // Rute memuat loncatan GPS, sedangkan jaraknya tidak: bukan kecurangan.
        $this->save([
            'distance' => 7,
            'route_points' => [
                ['lat' => -5.3599, 'lng' => 105.3129],
                ['lat' => -5.3971, 'lng' => 105.2668],
                ['lat' => -6.2000, 'lng' => 106.8000],
            ],
        ])->assertStatus(201);
    }

    public function test_percobaan_simpan_berulang_dicatat_sekali(): void
    {
        for ($i = 0; $i < 3; $i++) {
            $this->save(['distance' => 150, 'duration' => '00:10:00'])->assertStatus(422);
        }

        $this->assertSame(1, ActivityLog::where('type', ActivityLog::TYPE_FAKE_GPS)->count());
    }

    public function test_laporan_dari_aplikasi_terlihat_admin(): void
    {
        $this->actingAs($this->user)->postJson('/api/activity-logs', [
            'type' => ActivityLog::TYPE_FAKE_GPS,
            'description' => 'GPS palsu terdeteksi saat mengukur perjalanan',
            'status' => 'failed',
        ])->assertStatus(201);

        $this->actingAs(User::factory()->admin()->create())
            ->getJson('/api/admin/security/activity')
            ->assertOk()
            ->assertJsonPath('data.0.type', ActivityLog::TYPE_FAKE_GPS)
            ->assertJsonPath('data.0.user_email', $this->user->email);
    }
}
