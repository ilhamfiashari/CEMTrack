<?php

namespace Tests\Feature;

use App\Mail\MfaOtpMail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use OTPHP\TOTP;
use Tests\TestCase;

class MfaApiTest extends TestCase
{
    use RefreshDatabase;

    private function userWithPassword(array $attributes = []): User
    {
        return User::factory()->create($attributes + [
            'email' => 'mfa@example.com',
            'password' => Hash::make('Password123'),
        ]);
    }

    private function addPasskey(User $user): void
    {
        $user->passkeys()->create([
            'credential_id' => 'credential-'.$user->id,
            'credential_data' => '{}',
            'name' => 'Passkey uji',
        ]);
    }

    private function lastOtp(): string
    {
        $sent = Mail::sent(MfaOtpMail::class);
        $this->assertNotEmpty($sent, 'Tidak ada email OTP terkirim.');

        return $sent->last()->otp;
    }

    public function test_akun_tanpa_pilihan_mfa_login_biasa_meski_punya_passkey(): void
    {
        $user = $this->userWithPassword();
        $this->addPasskey($user);

        $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->assertOk()
            ->assertJsonStructure(['access_token']);
    }

    public function test_login_email_otp_mengirim_kode_lalu_menerbitkan_token_setelah_verifikasi(): void
    {
        Mail::fake();
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();

        $response = $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->assertStatus(202)
            ->assertJsonPath('mfa_required', true)
            ->assertJsonPath('mfa_method', 'email_otp')
            ->assertJsonPath('email_hint', 'mf**@example.com')
            ->assertJsonMissing(['access_token']);
        $this->assertDatabaseMissing('login_logs', ['user_id' => $user->id]);

        $token = $response->json('mfa_token');
        $this->postJson('/api/mfa/email/verify', ['mfa_token' => $token, 'code' => '000000'])
            ->assertUnprocessable();

        $this->postJson('/api/mfa/email/verify', ['mfa_token' => $token, 'code' => $this->lastOtp()])
            ->assertOk()
            ->assertJsonStructure(['access_token']);
        $this->assertDatabaseHas('login_logs', ['user_id' => $user->id]);

        // Token MFA sekali pakai.
        $this->postJson('/api/mfa/email/verify', ['mfa_token' => $token, 'code' => $this->lastOtp()])
            ->assertUnprocessable();
    }

    public function test_kode_pemulihan_perlu_reautentikasi_dan_hanya_berlaku_sekali(): void
    {
        Mail::fake();
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();

        $this->actingAs($user, 'sanctum')->postJson('/api/mfa/recovery/regenerate')
            ->assertUnprocessable();
        $this->actingAs($user, 'sanctum')->postJson('/api/mfa/recovery/regenerate', [
            'current_password' => 'wrong',
        ])->assertUnprocessable();
        $generated = $this->actingAs($user, 'sanctum')->postJson('/api/mfa/recovery/regenerate', [
            'current_password' => 'Password123',
        ])->assertOk()->assertJsonCount(10, 'codes')->assertJsonPath('remaining', 10);
        $code = $generated->json('codes.0');
        $this->assertMatchesRegularExpression('/\A[0-9A-F]{4}(?:-[0-9A-F]{4}){4}\z/', $code);
        $this->assertDatabaseMissing('mfa_recovery_codes', ['code_hash' => $code]);

        // Subsequent login grants are independent; a used code never works twice.
        $token = $this->postJson('/api/login', [
            'email' => $user->email, 'password' => 'Password123',
        ])->assertStatus(202)->json('mfa_token');
        $this->postJson('/api/mfa/recovery/verify', [
            'mfa_token' => $token, 'code' => $code,
        ])->assertOk()->assertJsonStructure(['access_token']);
        $this->assertSame(9, $this->actingAs($user, 'sanctum')->getJson('/api/mfa')->json('recovery_codes_remaining'));

        $secondToken = $this->postJson('/api/login', [
            'email' => $user->email, 'password' => 'Password123',
        ])->assertStatus(202)->json('mfa_token');
        $this->postJson('/api/mfa/recovery/verify', [
            'mfa_token' => $secondToken, 'code' => $code,
        ])->assertUnprocessable();
    }

