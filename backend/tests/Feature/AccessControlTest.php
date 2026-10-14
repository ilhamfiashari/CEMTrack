<?php

namespace Tests\Feature;

use App\Models\Question;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Pembatasan hak akses: siapa boleh mengakses apa.
 *
 * Ini bagian dengan konsekuensi keamanan paling nyata. Kalau satu saja
 * dari pengujian di sini merah, artinya ada endpoint yang bisa dipakai
 * pengguna biasa untuk melakukan hal yang seharusnya khusus admin.
 */
class AccessControlTest extends TestCase
{
    use RefreshDatabase;

    /** Endpoint admin yang harus tertutup untuk pengguna biasa. */
    public static function endpointAdminProvider(): array
    {
        return [
            'dashboard'        => ['get', '/api/admin/dashboard'],
            'daftar user'      => ['get', '/api/admin/users'],
            'cari user'        => ['get', '/api/admin/users/search'],
            'daftar kendaraan' => ['get', '/api/admin/vehicles'],
            'laporan AI'       => ['get', '/api/admin/ai-report/raw?period=weekly'],
            'keamanan - stats'          => ['get', '/api/admin/security/stats'],
            'keamanan - sesi'           => ['get', '/api/admin/security/sessions'],
            'keamanan - login attempt'  => ['get', '/api/admin/security/login-attempts'],
            'keamanan - kebijakan'      => ['get', '/api/admin/security/policy'],
            'keamanan - aktivitas'      => ['get', '/api/admin/security/activity'],
        ];
    }

