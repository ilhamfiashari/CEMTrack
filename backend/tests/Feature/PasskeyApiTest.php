<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\GoogleIdTokenVerifier;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class PasskeyApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_login_memerlukan_passkey_bila_akun_memilikinya(): void
    {
        $user = User::factory()->create([
            'email' => 'passkey@example.com',
            'password' => Hash::make('Password123'),
        ]);
        $user->forceFill(['mfa_method' => 'passkey'])->save();
        $user->passkeys()->create([
            'credential_id' => 'credential-test-yang-sengaja-valid-sebagai-id',
            'credential_data' => '{}',
            'name' => 'Passkey uji',
        ]);

        $this->postJson('/api/login', [
            'email' => $user->email,
            'password' => 'Password123',
        ])->assertStatus(202)
            ->assertJsonPath('mfa_required', true)
            ->assertJsonStructure(['mfa_token'])
            ->assertJsonMissing(['access_token']);

        $this->assertDatabaseMissing('login_logs', ['user_id' => $user->id]);
    }

    public function test_mendaftarkan_passkey_memerlukan_password_saat_ini(): void
    {
        $user = User::factory()->create(['password' => Hash::make('Password123')]);

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/passkeys/registration/options', [
                'current_password' => 'SalahPassword',
            ])
            ->assertUnprocessable()
            ->assertJsonPath('message', 'Password saat ini salah.');
    }

    public function test_pilihan_registrasi_passkey_menggunakan_challenge_dan_user_verification(): void
    {
        $user = User::factory()->create(['password' => Hash::make('Password123')]);

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/passkeys/registration/options', [
                'current_password' => 'Password123',
            ])
            ->assertSuccessful()
            ->assertJsonPath('publicKey.rp.id', 'cemtrack.id')
            ->assertJsonPath('publicKey.authenticatorSelection.userVerification', 'required')
            ->assertJsonStructure(['publicKey' => ['challenge', 'user' => ['id']]]);
    }

    public function test_akun_google_memakai_reautentikasi_oauth_bukan_password_untuk_mengaktifkan_passkey(): void
    {
        $user = User::factory()->create([
            'email' => 'oauth.passkey@example.com',
            'password' => null,
            'provider' => 'google',
            'provider_id' => 'google-subject-123',
        ]);
        $this->mock(GoogleIdTokenVerifier::class, function ($mock): void {
            $mock->shouldReceive('verify')->once()->with('id-token-baru')->andReturn([
                'sub' => 'google-subject-123',
                'email' => 'oauth.passkey@example.com',
                'iat' => now()->timestamp,
            ]);
        });

        $this->actingAs($user, 'sanctum')
            ->postJson('/api/passkeys/registration/options', [
                'oauth_id_token' => 'id-token-baru',
            ])
            ->assertSuccessful()
            ->assertJsonStructure(['publicKey' => ['challenge']]);
    }

    public function test_mfa_token_tidak_dapat_meminta_challenge_bila_palsu(): void
    {
        $this->postJson('/api/passkeys/login/options', [
            'mfa_token' => str_repeat('a', 43),
        ])->assertUnprocessable();
    }
}