    public function test_membuat_ulang_kode_menghapus_set_lama_dan_nonaktif_mfa_menghapus_kode(): void
    {
        Mail::fake();
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();
        $old = $this->actingAs($user, 'sanctum')->postJson('/api/mfa/recovery/regenerate', [
            'current_password' => 'Password123',
        ])->json('codes.0');
        $this->actingAs($user, 'sanctum')->postJson('/api/mfa/recovery/regenerate', [
            'current_password' => 'Password123',
        ])->assertOk();
        $token = $this->postJson('/api/login', [
            'email' => $user->email, 'password' => 'Password123',
        ])->json('mfa_token');
        $this->postJson('/api/mfa/recovery/verify', [
            'mfa_token' => $token, 'code' => $old,
        ])->assertUnprocessable();

        $this->actingAs($user, 'sanctum')->postJson('/api/mfa/method', [
            'method' => 'off', 'current_password' => 'Password123',
        ])->assertOk()->assertJsonPath('recovery_codes_remaining', 0);
    }

    public function test_kode_otp_hangus_setelah_terlalu_banyak_percobaan_salah(): void
    {
        Mail::fake();
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();
        $token = $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->json('mfa_token');
        $otp = $this->lastOtp();

        // Hindari bentrok kebetulan dengan kode asli.
        $wrong = $otp === '111111' ? '222222' : '111111';
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/mfa/email/verify', ['mfa_token' => $token, 'code' => $wrong])
                ->assertUnprocessable();
        }

