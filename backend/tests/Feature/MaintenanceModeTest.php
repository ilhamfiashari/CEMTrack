<?php

namespace Tests\Feature;

use App\Models\ActivityLog;
use App\Models\LoginLog;
use App\Models\MaintenanceSetting;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\PersonalAccessToken;
use Tests\TestCase;

class MaintenanceModeTest extends TestCase
{
    use RefreshDatabase;

    /** Menyalakan maintenance langsung lewat model (melewati validasi controller). */
    private function enable(?string $starts = null, ?string $ends = '+2 hours', ?string $message = null): void
    {
        MaintenanceSetting::current()->fill([
            'is_enabled' => true,
            'starts_at' => $starts ? now()->modify($starts) : null,
            'ends_at' => $ends ? now()->modify($ends) : null,
            'message' => $message,
        ])->save();
        MaintenanceSetting::forgetCache();
    }

    private function loginPayload(string $email): array
    {
        return ['email' => $email, 'password' => 'Password123'];
    }

    private function makeUser(string $email, string $role = 'user'): User
    {
        return User::factory()->role($role)->create([
            'email' => $email,
            'password' => Hash::make('Password123'),
            'email_verified_at' => now(),
        ]);
    }

    public function test_status_publik_default_tidak_aktif_dan_tanpa_data_internal(): void
    {
        $r = $this->getJson('/api/maintenance/status')->assertOk();

        $this->assertFalse($r->json('active'));
        $this->assertFalse($r->json('scheduled'));
        $this->assertNull($r->json('ends_at'));
        $this->assertNotNull($r->json('server_time'));
        $this->assertSame(
            ['active', 'scheduled', 'starts_at', 'ends_at', 'message', 'server_time'],
            array_keys($r->json()),
        );
    }

    public function test_user_biasa_diblokir_saat_maintenance_dengan_503_dan_retry_after(): void
    {
        $this->enable();
        $user = User::factory()->create();

        $r = $this->actingAs($user, 'sanctum')->getJson('/api/user')->assertStatus(503);

        $this->assertTrue($r->json('maintenance'));
        $this->assertTrue($r->json('maintenance_status.active'));
        $this->assertNotNull($r->headers->get('Retry-After'));
    }

    public function test_admin_dan_superadmin_tetap_bisa_mengakses(): void
    {
        $this->enable();

        $this->actingAs(User::factory()->admin()->create(), 'sanctum')
            ->getJson('/api/admin/maintenance')->assertOk();
        $this->actingAs(User::factory()->superadmin()->create(), 'sanctum')
            ->getJson('/api/user')->assertOk();
    }

    public function test_pengunjung_tanpa_login_diblokir_pada_route_non_pengecualian(): void
    {
        $this->enable();

        $this->postJson('/api/register', [])->assertStatus(503);
        $this->getJson('/api/maintenance/status')->assertOk()->assertJsonPath('active', true);
    }

    public function test_token_tidak_valid_dijawab_401_bukan_503(): void
    {
        $this->enable();

        $this->withHeader('Authorization', 'Bearer token-palsu')
            ->getJson('/api/user')->assertStatus(401);
    }

    public function test_login_user_biasa_ditolak_tanpa_token_dan_tanpa_catatan_login(): void
    {
        $this->makeUser('biasa@example.com');
        $this->enable();

        $this->postJson('/api/login', $this->loginPayload('biasa@example.com'))
            ->assertStatus(503)
            ->assertJsonPath('maintenance', true)
            ->assertJsonMissingPath('access_token');

        $this->assertSame(0, PersonalAccessToken::count());
        $this->assertSame(0, LoginLog::count());
    }

    public function test_login_admin_tetap_berhasil_saat_maintenance(): void
    {
        $this->makeUser('admin@example.com', 'admin');
        $this->enable();

        $this->postJson('/api/login', $this->loginPayload('admin@example.com'))
            ->assertOk()
            ->assertJsonStructure(['access_token']);
    }

    public function test_password_salah_tetap_ditolak_biasa_bukan_503(): void
    {
        $this->makeUser('biasa@example.com');
        $this->enable();

        $status = $this->postJson('/api/login', ['email' => 'biasa@example.com', 'password' => 'salah'])->status();
        $this->assertNotSame(503, $status);
        $this->assertNotSame(200, $status);
    }

    public function test_maintenance_berakhir_sendiri_setelah_waktu_selesai(): void
    {
        $this->enable(ends: '+2 hours');
        $this->assertTrue(MaintenanceSetting::isActive());

        $this->travel(3)->hours();
        $this->assertFalse(MaintenanceSetting::isActive());
        $this->actingAs(User::factory()->create(), 'sanctum')->getJson('/api/user')->assertOk();
    }

    public function test_jadwal_di_masa_depan_belum_memblokir_tapi_ditandai_scheduled(): void
    {
        $this->enable(starts: '+1 hour', ends: '+3 hours');

        $this->assertFalse(MaintenanceSetting::isActive());
        $this->getJson('/api/maintenance/status')
            ->assertOk()
            ->assertJsonPath('active', false)
            ->assertJsonPath('scheduled', true);

        $this->travel(90)->minutes();
        $this->assertTrue(MaintenanceSetting::isActive());
    }