    #[DataProvider('endpointAdminProvider')]
    public function test_pengguna_biasa_ditolak_di_endpoint_admin(string $method, string $url): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->{$method.'Json'}($url)->assertStatus(403);
    }

    #[DataProvider('endpointAdminProvider')]
    public function test_admin_diizinkan_di_endpoint_admin(string $method, string $url): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)->{$method.'Json'}($url)->assertSuccessful();
    }

    // ================================================================
    // Kelola FAQ - sempat terbuka untuk semua pengguna
    // ================================================================

    public function test_pengguna_biasa_tidak_bisa_mengubah_faq(): void
    {
        // Dulu kedua endpoint ini sama sekali tidak dijaga middleware admin,
        // sehingga pengguna biasa bisa menyunting/menghapus FAQ siapa pun.
        $user = User::factory()->create();
        $question = Question::create(['title' => 'Asli', 'description' => 'Isi asli', 'position' => 1]);

        $this->actingAs($user)->postJson('/api/question', [
            'id' => $question->id,
            'title' => 'Diubah penyusup',
            'description' => 'Diubah penyusup',
        ])->assertStatus(403);

        $this->assertSame('Asli', $question->fresh()->title);
    }

    public function test_pengguna_biasa_tidak_bisa_menghapus_faq(): void
    {
        $user = User::factory()->create();
        $question = Question::create(['title' => 'Jangan hapus', 'description' => 'Isi', 'position' => 1]);

        $this->actingAs($user)->deleteJson('/api/question', ['id' => $question->id])
            ->assertStatus(403);

        $this->assertDatabaseHas('questions', ['id' => $question->id]);
    }

    public function test_admin_boleh_mengubah_faq(): void
    {
        $admin = User::factory()->admin()->create();
        $question = Question::create(['title' => 'Lama', 'description' => 'Isi', 'position' => 1]);

        $this->actingAs($admin)->postJson('/api/question', [
            'id' => $question->id,
            'title' => 'Sudah diperbarui',
            'description' => 'Isi baru',
        ])->assertSuccessful();

        $this->assertSame('Sudah diperbarui', $question->fresh()->title);
    }

    public function test_semua_pengguna_yang_login_boleh_membaca_faq(): void
    {
        Question::create(['title' => 'Apa itu CEMTrack?', 'description' => 'Aplikasi pelacak emisi.', 'position' => 1]);

        $this->actingAs(User::factory()->create())
            ->getJson('/api/question')
            ->assertSuccessful()
            ->assertJsonFragment(['title' => 'Apa itu CEMTrack?']);
    }

    // ================================================================
    // Promosi/demosi role - khusus superadmin
    // ================================================================

    public function test_admin_biasa_tidak_bisa_mengangkat_user_jadi_admin(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create();

        $this->actingAs($admin)
            ->patchJson("/api/admin/users/{$target->id}/role", ['role' => 'admin'])
            ->assertStatus(403);

        $this->assertSame('user', $target->fresh()->role);
    }

    public function test_superadmin_bisa_mengangkat_user_jadi_admin(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $target = User::factory()->create();

        $this->actingAs($superadmin)
            ->patchJson("/api/admin/users/{$target->id}/role", ['role' => 'admin'])
            ->assertSuccessful();

        $this->assertSame('admin', $target->fresh()->role);
    }

    public function test_role_superadmin_tidak_bisa_diturunkan(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $targetSuper = User::factory()->superadmin()->create();

        $this->actingAs($superadmin)
            ->patchJson("/api/admin/users/{$targetSuper->id}/role", ['role' => 'user'])
            ->assertStatus(403);

        $this->assertSame('superadmin', $targetSuper->fresh()->role);
    }

    public function test_role_hanya_boleh_diisi_user_atau_admin(): void
    {
        // Tidak ada jalur runtime untuk mengangkat siapa pun jadi superadmin.
        $superadmin = User::factory()->superadmin()->create();
        $target = User::factory()->create();

        $this->actingAs($superadmin)
            ->patchJson("/api/admin/users/{$target->id}/role", ['role' => 'superadmin'])
            ->assertStatus(422);

        $this->assertSame('user', $target->fresh()->role);
    }

    // ================================================================
    // Aktif/nonaktif akun
    // ================================================================

    public function test_admin_bisa_menonaktifkan_pengguna_biasa(): void
    {
        $admin = User::factory()->admin()->create();
        $target = User::factory()->create();

        $this->actingAs($admin)
            ->patchJson("/api/admin/users/{$target->id}/status", ['is_active' => false])
            ->assertSuccessful();

        $this->assertFalse((bool) $target->fresh()->is_active);
    }

    public function test_admin_tidak_bisa_menonaktifkan_sesama_admin(): void
    {
        $admin = User::factory()->admin()->create();
        $adminLain = User::factory()->admin()->create();

        $this->actingAs($admin)
            ->patchJson("/api/admin/users/{$adminLain->id}/status", ['is_active' => false])
            ->assertStatus(403);

        $this->assertTrue((bool) $adminLain->fresh()->is_active);
    }

    public function test_status_superadmin_tidak_bisa_diubah_siapa_pun(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $targetSuper = User::factory()->superadmin()->create();

        $this->actingAs($superadmin)
            ->patchJson("/api/admin/users/{$targetSuper->id}/status", ['is_active' => false])
            ->assertStatus(403);

        $this->assertTrue((bool) $targetSuper->fresh()->is_active);
    }

    // ================================================================
    // Penghapusan akun
    // ================================================================

    public function test_superadmin_tidak_bisa_dihapus(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $targetSuper = User::factory()->superadmin()->create();

        $this->actingAs($superadmin)
            ->deleteJson('/api/admin/users', ['id' => $targetSuper->id])
            ->assertStatus(403);

        $this->assertDatabaseHas('users', ['id' => $targetSuper->id]);
    }

    public function test_admin_tidak_bisa_menghapus_akunnya_sendiri(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)
            ->deleteJson('/api/admin/users', ['id' => $admin->id])
            ->assertStatus(403);

        $this->assertDatabaseHas('users', ['id' => $admin->id]);
    }

    // ================================================================
    // Visibilitas daftar user
    // ================================================================

    public function test_admin_biasa_tidak_melihat_admin_lain_di_daftar_user(): void
    {
        $admin = User::factory()->admin()->create();
        $adminLain = User::factory()->admin()->create(['email' => 'adminlain@example.com']);
        $userBiasa = User::factory()->create(['email' => 'userbiasa@example.com']);

        $response = $this->actingAs($admin)->getJson('/api/admin/users')->assertSuccessful();

        $response->assertJsonFragment(['email' => 'userbiasa@example.com']);
        $response->assertJsonMissing(['email' => 'adminlain@example.com']);
    }

    public function test_superadmin_melihat_admin_di_daftar_user(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        User::factory()->admin()->create(['email' => 'adminterlihat@example.com']);

        $this->actingAs($superadmin)->getJson('/api/admin/users')
            ->assertSuccessful()
            ->assertJsonFragment(['email' => 'adminterlihat@example.com']);
    }

    public function test_akun_superadmin_tidak_pernah_muncul_di_daftar_user(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        User::factory()->superadmin()->create(['email' => 'supertersembunyi@example.com']);

        $this->actingAs($superadmin)->getJson('/api/admin/users')
            ->assertSuccessful()
            ->assertJsonMissing(['email' => 'supertersembunyi@example.com']);
    }
}
