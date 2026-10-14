<?php

namespace Tests\Feature;

use App\Models\ActivityLog;
use App\Models\LoginLog;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/**
 * Halaman "Keamanan & Akses": visibilitas peran, pencabutan sesi, pencatatan
 * percobaan login, dan kebijakan keamanan dinamis.
 */
class AdminSecurityTest extends TestCase
{
    use RefreshDatabase;

    // ================================================================
    // stats()
    // ================================================================

    public function test_jumlah_superadmin_disembunyikan_dari_admin_biasa(): void
    {
        $admin = User::factory()->admin()->create();
        User::factory()->superadmin()->create();
        User::factory()->count(2)->create();

        $response = $this->actingAs($admin)->getJson('/api/admin/security/stats')->assertSuccessful();

        $response->assertJsonPath('data.superadmin', null);
        $response->assertJsonPath('data.user.total', 2);
    }

    public function test_superadmin_melihat_jumlah_superadmin(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        User::factory()->superadmin()->create();

        $this->actingAs($superadmin)
            ->getJson('/api/admin/security/stats')
            ->assertSuccessful()
            ->assertJsonPath('data.superadmin.total', 2);
    }

    // ================================================================
    // sessions() / revokeSession()
    // ================================================================

    public function test_sesi_aktif_muncul_setelah_login_sungguhan(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create(['password' => Hash::make('Rahasia123')]);

        $this->postJson('/api/login', [
            'email' => $target->email,
            'password' => 'Rahasia123',
        ])->assertSuccessful();

        $this->actingAs($admin)
            ->getJson('/api/admin/security/sessions')
            ->assertSuccessful()
            ->assertJsonPath('data.0.user.id', $target->id);
    }

    public function test_sesi_hilang_dari_daftar_setelah_dicabut(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create(['password' => Hash::make('Rahasia123')]);

        $this->postJson('/api/login', [
            'email' => $target->email,
            'password' => 'Rahasia123',
        ])->assertSuccessful();

        $logId = LoginLog::where('user_id', $target->id)->value('id');

        $this->actingAs($admin)
            ->deleteJson("/api/admin/security/sessions/{$logId}")
            ->assertSuccessful();

        $this->actingAs($admin)
            ->getJson('/api/admin/security/sessions')
            ->assertJsonCount(0, 'data');
    }