    public function test_hanya_superadmin_boleh_mengubah_dan_user_biasa_tidak_boleh_membaca(): void
    {
        $payload = ['is_enabled' => true, 'ends_at' => now()->addHour()->toIso8601String()];

        $this->actingAs(User::factory()->create(), 'sanctum')
            ->getJson('/api/admin/maintenance')->assertForbidden();
        $this->actingAs(User::factory()->admin()->create(), 'sanctum')
            ->putJson('/api/admin/maintenance', $payload)->assertForbidden();
        $this->assertFalse(MaintenanceSetting::isActive());

        $this->actingAs(User::factory()->superadmin()->create(), 'sanctum')
            ->putJson('/api/admin/maintenance', $payload)->assertOk()
            ->assertJsonPath('data.is_enabled', true);
        $this->assertTrue(MaintenanceSetting::isActive());
    }

    public function test_validasi_waktu_pada_pengaktifan(): void
    {
        $this->actingAs(User::factory()->superadmin()->create(), 'sanctum');

        $this->putJson('/api/admin/maintenance', ['is_enabled' => true])
            ->assertStatus(422)->assertJsonValidationErrors('ends_at');
        $this->putJson('/api/admin/maintenance', ['is_enabled' => true, 'ends_at' => now()->subMinute()->toIso8601String()])
            ->assertStatus(422)->assertJsonValidationErrors('ends_at');
        $this->putJson('/api/admin/maintenance', [
            'is_enabled' => true,
            'starts_at' => now()->addHours(3)->toIso8601String(),
            'ends_at' => now()->addHours(2)->toIso8601String(),
        ])->assertStatus(422)->assertJsonValidationErrors('ends_at');
        $this->putJson('/api/admin/maintenance', ['is_enabled' => true, 'ends_at' => now()->addDays(30)->toIso8601String()])
            ->assertStatus(422)->assertJsonValidationErrors('ends_at');
        $this->putJson('/api/admin/maintenance', [
            'is_enabled' => true,
            'ends_at' => now()->addHour()->toIso8601String(),
            'message' => str_repeat('a', 301),
        ])->assertStatus(422)->assertJsonValidationErrors('message');

        $this->assertFalse(MaintenanceSetting::isActive());
    }

    public function test_pesan_dibersihkan_dari_tag_html(): void
    {
        $this->actingAs(User::factory()->superadmin()->create(), 'sanctum');

        $this->putJson('/api/admin/maintenance', [
            'is_enabled' => true,
            'ends_at' => now()->addHour()->toIso8601String(),
            'message' => "Upgrade  <script>alert(1)</script>server\n\nmalam ini",
        ])->assertOk();

        $this->getJson('/api/maintenance/status')
            ->assertJsonPath('message', 'Upgrade alert(1)server malam ini');
    }

    public function test_akhiri_sekarang_mematikan_maintenance_dan_tercatat(): void
    {
        $admin = User::factory()->superadmin()->create();
        $this->enable();

        $this->actingAs($admin, 'sanctum')->postJson('/api/admin/maintenance/end')->assertOk();

        $this->assertFalse(MaintenanceSetting::isActive());
        $this->assertSame(1, ActivityLog::where('type', ActivityLog::TYPE_MAINTENANCE_CHANGE)->count());
    }

    public function test_pengaktifan_dan_penonaktifan_menimpa_cache_status_seketika(): void
    {
        $admin = User::factory()->superadmin()->create();
        $this->actingAs($admin, 'sanctum');

        $this->getJson('/api/maintenance/status')->assertJsonPath('active', false);
        $this->putJson('/api/admin/maintenance', [
            'is_enabled' => true,
            'ends_at' => now()->addHour()->toIso8601String(),
        ])->assertOk();
        $this->getJson('/api/maintenance/status')->assertJsonPath('active', true);

        $this->putJson('/api/admin/maintenance', ['is_enabled' => false])->assertOk();
        $this->getJson('/api/maintenance/status')->assertJsonPath('active', false);
    }

    public function test_unduhan_apk_diblokir_untuk_siapa_pun_saat_maintenance(): void
    {
        Storage::fake('local');
        $dir = storage_path('app/public/downloads');
        @mkdir($dir, 0777, true);
        file_put_contents($dir.'/cemtrack.apk', 'x');

        try {
            $this->get('/api/downloads/cemtrack.apk')
                ->assertOk()
                ->assertHeader('X-Accel-Redirect', '/_protected_downloads/cemtrack.apk');

            $this->enable();
            $this->get('/api/downloads/cemtrack.apk')->assertStatus(503);
            $this->actingAs(User::factory()->superadmin()->create(), 'sanctum')
                ->get('/api/downloads/cemtrack.apk')->assertStatus(503);
        } finally {
            @unlink($dir.'/cemtrack.apk');
        }
    }
}
