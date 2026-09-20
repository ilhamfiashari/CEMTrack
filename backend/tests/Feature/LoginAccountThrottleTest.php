<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/** CWE-307/CWE-770: tebak password satu akun dari banyak IP harus tetap dibatasi. */
class LoginAccountThrottleTest extends TestCase
{
    use RefreshDatabase;

    private function attempt(string $email, string $password, int $ipSuffix)
    {
        return $this->withServerVariables(['REMOTE_ADDR' => '198.51.100.'.$ipSuffix])
            ->postJson('/api/login', ['email' => $email, 'password' => $password]);
    }

    public function test_akun_dikunci_setelah_10_percobaan_salah_meski_ip_berbeda_beda(): void
    {
        $user = User::factory()->create(['email' => 'target@example.com', 'password' => Hash::make('Benar12345')]);

        for ($i = 1; $i <= 10; $i++) {
            $this->attempt($user->email, 'salah-'.$i, $i)->assertStatus(401);
        }

        // Percobaan ke-11 dari IP lain: dikunci, bahkan dengan password yang BENAR.
        $locked = $this->attempt($user->email, 'Benar12345', 200);
        $locked->assertStatus(429)->assertHeader('Retry-After');
        $this->assertGreaterThan(0, $locked->json('retry_after'));
        $this->assertStringNotContainsString('access_token', (string) $locked->getContent());
    }

    public function test_login_berhasil_mereset_hitungan_gagal(): void
    {
        $user = User::factory()->create(['email' => 'reset@example.com', 'password' => Hash::make('Benar12345')]);

        for ($i = 1; $i <= 9; $i++) {
            $this->attempt($user->email, 'salah-'.$i, $i)->assertStatus(401);
        }
        $this->attempt($user->email, 'Benar12345', 50)->assertOk();

        // Hitungan kembali nol: 9 kegagalan baru masih diizinkan.
        for ($i = 1; $i <= 9; $i++) {
            $this->attempt($user->email, 'salah-lagi-'.$i, 100 + $i)->assertStatus(401);
        }
    }

    public function test_email_tidak_terdaftar_dihitung_sama_sehingga_tidak_membocorkan_keberadaan_akun(): void
    {
        for ($i = 1; $i <= 10; $i++) {
            $this->attempt('tidak.ada@example.com', 'apa-saja', $i)->assertStatus(401);
        }

        $this->attempt('tidak.ada@example.com', 'apa-saja', 90)->assertStatus(429);
    }

    public function test_pembatas_tidak_peka_huruf_besar_kecil_email(): void
    {
        User::factory()->create(['email' => 'kapital@example.com', 'password' => Hash::make('Benar12345')]);

        for ($i = 1; $i <= 10; $i++) {
            $this->attempt($i % 2 ? 'KAPITAL@example.com' : 'kapital@EXAMPLE.com', 'salah', $i)->assertStatus(401);
        }

        $this->attempt('Kapital@Example.com', 'Benar12345', 77)->assertStatus(429);
    }

    public function test_pengguna_lain_tidak_terkena_penguncian_akun_orang(): void
    {
        User::factory()->create(['email' => 'korban@example.com', 'password' => Hash::make('Benar12345')]);
        $lain = User::factory()->create(['email' => 'lain@example.com', 'password' => Hash::make('Benar12345')]);

        for ($i = 1; $i <= 10; $i++) {
            $this->attempt('korban@example.com', 'salah', $i)->assertStatus(401);
        }

        $this->attempt($lain->email, 'Benar12345', 150)->assertOk();
    }
}
