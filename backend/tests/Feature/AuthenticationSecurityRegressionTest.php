<?php

namespace Tests\Feature;

use App\Http\Controllers\Api\AuthController;
use App\Models\User;
use App\Services\GoogleIdTokenVerifier;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Mockery;
use Tests\TestCase;

class AuthenticationSecurityRegressionTest extends TestCase
{
    use RefreshDatabase;

    private const RESET_TOKEN = 'uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0uji0';

    public function test_login_rejects_unknown_authentication_type(): void
    {
        $this->postJson('/api/login', [
            'auth_type' => 'social_media',
            'email' => 'victim@example.com',
            'provider_id' => 'forged-id',
        ])->assertStatus(422)
            ->assertJson(['message' => 'Tipe autentikasi tidak didukung.']);
    }

    public function test_google_login_rejects_invalid_id_token(): void
    {
        $verifier = Mockery::mock(GoogleIdTokenVerifier::class);
        $verifier->shouldReceive('verify')
            ->once()
            ->with('invalid-google-token')
            ->andReturnNull();
        $this->app->instance(GoogleIdTokenVerifier::class, $verifier);

        $this->postJson('/api/login', [
            'auth_type' => 'google',
            'id_token' => 'invalid-google-token',
            'email' => 'victim@example.com',
        ])->assertStatus(401)
            ->assertJsonMissing(['access_token']);

        $this->assertDatabaseMissing('users', ['email' => 'victim@example.com']);
    }

    public function test_google_login_rejects_body_email_that_differs_from_verified_claim(): void
    {
        $this->mockVerifiedGoogleToken('real@example.com', 'google-subject-1');

        $this->postJson('/api/login', [
            'auth_type' => 'google',
            'id_token' => 'valid-google-token',
            'email' => 'victim@example.com',
        ])->assertStatus(401)
            ->assertJsonMissing(['access_token']);

        $this->assertDatabaseCount('users', 0);
    }

    public function test_google_login_uses_verified_claims_and_creates_bound_account(): void
    {
        $this->mockVerifiedGoogleToken('verified@example.com', 'google-subject-2');

        $this->postJson('/api/login', [
            'auth_type' => 'google',
            'id_token' => 'valid-google-token',
            'email' => 'verified@example.com',
            'name' => 'Forged Name',
            'provider_id' => 'forged-provider-id',
        ])->assertOk()
            ->assertJsonStructure(['access_token', 'user' => ['email']]);

        $this->assertDatabaseHas('users', [
            'email' => 'verified@example.com',
            'name' => 'Verified Google User',
            'provider' => 'google',
            'provider_id' => 'google-subject-2',
            'is_active' => true,
        ]);
    }

    public function test_google_redirect_uses_a_one_time_code_without_exposing_the_id_token(): void
    {
        $this->mockVerifiedGoogleToken('redirect@example.com', 'google-redirect-subject');

        $response = $this->withUnencryptedCookie('g_csrf_token', 'csrf-value')
            ->post('/api/google/redirect', [
                'g_csrf_token' => 'csrf-value',
                'credential' => 'valid-google-token',
            ]);

        $response->assertRedirect();
        $code = (string) parse_url($response->headers->get('Location'), PHP_URL_QUERY);
        parse_str($code, $query);
        $this->assertArrayHasKey('google_redirect_code', $query);
        $this->assertStringNotContainsString('valid-google-token', $response->headers->get('Location'));

        $this->postJson('/api/login', [
            'auth_type' => 'google',
            'id_token' => 'redirect.'.$query['google_redirect_code'],
        ])->assertOk()->assertJsonStructure(['access_token', 'user' => ['email']]);

        $this->postJson('/api/login', [
            'auth_type' => 'google',
            'id_token' => 'redirect.'.$query['google_redirect_code'],
        ])->assertStatus(401)->assertJsonMissing(['access_token']);
    }

    public function test_google_login_rejects_inactive_account_without_mutating_binding(): void
    {
        $user = User::factory()->inactive()->create([
            'email' => 'inactive@example.com',
            'password' => null,
            'provider' => 'google',
            'provider_id' => 'original-subject',
        ]);
        $this->mockVerifiedGoogleToken($user->email, 'replacement-subject');

        $this->postJson('/api/login', [
            'auth_type' => 'google',
            'id_token' => 'valid-google-token',
            'email' => $user->email,
        ])->assertStatus(403)
            ->assertJsonMissing(['access_token']);

        $this->assertSame('original-subject', $user->fresh()->provider_id);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_expired_verified_otp_cannot_reset_password(): void
    {
        $user = User::factory()->create([
            'email' => 'expired@example.com',
            'password' => Hash::make('OldPassword1!'),
        ]);
        $oldHash = $user->password;

        // Yang membatasi reset setelah OTP lolos adalah grant dari waktu
        // verifikasi, bukan lagi expires_at kode awal. Simulasikan grant
        // yang sudah lewat 15 menit.
        $this->insertVerifiedOtp(
            $user->email,
            now()->subMinute(),
            now()->subMinutes(AuthController::PASSWORD_RESET_GRANT_TTL_MINUTES + 1),
        );

        $this->postJson('/api/reset-password-otp', [
            'email' => $user->email,
            'reset_token' => self::RESET_TOKEN,
            'password' => 'NewPassword1!',
        ])->assertStatus(422);

        $this->assertSame($oldHash, $user->fresh()->password);
        $this->assertDatabaseHas('password_otps', [
            'email' => $user->email,
            'used' => false,
        ]);
    }

    public function test_fresh_verified_otp_is_consumed_and_existing_sessions_are_revoked(): void
    {
        $user = User::factory()->create([
            'email' => 'fresh@example.com',
            'password' => Hash::make('OldPassword1!'),
        ]);
        $user->createToken('existing-session');
        $this->insertVerifiedOtp($user->email, now()->addMinutes(5));

        $this->postJson('/api/reset-password-otp', [
            'email' => $user->email,
            'reset_token' => self::RESET_TOKEN,
            'password' => 'NewPassword1!',
        ])->assertOk();

        $this->assertTrue(Hash::check('NewPassword1!', $user->fresh()->password));
        $this->assertDatabaseHas('password_otps', [
            'email' => $user->email,
            'used' => true,
        ]);
        $this->assertDatabaseCount('personal_access_tokens', 0);

        $this->postJson('/api/reset-password-otp', [
            'email' => $user->email,
            'reset_token' => self::RESET_TOKEN,
            'password' => 'AnotherPassword1!',
        ])->assertStatus(422);
    }

    private function mockVerifiedGoogleToken(string $email, string $subject): void
    {
        $verifier = Mockery::mock(GoogleIdTokenVerifier::class);
        $verifier->shouldReceive('verify')
            ->once()
            ->with('valid-google-token')
            ->andReturn([
                'sub' => $subject,
                'email' => $email,
                'email_verified' => true,
                'name' => 'Verified Google User',
            ]);
        $this->app->instance(GoogleIdTokenVerifier::class, $verifier);
    }

    private function insertVerifiedOtp(string $email, mixed $expiresAt, mixed $verifiedAt = null): void
    {
        DB::table('password_otps')->insert([
            'email' => $email,
            'otp_hash' => Hash::make('123456'),
            'expires_at' => $expiresAt,
            'verified' => true,
            'verified_at' => $verifiedAt ?? now(),
            'reset_token_hash' => hash('sha256', self::RESET_TOKEN),
            'used' => false,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
