<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Laravel\Sanctum\PersonalAccessToken;
use Tests\TestCase;

/**
 * Sesi berakhir setelah 2 jam TANPA AKTIVITAS - bukan 2 jam sejak login.
 *
 * Bedanya penting: pengguna yang masih memakai aplikasi tidak boleh tiba-tiba
 * ter-logout, sedangkan perangkat yang ditinggalkan (atau dicuri) harus
 * kehilangan akses. Selama pengukuran emisi berjalan aplikasi mengirim
 * heartbeat berkala supaya perjalanan panjang tanpa interaksi tidak ikut
 * terputus - lihat SessionController::heartbeat().
 */
class SessionIdleTimeoutTest extends TestCase
{
    use RefreshDatabase;

    private function tokenFor(User $user): string
    {
        return $user->createToken('auth_token')->plainTextToken;
    }

    private function markLastUsed(string $plainTextToken, ?\Carbon\Carbon $moment): void
    {
        $token = PersonalAccessToken::findToken($plainTextToken);
        $token->forceFill(['last_used_at' => $moment])->save();
    }

    public function test_token_yang_menganggur_lebih_dari_dua_jam_ditolak(): void
    {
        $user = User::factory()->create();
        $token = $this->tokenFor($user);

        $this->markLastUsed($token, now()->subMinutes(121));

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/user')
            ->assertStatus(401);
    }

    public function test_token_kedaluwarsa_langsung_dihapus_dari_database(): void
    {
        $user = User::factory()->create();
        $token = $this->tokenFor($user);

        $this->markLastUsed($token, now()->subMinutes(180));

        $this->withHeader('Authorization', "Bearer {$token}")->getJson('/api/user');

        // Bukan sekadar ditolak: barisnya ikut hilang supaya kredensial yang
        // bocor tidak bisa hidup lagi kalau batas waktunya diubah nanti.
        $this->assertNull(PersonalAccessToken::findToken($token));
    }

    public function test_token_yang_baru_dipakai_tetap_berlaku(): void
    {
        $user = User::factory()->create();
        $token = $this->tokenFor($user);

        $this->markLastUsed($token, now()->subMinutes(119));

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/user')
            ->assertSuccessful();
    }

    public function test_setiap_request_menggeser_batas_idle(): void
    {
        $user = User::factory()->create();
        $token = $this->tokenFor($user);

        // Hampir kedaluwarsa, lalu dipakai - pemakaian itu harus mengulang
        // hitungan dari nol, bukan tetap mendekati batas.
        $this->markLastUsed($token, now()->subMinutes(119));

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/user')
            ->assertSuccessful();

        $refreshed = PersonalAccessToken::findToken($token);
        $this->assertTrue($refreshed->last_used_at->gt(now()->subMinutes(1)));
    }

    public function test_heartbeat_menjaga_sesi_selama_pengukuran_berjalan(): void
    {
        $user = User::factory()->create();
        $token = $this->tokenFor($user);

        // Skenario nyata: pengguna menekan "Mulai Pengukuran" lalu layar HP
        // mati berjam-jam. Tanpa heartbeat, tidak ada satu pun request ke
        // server sampai trip selesai disimpan.
        $this->markLastUsed($token, now()->subMinutes(119));

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/session/heartbeat')
            ->assertSuccessful()
            ->assertJsonPath('data.idle_timeout_minutes', 120);

        // Satu jam kemudian sesi masih hidup karena heartbeat tadi.
        $this->travel(60)->minutes();

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/user')
            ->assertSuccessful();
    }

    public function test_idle_timeout_bisa_dimatikan_lewat_konfigurasi(): void
    {
        Config::set('sanctum.idle_timeout', 0);

        $user = User::factory()->create();
        $token = $this->tokenFor($user);

        $this->markLastUsed($token, now()->subDays(30));

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/user')
            ->assertSuccessful();
    }
}
