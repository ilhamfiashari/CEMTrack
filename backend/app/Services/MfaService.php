<?php

namespace App\Services;

use App\Mail\MfaOtpMail;
use App\Models\LoginAttempt;
use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use OTPHP\TOTP;

/**
 * Faktor kedua yang dipilih pengguna sendiri (opt-in). Akun tanpa pilihan
 * ($user->mfa_method === null) login seperti biasa.
 *
 * Metode: 'passkey' (WebAuthn, lihat PasskeyService), 'email_otp' (kode
 * 6 digit ke email akun), dan 'totp' (aplikasi autentikator seperti Google
 * Authenticator/Microsoft Authenticator, RFC 6238). Kode email OTP disimpan
 * sebagai HMAC di cache, punya batas percobaan, dan sekali pakai. Secret TOTP
 * disimpan terenkripsi di kolom users.totp_secret (lihat User::casts()) -
 * baru ditulis setelah pengguna membuktikan bisa menghasilkan kode yang valid
 * lewat confirmTotpSetup(), sama seperti passkey baru aktif setelah ceremony
 * WebAuthn berhasil.
 */
class MfaService
{
    public const METHOD_PASSKEY = 'passkey';

    public const METHOD_EMAIL_OTP = 'email_otp';

    public const METHOD_TOTP = 'totp';

    public const CODE_TTL_MINUTES = 10;

    public const MAX_ATTEMPTS = 5;

    public const RESEND_COOLDOWN_SECONDS = 60;

    /**
     * Kode faktor kedua yang boleh salah per AKUN dalam jendela di bawah,
     * dari IP mana pun dan lewat metode apa pun. Throttle di route hanya per
     * IP, jadi tanpa ini penebak dengan banyak IP tidak pernah berhenti
     * (CWE-307).
     */
    public const MAX_FAILURES_PER_USER = 10;

    public const FAILURE_WINDOW_SECONDS = 900;

    /** TTL sesi penyiapan TOTP (antara /mfa/totp/setup dan /mfa/totp/confirm). */
    public const TOTP_SETUP_TTL_MINUTES = 10;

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
            self::METHOD_TOTP => $user->totp_secret ? self::METHOD_TOTP : null,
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

