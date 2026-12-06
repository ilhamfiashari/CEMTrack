<?php

namespace Tests\Unit;

use App\Mail\MfaOtpMail;
use App\Mail\PasswordOtpMail;
use App\Mail\ResetPasswordMail;
use App\Mail\VerifyEmailMail;
use App\Services\GoogleIdTokenVerifier;
use App\Services\LoginActivityLocationService;
use App\Support\PasswordHasher;
use Illuminate\Http\Client\Factory;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use Tests\TestCase;

class WhiteBoxSecurityServicesTest extends TestCase
{
    public function test_google_id_token_verifier_throws_when_client_id_is_missing(): void
    {
        config(['services.google.client_id' => '']);

        $verifier = new GoogleIdTokenVerifier;

        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessage('Google OAuth client ID is not configured.');

        $verifier->verify('dummy.jwt.token');
    }

    public function test_google_id_token_verifier_returns_null_for_malformed_token(): void
    {
        config(['services.google.client_id' => 'cemtrack-test-client-id.apps.googleusercontent.com']);

        $verifier = new GoogleIdTokenVerifier;

        $this->assertNull($verifier->verify('not-a-valid-jwt'));
        $this->assertNull($verifier->verify('eyJhbGciOiJSUzI1NiJ9.eyJzdWIiOiIxIn0.invalid'));
    }

    public function test_password_hasher_supports_legacy_bcrypt_argon2id_and_rejects_invalid_hashes(): void
    {
        $plain = 'CemTrack#QA2026!';
        $bcryptHash = Hash::driver('bcrypt')->make($plain);
        $argonHash = Hash::driver('argon2id')->make($plain);

        $this->assertFalse(PasswordHasher::check($plain, null));
        $this->assertFalse(PasswordHasher::check($plain, ''));
        $this->assertFalse(PasswordHasher::check($plain, 'plaintext-not-a-hash'));
        $this->assertFalse(PasswordHasher::check($plain, '$unknown$invalid$hash'));

        $this->assertTrue(PasswordHasher::check($plain, $bcryptHash));
        $this->assertFalse(PasswordHasher::check('wrong-password', $bcryptHash));

        $this->assertTrue(PasswordHasher::check($plain, $argonHash));
        $this->assertFalse(PasswordHasher::check('wrong-password', $argonHash));
    }

    public function test_login_activity_location_service_covers_private_public_cache_and_failure_branches(): void
    {
        Cache::flush();
        $service = new LoginActivityLocationService;

        // Null and private/loopback IP branches
        $this->assertNull($service->initialLocation(null));
        $this->assertNull($service->resolve(null));
        $this->assertSame('Jaringan lokal / pengembangan', $service->initialLocation('127.0.0.1'));
        $this->assertSame('Jaringan lokal / pengembangan', $service->initialLocation('192.168.10.42'));
        $this->assertSame('Jaringan lokal / pengembangan', $service->resolve('10.0.0.5'));
        $this->assertNull($service->initialLocation('8.8.8.8'));

        // Public IP success with duplicate city/region deduplication
        Http::swap(new Factory);
        Http::preventStrayRequests();
        Http::fake([
            '*ipapi.co/1.1.1.1/*' => Http::response([
                'city' => 'Jakarta',
                'region' => 'Jakarta',
                'country_name' => 'Indonesia',
            ], 200),
            '*ipapi.co/8.8.4.4/*' => Http::response(['error' => true, 'reason' => 'Reserved'], 200),
            '*ipapi.co/9.9.9.9/*' => Http::response([], 503),
            '*ipapi.co/4.2.2.1/*' => Http::response(['city' => '', 'region' => null, 'country_name' => ''], 200),
            '*ipapi.co/4.2.2.2/*' => fn () => throw new RuntimeException('network timeout'),
        ]);

        $this->assertSame('Jakarta, Indonesia', $service->resolve('1.1.1.1'));
        // Second call hits cache without extra HTTP request
        $this->assertSame('Jakarta, Indonesia', $service->resolve('1.1.1.1'));
        $this->assertNull($service->resolve('8.8.4.4'));
        $this->assertNull($service->resolve('9.9.9.9'));
        $this->assertNull($service->resolve('4.2.2.1'));
        $this->assertNull($service->resolve('4.2.2.2'));

        Http::assertSentCount(4);

        // Cache failure branch falls back to direct lookup without throwing 500
        Cache::shouldReceive('remember')
            ->once()
            ->andThrow(new RuntimeException('redis down'));
        $this->assertSame('Jakarta, Indonesia', $service->resolve('1.1.1.1'));
    }

    public function test_mailables_build_expected_envelopes_views_and_rendered_content(): void
    {
        $resetMail = new ResetPasswordMail('https://cemtrack.example/reset?token=abc123', 'Ilham QA');
        $this->assertSame('Reset Password CEMTrack App', $resetMail->envelope()->subject);
        $this->assertSame('emails.reset-password', $resetMail->content()->view);
        $this->assertSame([], $resetMail->attachments());
        $resetHtml = $resetMail->render();
        $this->assertStringContainsString('Ilham QA', $resetHtml);
        $this->assertStringContainsString('https://cemtrack.example/reset?token=abc123', $resetHtml);

        $verifyMail = new VerifyEmailMail('https://cemtrack.example/verify?sig=xyz', 'Budi QA');
        $this->assertSame('Verifikasi Email CEMTrack App', $verifyMail->envelope()->subject);
        $this->assertSame('emails.verify-email', $verifyMail->content()->view);
        $this->assertSame([], $verifyMail->attachments());
        $verifyHtml = $verifyMail->render();
        $this->assertStringContainsString('Budi QA', $verifyHtml);
        $this->assertStringContainsString('https://cemtrack.example/verify?sig=xyz', $verifyHtml);

        $otpMail = new PasswordOtpMail('482910', 'Sari QA', 15);
        $this->assertSame('Kode OTP Reset Password — CEMTrack App', $otpMail->envelope()->subject);
        $this->assertSame('emails.reset-password-otp', $otpMail->content()->view);
        $this->assertSame([], $otpMail->attachments());
        $otpHtml = $otpMail->render();
        $this->assertStringContainsString('482910', $otpHtml);

        $mfaLogin = new MfaOtpMail('739104', 'Rina QA', 10, 'login');
        $this->assertSame('Kode Verifikasi Login — CEMTrack App', $mfaLogin->envelope()->subject);
        $this->assertSame('emails.mfa-otp', $mfaLogin->content()->view);
        $this->assertSame([], $mfaLogin->attachments());
        $this->assertStringContainsString('739104', $mfaLogin->render());

        $mfaChange = new MfaOtpMail('190283', 'Rina QA', 10, 'change');
        $this->assertSame('Kode Konfirmasi Keamanan — CEMTrack App', $mfaChange->envelope()->subject);
        $this->assertStringContainsString('190283', $mfaChange->render());
    }
}