        $this->postJson('/api/mfa/email/verify', ['mfa_token' => $token, 'code' => $otp])
            ->assertUnprocessable();
    }

    public function test_kirim_ulang_kode_login_punya_jeda(): void
    {
        Mail::fake();
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();
        $token = $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->json('mfa_token');

        $this->postJson('/api/mfa/email/resend', ['mfa_token' => $token])->assertStatus(429);

        Cache::flush();
        // Grant ikut terhapus oleh flush; login ulang untuk token baru.
        $token = $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->json('mfa_token');
        Cache::forget('mfa-otp-cooldown:login:'.hash('sha256', $token));
        $this->postJson('/api/mfa/email/resend', ['mfa_token' => $token])
            ->assertOk()
            ->assertJsonPath('email_hint', 'mf**@example.com');
    }

    public function test_gagal_kirim_email_tidak_membuat_login_lolos_tanpa_faktor_kedua(): void
    {
        Mail::shouldReceive('to')->andThrow(new \RuntimeException('smtp down'));
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();

        $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->assertStatus(503)
            ->assertJsonMissing(['access_token']);
    }

    public function test_mengaktifkan_email_otp_memerlukan_kode_dari_email(): void
    {
        Mail::fake();
        $user = $this->userWithPassword();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'email_otp'])
            ->assertUnprocessable();

        $this->actingAs($user, 'sanctum')->postJson('/api/mfa/code')->assertOk();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'email_otp', 'code' => '000000'])
            ->assertUnprocessable();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'email_otp', 'code' => $this->lastOtp()])
            ->assertOk()
            ->assertJsonPath('method', 'email_otp');

        $this->assertSame('email_otp', $user->fresh()->mfa_method);
    }

    public function test_menonaktifkan_mfa_akun_password_bisa_dengan_password_saat_ini(): void
    {
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'email_otp'])->save();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'off'])
            ->assertUnprocessable();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'off', 'current_password' => 'SalahPassword'])
            ->assertUnprocessable();
        $this->assertSame('email_otp', $user->fresh()->mfa_method);

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'off', 'current_password' => 'Password123'])
            ->assertOk()
            ->assertJsonPath('method', 'off');
        $this->assertNull($user->fresh()->mfa_method);
    }

    public function test_menonaktifkan_mfa_akun_google_memakai_kode_email(): void
    {
        Mail::fake();
        $user = User::factory()->create([
            'email' => 'g@example.com',
            'password' => null,
            'provider' => 'google',
            'provider_id' => 'sub-1',
        ]);
        $user->forceFill(['mfa_method' => 'email_otp'])->save();

        $this->actingAs($user, 'sanctum')->postJson('/api/mfa/code')->assertOk();
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'off', 'code' => $this->lastOtp()])
            ->assertOk();
        $this->assertNull($user->fresh()->mfa_method);
    }

    public function test_memilih_passkey_hanya_bisa_bila_sudah_ada_passkey(): void
    {
        $user = $this->userWithPassword();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'passkey'])
            ->assertUnprocessable();

        $this->addPasskey($user);
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'passkey'])
            ->assertOk()
            ->assertJsonPath('method', 'passkey')
            ->assertJsonPath('passkey_count', 1);
    }

    public function test_mfa_passkey_tanpa_passkey_tersisa_tidak_mengunci_akun(): void
    {
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'passkey'])->save();

        $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->assertOk()
            ->assertJsonStructure(['access_token']);
    }

    public function test_login_passkey_menyebut_metode_mfa(): void
    {
        $user = $this->userWithPassword();
        $user->forceFill(['mfa_method' => 'passkey'])->save();
        $this->addPasskey($user);

        $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->assertStatus(202)
            ->assertJsonPath('mfa_method', 'passkey');
    }

    public function test_status_mfa_dan_endpoint_butuh_login(): void
    {
        $this->getJson('/api/mfa')->assertUnauthorized();
        $this->postJson('/api/mfa/method', ['method' => 'off'])->assertUnauthorized();

        $user = $this->userWithPassword();
        $this->actingAs($user, 'sanctum')->getJson('/api/mfa')
            ->assertOk()
            ->assertJsonPath('method', 'off')
            ->assertJsonPath('has_password', true);
    }

    public function test_setup_totp_memerlukan_password_saat_ini(): void
    {
        $user = $this->userWithPassword();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/totp/setup')
            ->assertUnprocessable();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/totp/setup', ['current_password' => 'SalahPassword'])
            ->assertUnprocessable();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/totp/setup', ['current_password' => 'Password123'])
            ->assertOk()
            ->assertJsonStructure(['secret', 'otpauth_uri']);
    }

    public function test_penyiapan_dan_konfirmasi_totp_mengaktifkan_metode(): void
    {
        $user = $this->userWithPassword();

        $setup = $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/totp/setup', ['current_password' => 'Password123'])
            ->assertOk()
            ->json();

        // Kode salah tidak boleh lolos ataupun menghapus sesi penyiapan.
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/totp/confirm', ['code' => '000000'])
            ->assertUnprocessable();
        $this->assertNull($user->fresh()->totp_secret);

        $validCode = TOTP::createFromSecret($setup['secret'])->now();
        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/totp/confirm', ['code' => $validCode])
            ->assertOk();
        $this->assertNotNull($user->fresh()->totp_secret);

        // Belum mengubah mfa_method sampai eksplisit dipilih - sama seperti passkey.
        $this->assertNull($user->fresh()->mfa_method);

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'totp'])
            ->assertOk()
            ->assertJsonPath('method', 'totp')
            ->assertJsonPath('totp_enabled', true);
        $this->assertSame('totp', $user->fresh()->mfa_method);
    }

    public function test_memilih_totp_hanya_bisa_bila_sudah_dikonfirmasi(): void
    {
        $user = $this->userWithPassword();

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/mfa/method', ['method' => 'totp'])
            ->assertUnprocessable();
    }

    public function test_login_totp_memerlukan_kode_valid_dan_sekali_pakai(): void
    {
        $user = $this->userWithPassword();
        $secret = TOTP::generate()->getSecret();
        $user->forceFill(['mfa_method' => 'totp', 'totp_secret' => $secret])->save();

        $response = $this->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123'])
            ->assertStatus(202)
            ->assertJsonPath('mfa_required', true)
            ->assertJsonPath('mfa_method', 'totp')
            ->assertJsonMissing(['access_token']);
        $token = $response->json('mfa_token');

        $this->postJson('/api/mfa/totp/verify', ['mfa_token' => $token, 'code' => '000000'])
            ->assertUnprocessable();

        $validCode = TOTP::createFromSecret($secret)->now();
        $this->postJson('/api/mfa/totp/verify', ['mfa_token' => $token, 'code' => $validCode])
            ->assertOk()
            ->assertJsonStructure(['access_token']);

        // Token MFA sekali pakai.
        $this->postJson('/api/mfa/totp/verify', ['mfa_token' => $token, 'code' => $validCode])
            ->assertUnprocessable();
    }
}