        if ($method === self::METHOD_TOTP) {
            return [
                'mfa_required' => true,
                'mfa_method' => self::METHOD_TOTP,
                'mfa_token' => $token,
                'message' => 'Masukkan kode dari aplikasi autentikator Anda.',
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

        $this->attemptSecondFactor($user, $mfaToken, function () use ($mfaToken, $code): void {
            $this->checkCode($this->loginKey($mfaToken), $code);
        });

        return $user;
    }

    /** @return list<string> Codes are returned only once and never stored in plaintext. */
    public function regenerateRecoveryCodes(User $user): array
    {
        $codes = [];
        $rows = [];
        for ($i = 0; $i < 10; $i++) {
            $raw = strtoupper(bin2hex(random_bytes(10)));
            $codes[] = implode('-', str_split($raw, 4));
            $rows[] = [
                'user_id' => $user->id,
                'code_hash' => $this->hash($raw),
                'created_at' => now(),
                'updated_at' => now(),
            ];
        }
        DB::transaction(function () use ($user, $rows): void {
            DB::table('mfa_recovery_codes')->where('user_id', $user->id)->delete();
            DB::table('mfa_recovery_codes')->insert($rows);
        });

        return $codes;
    }

    public function remainingRecoveryCodes(User $user): int
    {
        return DB::table('mfa_recovery_codes')->where('user_id', $user->id)->count();
    }

    public function deleteRecoveryCodes(User $user): void
    {
        DB::table('mfa_recovery_codes')->where('user_id', $user->id)->delete();
    }

    public function verifyRecoveryCode(string $mfaToken, string $code): User
    {
        $user = $this->passkeys->verifyGrantUser($mfaToken);
        if ($this->effectiveMethod($user) === null) {
            throw ValidationException::withMessages(['mfa_token' => 'Akun ini tidak memerlukan MFA.']);
        }
        $this->attemptSecondFactor($user, $mfaToken, function () use ($user, $code): void {
            $normalized = strtoupper((string) preg_replace('/[\s-]/', '', $code));
            if (! preg_match('/\A[0-9A-F]{20}\z/', $normalized)) {
                throw ValidationException::withMessages(['code' => 'Kode pemulihan tidak valid.']);
            }

            $used = DB::transaction(function () use ($user, $normalized): bool {
                $row = DB::table('mfa_recovery_codes')
                    ->where('user_id', $user->id)
                    ->where('code_hash', $this->hash($normalized))
                    ->lockForUpdate()->first();
                if ($row === null) {
                    return false;
                }
                DB::table('mfa_recovery_codes')->where('id', $row->id)->delete();

                return true;
            });

            if (! $used) {
                throw ValidationException::withMessages(['code' => 'Kode pemulihan tidak valid atau sudah digunakan.']);
            }
        });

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

    public function verifyLoginTotp(string $mfaToken, string $code): User
    {
        $user = $this->passkeys->verifyGrantUser($mfaToken);
        if ($this->effectiveMethod($user) !== self::METHOD_TOTP) {
            throw ValidationException::withMessages(['mfa_token' => 'Akun ini tidak memakai aplikasi autentikator.']);
        }

        $this->attemptSecondFactor($user, $mfaToken, function () use ($user, $code): void {
            if (! $this->verifyTotpCode($user->totp_secret, $code)
                || ! $this->claimTotpCode($user, $code)) {
                throw ValidationException::withMessages(['code' => 'Kode tidak valid atau sudah kedaluwarsa.']);
            }
        });

        return $user;
    }

    /**
     * RFC 6238 bagian 5.2: kode yang sudah diterima tidak boleh diterima lagi.
     * Kode berlaku sampai 90 detik (toleransi satu langkah), jadi tanpa catatan
     * ini orang yang mengintip layar masih sempat memakainya (CWE-294).
     */
    private function claimTotpCode(User $user, string $code): bool
    {
        return Cache::add(
            'mfa-totp-used:'.$user->id.':'.$this->hash(trim($code)),
            1,
            now()->addSeconds(120),
        );
    }

    /**
     * Jalankan satu percobaan faktor kedua dengan jatah per akun dan per sesi
     * login. Jatah diambil SEBELUM kode diperiksa lewat penghitung atomik,
     * supaya tebakan yang datang bersamaan tidak lolos bareng (CWE-362).
     * Sesi login (grant) langsung hangus setelah berhasil, atau setelah
     * terlalu banyak salah. Kegagalan masuk catatan percobaan login.
     */
    private function attemptSecondFactor(User $user, string $mfaToken, \Closure $check): void
    {
        $userKey = 'mfa-failures:'.$user->id;
        $grantKey = 'mfa-grant-failures:'.hash('sha256', $mfaToken);

        if (RateLimiter::hit($userKey, self::FAILURE_WINDOW_SECONDS) > self::MAX_FAILURES_PER_USER) {
            $this->recordFailure($user, 'mfa_locked');

            throw ValidationException::withMessages([
                'code' => 'Terlalu banyak kode salah untuk akun ini. Coba lagi dalam '
                    .max(1, (int) ceil(RateLimiter::availableIn($userKey) / 60)).' menit.',
            ]);
        }

        if (RateLimiter::hit($grantKey, self::FAILURE_WINDOW_SECONDS) > self::MAX_ATTEMPTS) {
            $this->passkeys->consumeMfaGrant($mfaToken);
            $this->recordFailure($user, 'mfa_locked');

            throw ValidationException::withMessages(['code' => 'Terlalu banyak percobaan. Silakan login ulang.']);
        }

        try {
            $check();
        } catch (ValidationException $exception) {
            $this->recordFailure($user, 'wrong_mfa_code');

            throw $exception;
        }

        RateLimiter::clear($userKey);
        RateLimiter::clear($grantKey);
        $this->passkeys->consumeMfaGrant($mfaToken);
    }

    private function recordFailure(User $user, string $reason): void
    {
        LoginAttempt::create([
            'email' => $user->email,
            'user_id' => $user->id,
            'ip_address' => request()->ip(),
            'user_agent' => request()->userAgent(),
            'successful' => false,
            'reason' => $reason,
        ]);
    }

    /**
     * Mulai penyiapan TOTP: buat secret baru dan simpan SEMENTARA di cache
     * (belum ditulis ke users.totp_secret) sampai dibuktikan lewat
     * confirmTotpSetup(), sama seperti challenge registrasi passkey.
     *
     * @return array{secret: string, otpauth_uri: string}
     */
    public function setupTotp(User $user): array
    {
        $totp = TOTP::generate();
        $totp->setLabel($user->email);
        $totp->setIssuer(config('app.name', 'CEMTrack'));

        Cache::put(
            $this->totpSetupKey($user),
            $totp->getSecret(),
            now()->addMinutes(self::TOTP_SETUP_TTL_MINUTES),
        );

        return [
            'secret' => $totp->getSecret(),
            'otpauth_uri' => $totp->getProvisioningUri(),
        ];
    }

    /** Buktikan kepemilikan secret yang baru dibuat, lalu simpan permanen. */
    public function confirmTotpSetup(User $user, string $code): void
    {
        $secret = Cache::get($this->totpSetupKey($user));
        if (! is_string($secret)) {
            throw ValidationException::withMessages(['code' => 'Sesi penyiapan sudah kedaluwarsa. Mulai ulang.']);
        }

        if (! $this->verifyTotpCode($secret, $code)) {
            throw ValidationException::withMessages(['code' => 'Kode tidak valid.']);
        }

        $user->totp_secret = $secret;
        $user->save();

        Cache::forget($this->totpSetupKey($user));
    }

    private function verifyTotpCode(?string $secret, string $code): bool
    {
        if (! $secret) {
            return false;
        }

        $code = trim($code);
        if ($code === '' || ! ctype_digit($code)) {
            return false;
        }

        // Jendela toleransi 1 langkah (30 detik) ke belakang/depan untuk
        // selisih jam wajar antara perangkat pengguna dan server.
        return TOTP::createFromSecret($secret)->verify($code, null, 1);
    }

    private function totpSetupKey(User $user): string
    {
        return 'mfa-totp-setup:'.$user->id;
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
            'expires_at' => $expiresAt->timestamp,
        ], $expiresAt);
        RateLimiter::clear('mfa-otp-attempts:'.$key);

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

        // Penghitung atomik, diambil sebelum kode dibandingkan (CWE-362).
        if (RateLimiter::hit('mfa-otp-attempts:'.$key, self::CODE_TTL_MINUTES * 60) > self::MAX_ATTEMPTS) {
            Cache::forget('mfa-otp:'.$key);
            throw ValidationException::withMessages(['code' => 'Terlalu banyak percobaan. Minta kode baru.']);
        }

        if (! hash_equals($data['hash'], $this->hash(trim($code)))) {
            throw $invalid;
        }

        // pull(): dua permintaan bersamaan dengan kode yang benar hanya boleh
        // menghasilkan satu sesi.
        if (Cache::pull('mfa-otp:'.$key) === null) {
            throw $invalid;
        }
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