    public function test_tidak_bisa_mencabut_sesi_superadmin(): void
    {
        $admin = User::factory()->admin()->create();
        $superTarget = User::factory()->superadmin()->create();
        $token = $superTarget->createToken('test');
        $log = LoginLog::create([
            'user_id' => $superTarget->id,
            'token_id' => $token->accessToken->id,
            'logged_in_at' => now(),
        ]);

        $this->actingAs($admin)
            ->deleteJson("/api/admin/security/sessions/{$log->id}")
            ->assertStatus(403);

        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->id]);
    }

    public function test_tidak_bisa_mencabut_sesi_sendiri_lewat_endpoint_ini(): void
    {
        $admin = User::factory()->admin()->create();
        $token = $admin->createToken('test');
        $log = LoginLog::create([
            'user_id' => $admin->id,
            'token_id' => $token->accessToken->id,
            'logged_in_at' => now(),
        ]);

        $this->actingAs($admin)
            ->deleteJson("/api/admin/security/sessions/{$log->id}")
            ->assertStatus(403);
    }

    public function test_admin_biasa_tidak_bisa_mencabut_sesi_admin_lain(): void
    {
        $admin = User::factory()->admin()->create();
        $otherAdmin = User::factory()->admin()->create();
        $token = $otherAdmin->createToken('test');
        $log = LoginLog::create([
            'user_id' => $otherAdmin->id,
            'token_id' => $token->accessToken->id,
            'logged_in_at' => now(),
        ]);

        $this->actingAs($admin)
            ->deleteJson("/api/admin/security/sessions/{$log->id}")
            ->assertStatus(403);

        $this->assertDatabaseHas('personal_access_tokens', ['id' => $token->accessToken->id]);
    }

    // ================================================================
    // is_online di GET /admin/users (dipakai kolom "Status" tab Pengguna
    // Sistem - beda dari is_active yang berarti akun diaktifkan/
    // dinonaktifkan admin, bukan sedang login atau tidak).
    // ================================================================

    public function test_user_dengan_sesi_aktif_ditandai_online(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create();
        $token = $target->createToken('test');
        LoginLog::create([
            'user_id' => $target->id,
            'token_id' => $token->accessToken->id,
            'logged_in_at' => now(),
        ]);

        $response = $this->actingAs($admin)->getJson('/api/admin/users')->assertSuccessful();

        $row = collect($response->json('data'))->firstWhere('id', $target->id);
        $this->assertTrue($row['is_online']);
    }

    public function test_user_yang_sudah_logout_tidak_ditandai_online(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create();
        $token = $target->createToken('test');
        LoginLog::create([
            'user_id' => $target->id,
            'token_id' => $token->accessToken->id,
            'logged_in_at' => now(),
        ]);

        // Logout = token dicabut (lihat AuthController::logout()) - baris
        // login_logs-nya TETAP ada (riwayat), tapi token_id-nya sudah tidak
        // berkorespondensi ke token yang masih hidup.
        $token->accessToken->delete();

        $response = $this->actingAs($admin)->getJson('/api/admin/users')->assertSuccessful();

        $row = collect($response->json('data'))->firstWhere('id', $target->id);
        $this->assertFalse($row['is_online']);
    }

    public function test_user_yang_belum_pernah_login_tidak_online_meski_akun_aktif(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create(['is_active' => true]);

        $response = $this->actingAs($admin)->getJson('/api/admin/users')->assertSuccessful();

        $row = collect($response->json('data'))->firstWhere('id', $target->id);
        $this->assertTrue($row['is_active']);
        $this->assertFalse($row['is_online']);
    }

    // ================================================================
    // login attempts
    // ================================================================

    public function test_percobaan_login_salah_tercatat_dan_terlihat_admin(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create(['password' => Hash::make('Rahasia123')]);

        $this->postJson('/api/login', [
            'email' => $target->email,
            'password' => 'password-salah',
        ])->assertStatus(401);

        $this->actingAs($admin)
            ->getJson('/api/admin/security/login-attempts')
            ->assertSuccessful()
            ->assertJsonPath('data.0.successful', false)
            ->assertJsonPath('data.0.reason', 'wrong_password');
    }

    public function test_percobaan_login_ke_email_tidak_dikenal_tetap_terlihat_admin(): void
    {
        $admin = User::factory()->admin()->create();

        $this->postJson('/api/login', [
            'email' => 'tidak.ada@example.com',
            'password' => 'apa-saja',
        ])->assertStatus(401);

        $this->actingAs($admin)
            ->getJson('/api/admin/security/login-attempts')
            ->assertSuccessful()
            ->assertJsonPath('data.0.email', 'tidak.ada@example.com')
            ->assertJsonPath('data.0.user', null);
    }

    public function test_login_berhasil_juga_tercatat_sebagai_percobaan(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create(['password' => Hash::make('Rahasia123')]);

        $this->postJson('/api/login', [
            'email' => $target->email,
            'password' => 'Rahasia123',
        ])->assertSuccessful();

        $this->assertDatabaseHas('login_attempts', [
            'email' => $target->email,
            'successful' => true,
        ]);
    }

    // ================================================================
    // Kebijakan keamanan
    // ================================================================

    public function test_admin_biasa_tidak_bisa_mengubah_kebijakan(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)
            ->postJson('/api/admin/security/policy', [
                'min_password_length' => 10,
                'max_login_attempts' => 5,
                'login_lockout_minutes' => 30,
                'require_2fa_for_admin' => false,
            ])
            ->assertStatus(403);
    }

    public function test_superadmin_mengubah_panjang_password_minimum_langsung_berlaku(): void
    {
        $superadmin = User::factory()->superadmin()->create();

        $this->actingAs($superadmin)
            ->postJson('/api/admin/security/policy', [
                'min_password_length' => 12,
                'max_login_attempts' => 10,
                'login_lockout_minutes' => 15,
                'require_2fa_for_admin' => false,
            ])
            ->assertSuccessful();

        // Berlaku langsung (cache SecurityPolicy::current() dibersihkan saat
        // baris baru dibuat) - password 10 karakter sekarang ditolak.
        $this->postJson('/api/register', [
            'name' => 'Pendek',
            'user_name' => 'pendek123',
            'email' => 'pendek@example.com',
            'password' => 'Pendek123',
            'password_confirmation' => 'Pendek123',
        ])->assertStatus(422);
    }

    public function test_mengunci_akun_lebih_cepat_setelah_kebijakan_diubah(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $this->actingAs($superadmin)->postJson('/api/admin/security/policy', [
            'min_password_length' => 8,
            'max_login_attempts' => 3,
            'login_lockout_minutes' => 15,
            'require_2fa_for_admin' => false,
        ])->assertSuccessful();

        $target = User::factory()->create(['password' => Hash::make('Rahasia123')]);

        for ($i = 1; $i <= 3; $i++) {
            $this->postJson('/api/login', [
                'email' => $target->email,
                'password' => 'salah-'.$i,
            ])->assertStatus(401);
        }

        $this->postJson('/api/login', [
            'email' => $target->email,
            'password' => 'Rahasia123',
        ])->assertStatus(429);
    }

    // ================================================================
    // Aktivitas keamanan lintas pengguna
    // ================================================================

    public function test_aktivitas_keamanan_user_lain_terlihat_admin(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create();

        ActivityLog::create([
            'user_id' => $target->id,
            'type' => ActivityLog::TYPE_PASSWORD_CHANGE,
            'description' => 'Password akun berhasil diperbarui',
            'status' => 'success',
        ]);

        $this->actingAs($admin)
            ->getJson('/api/admin/security/activity')
            ->assertSuccessful()
            ->assertJsonPath('data.0.user_email', $target->email);
    }

    public function test_aktivitas_admin_lain_tidak_terlihat_admin_biasa(): void
    {
        $admin = User::factory()->admin()->create();
        $otherAdmin = User::factory()->admin()->create();

        ActivityLog::create([
            'user_id' => $otherAdmin->id,
            'type' => ActivityLog::TYPE_LOGIN,
            'description' => 'Masuk menggunakan email & password',
            'status' => 'success',
        ]);

        $this->actingAs($admin)
            ->getJson('/api/admin/security/activity')
            ->assertSuccessful()
            ->assertJsonCount(0, 'data');
    }
}
