<?php

namespace App\Services;

use App\Mail\MfaOtpMail;
use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Faktor kedua yang dipilih pengguna sendiri (opt-in). Akun tanpa pilihan
 * ($user->mfa_method === null) login seperti biasa.
 *
 * Metode: 'passkey' (WebAuthn, lihat PasskeyService) dan 'email_otp' (kode
 * 6 digit ke email akun). Kode OTP disimpan sebagai HMAC di cache, punya
 * batas percobaan, dan sekali pakai.
 */
class MfaService
{
    public const METHOD_PASSKEY = 'passkey';

    public const METHOD_EMAIL_OTP = 'email_otp';

    public const CODE_TTL_MINUTES = 10;

    public const MAX_ATTEMPTS = 5;

    public const RESEND_COOLDOWN_SECONDS = 30;

    public function __construct(private readonly PasskeyService $passkeys) {}

    /**
     * Metode yang benar-benar diberlakukan saat login. Passkey tanpa satu pun
     * kredensial tersimpan dianggap nonaktif supaya akun tidak terkunci.
     */
    public function effectiveMethod(User $user): ?string
    {
        return match ($user->mfa_method) {
            self::METHOD_PASSKEY => $this->passkeys->hasCredentials($user) ? self::METHOD_PASSKEY : null,
            self::METHOD_EMAIL_OTP => self::METHOD_EMAIL_OTP,
            default => null,
        };
    }

    /**
     * Payload 202 untuk login, atau null bila akun tidak memakai MFA.
     * Melempar \RuntimeException bila kode email tidak dapat dikirim - login
     * harus gagal, BUKAN lolos tanpa faktor kedua.
     *
     * @return array<string, mixed>|null
     */
    public function loginChallenge(User $user): ?array
    {
        $method = $this->effectiveMethod($user);
        if ($method === null) {
            return null;
        }

        $token = $this->passkeys->issueMfaGrant($user);

        if ($method === self::METHOD_PASSKEY) {
            return [
                'mfa_required' => true,
                'mfa_method' => self::METHOD_PASSKEY,
                'mfa_token' => $token,
                'message' => 'Verifikasi passkey diperlukan untuk menyelesaikan login.',
            ];
        }

        $this->sendCode($user, $this->loginKey($token), 'login');

        return [
            'mfa_required' => true,
            'mfa_method' => self::METHOD_EMAIL_OTP,
            'mfa_token' => $token,
            'email_hint' => $this->maskEmail($user->email),
            'resend_after_seconds' => self::RESEND_COOLDOWN_SECONDS,
            'message' => 'Masukkan kode verifikasi yang dikirim ke email Anda.',
        ];
    }

    /** Kirim ulang kode login. */
    public function resendLoginCode(string $mfaToken): User
    {
        $user = $this->passkeys->verifyGrantUser($mfaToken);
        if ($this->effectiveMethod($user) !== self::METHOD_EMAIL_OTP) {
            throw ValidationException::withMessages(['mfa_token' => 'Akun ini tidak memakai verifikasi OTP email.']);
        }

        $this->sendCode($user, $this->loginKey($mfaToken), 'login');

        return $user;
    }

    public function verifyLoginCode(string $mfaToken, string $code): User
    {
        $user = $this->passkeys->verifyGrantUser($mfaToken);
        if ($this->effectiveMethod($user) !== self::METHOD_EMAIL_OTP) {
            throw ValidationException::withMessages(['mfa_token' => 'Akun ini tidak memakai verifikasi OTP email.']);
        }

        $this->checkCode($this->loginKey($mfaToken), $code);
        $this->passkeys->consumeMfaGrant($mfaToken);

        return $user;
    }

    /** Kode konfirmasi untuk mengubah pengaturan MFA (akun sudah login). */
    public function sendChangeCode(User $user): void
    {
        $this->sendCode($user, $this->changeKey($user), 'change');
    }

    public function verifyChangeCode(User $user, string $code): void
    {
        $this->checkCode($this->changeKey($user), $code);
    }

    public function maskEmail(string $email): string
    {
        [$local, $domain] = array_pad(explode('@', $email, 2), 2, '');

        return Str::substr($local, 0, 2).str_repeat('*', max(2, Str::length($local) - 2)).'@'.$domain;
    }

    private function sendCode(User $user, string $key, string $purpose): void
    {
        if (! Cache::add('mfa-otp-cooldown:'.$key, 1, self::RESEND_COOLDOWN_SECONDS)) {
            throw ValidationException::withMessages([
                'code' => 'Tunggu beberapa saat sebelum meminta kode baru.',
            ]);
        }

        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        $expiresAt = now()->addMinutes(self::CODE_TTL_MINUTES);

        Cache::put('mfa-otp:'.$key, [
            'hash' => $this->hash($code),
            'attempts' => 0,
            'expires_at' => $expiresAt->timestamp,
        ], $expiresAt);

        try {
            Mail::to($user->email)->send(new MfaOtpMail($code, $user->name, self::CODE_TTL_MINUTES, $purpose));
        } catch (\Throwable $exception) {
            // Kode yang tidak pernah sampai tidak boleh menahan cooldown.
            Cache::forget('mfa-otp:'.$key);
            Cache::forget('mfa-otp-cooldown:'.$key);
            report($exception);

            throw new \RuntimeException('Kode verifikasi tidak dapat dikirim.', 0, $exception);
        }
    }

    private function checkCode(string $key, string $code): void
    {
        $invalid = ValidationException::withMessages(['code' => 'Kode tidak valid atau sudah kedaluwarsa.']);

        $data = Cache::get('mfa-otp:'.$key);
        if (! is_array($data) || ! isset($data['hash'], $data['expires_at'])) {
            throw $invalid;
        }

        if ((int) $data['attempts'] >= self::MAX_ATTEMPTS) {
            Cache::forget('mfa-otp:'.$key);
            throw ValidationException::withMessages(['code' => 'Terlalu banyak percobaan. Minta kode baru.']);
        }

        if (! hash_equals($data['hash'], $this->hash(trim($code)))) {
            $data['attempts'] = (int) $data['attempts'] + 1;
            Cache::put('mfa-otp:'.$key, $data, \Carbon\Carbon::createFromTimestamp($data['expires_at']));
            throw $invalid;
        }

        Cache::forget('mfa-otp:'.$key);
    }

    private function hash(string $code): string
    {
        return hash_hmac('sha256', $code, (string) config('app.key'));
    }

    private function loginKey(string $token): string
    {
        return 'login:'.hash('sha256', $token);
    }

    private function changeKey(User $user): string
    {
        return 'change:'.$user->id;
    }
}
