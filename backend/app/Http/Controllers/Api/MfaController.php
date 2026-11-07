<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\User;
use App\Services\ActivityLogService;
use App\Services\GoogleIdTokenVerifier;
use App\Support\PasswordHasher;
use App\Services\MfaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Pengaturan autentikasi dua faktor (opsional) milik akun yang sedang login,
 * plus langkah OTP-email dan TOTP saat login. Passkey didaftarkan lewat
 * PasskeyController.
 */
class MfaController extends Controller
{
    private const OAUTH_REAUTH_MAX_AGE_SECONDS = 300;

    public function __construct(
        private readonly MfaService $mfa,
        private readonly GoogleIdTokenVerifier $googleIdTokens,
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function show(Request $request)
    {
        return response()->json($this->summary($request->user()));
    }

    /** Kirim kode konfirmasi ke email akun untuk mengubah pengaturan MFA. */
    public function sendCode(Request $request)
    {
        try {
            $this->mfa->sendChangeCode($request->user());
        } catch (ValidationException $exception) {
            return response()->json(['errors' => $exception->errors()], 429);
        } catch (\RuntimeException) {
            return response()->json(['message' => 'Kode verifikasi tidak dapat dikirim. Coba lagi.'], 503);
        }

        return response()->json([
            'message' => 'Kode konfirmasi dikirim ke '.$this->mfa->maskEmail($request->user()->email).'.',
            'email_hint' => $this->mfa->maskEmail($request->user()->email),
            'resend_after_seconds' => MfaService::RESEND_COOLDOWN_SECONDS,
        ]);
    }

    /**
     * Pilih metode MFA: 'off', 'passkey', 'email_otp', atau 'totp'.
     *
     * - email_otp : wajib `code` dari email (sekaligus bukti akses ke kotak surat).
     * - off       : wajib `code`, atau `current_password` untuk akun ber-password.
     * - passkey   : minimal satu passkey harus sudah terdaftar (pendaftarannya
     *               sendiri sudah butuh re-autentikasi).
     * - totp      : secret harus sudah dikonfirmasi lewat /mfa/totp/setup +
     *               /mfa/totp/confirm (pembuktian kode itu sendiri sudah
     *               setara dengan re-autentikasi, sama seperti passkey).
     */
    public function update(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'method' => 'required|in:off,passkey,email_otp,totp',
            'code' => 'nullable|string|max:12',
            'current_password' => 'nullable|string|max:255',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        /** @var User $user */
        $user = $request->user();
        $method = $request->string('method')->toString();

        if ($method === 'passkey') {
            if (! $user->passkeys()->exists()) {
                return response()->json([
                    'message' => 'Daftarkan passkey terlebih dahulu sebelum memilih metode ini.',
                ], 422);
            }
        } elseif ($method === 'totp') {
            if (! $user->totp_secret) {
                return response()->json([
                    'message' => 'Siapkan aplikasi autentikator terlebih dahulu sebelum memilih metode ini.',
                ], 422);
            }
        } elseif ($method === 'email_otp' || $this->needsConfirmationToDisable($user, $method)) {
            $usedPassword = $method === 'off'
                && $request->filled('current_password')
                && PasswordHasher::check($request->string('current_password')->toString(), $user->password);

            if (! $usedPassword) {
                if (! $request->filled('code')) {
                    return response()->json(['errors' => ['code' => ['Masukkan kode dari email Anda.']]], 422);
                }

                try {
                    $this->mfa->verifyChangeCode($user, $request->string('code')->toString());
                } catch (ValidationException $exception) {
                    return response()->json(['errors' => $exception->errors()], 422);
                }
            }
        }

        $user->mfa_method = $method === 'off' ? null : $method;
        $user->save();
        if ($method === 'off') {
            $this->mfa->deleteRecoveryCodes($user);
        }

        $message = match ($method) {
            'off' => 'Autentikasi dua faktor dinonaktifkan.',
            'passkey' => 'Autentikasi dua faktor memakai passkey diaktifkan.',
            'totp' => 'Autentikasi dua faktor memakai aplikasi autentikator diaktifkan.',
            default => 'Autentikasi dua faktor memakai OTP email diaktifkan.',
        };

        $this->activityLogs->record($user, ActivityLog::TYPE_MFA_CHANGE, $message, $request);

        return response()->json($this->summary($user) + [
            'message' => $message,
        ]);
    }

    /**
     * Mulai penyiapan TOTP: butuh re-autentikasi (password atau Google ID
     * token baru), sama seperti mendaftarkan passkey baru.
     */
    public function setupTotp(Request $request)
    {
        $user = $request->user();
        if ($response = $this->verifySensitiveAction($request, $user)) {
            return $response;
        }

        return response()->json($this->mfa->setupTotp($user));
    }

    /** Buktikan kode pertama dari aplikasi autentikator untuk menyimpan secret. */
    public function confirmTotp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'code' => 'required|string|max:12',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = $request->user();

        try {
            $this->mfa->confirmTotpSetup($user, $request->string('code')->toString());
        } catch (ValidationException $exception) {
            return response()->json(['errors' => $exception->errors()], 422);
        }

        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_MFA_CHANGE,
            'Aplikasi autentikator (TOTP) berhasil dikonfirmasi',
            $request,
        );

        return response()->json([
            'message' => 'Aplikasi autentikator berhasil dikonfirmasi.',
        ]);
    }

    /** Verifikasi kode login dari aplikasi autentikator; sukses = token Sanctum diterbitkan. */
    public function verifyLoginTotp(Request $request, AuthController $auth)
    {
        $validator = Validator::make($request->all(), [
            'mfa_token' => 'required|string|size:43',
            'code' => 'required|string|max:12',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        try {
            $user = $this->mfa->verifyLoginTotp(
                $request->string('mfa_token')->toString(),
                $request->string('code')->toString(),
            );
        } catch (ValidationException $exception) {
            return response()->json(['errors' => $exception->errors()], 422);
        }

        if (! $user->is_active) {
            return response()->json(['message' => 'Akun Anda tidak aktif. Silakan hubungi admin.'], 403);
        }

        return $auth->completeLogin($user, $request);
    }

    /**
     * Sama seperti PasskeyController::verifySensitiveAction() - akun Google
     * tanpa password membawa ID token Google yang baru, akun ber-password
     * membawa password saat ini. Dipakai sebelum memulai penyiapan TOTP
     * karena endpoint ini membongkar secret ke klien.
     */
    private function verifySensitiveAction(Request $request, User $user): ?JsonResponse
    {
        if ($user->provider === 'google' && ! $user->password) {
            $validator = Validator::make($request->all(), [
                'oauth_id_token' => 'required|string|max:8192',
            ]);
            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            try {
                $claims = $this->googleIdTokens->verify($request->string('oauth_id_token')->toString());
            } catch (\Throwable) {
                return response()->json(['message' => 'Re-autentikasi Google tidak tersedia saat ini.'], 503);
            }

            $issuedAt = isset($claims['iat']) && is_numeric($claims['iat']) ? (int) $claims['iat'] : 0;
            $sameIdentity = $claims
                && hash_equals((string) $user->provider_id, (string) ($claims['sub'] ?? ''))
                && Str::lower((string) $user->email) === Str::lower((string) ($claims['email'] ?? ''));

            if (! $sameIdentity || $issuedAt < now()->subSeconds(self::OAUTH_REAUTH_MAX_AGE_SECONDS)->timestamp) {
                return response()->json([
                    'message' => 'Silakan verifikasi ulang dengan akun Google yang sama untuk melanjutkan.',
                ], 422);
            }

            return null;
        }

        $validator = Validator::make($request->all(), ['current_password' => 'required|string']);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        if (! PasswordHasher::check($request->string('current_password')->toString(), $user->password)) {
            return response()->json(['message' => 'Password saat ini salah.'], 422);
        }

        return null;
    }

    /** Kirim ulang kode login (langkah kedua saat masuk). */
    public function resendLoginCode(Request $request)
    {
        $validator = Validator::make($request->all(), ['mfa_token' => 'required|string|size:43']);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        try {
            $user = $this->mfa->resendLoginCode($request->string('mfa_token')->toString());
        } catch (ValidationException $exception) {
            $status = isset($exception->errors()['code']) ? 429 : 422;

            return response()->json(['errors' => $exception->errors()], $status);
        } catch (\RuntimeException) {
            return response()->json(['message' => 'Kode verifikasi tidak dapat dikirim. Coba lagi.'], 503);
        }

        return response()->json([
            'email_hint' => $this->mfa->maskEmail($user->email),
            'resend_after_seconds' => MfaService::RESEND_COOLDOWN_SECONDS,
        ]);
    }

    /** Verifikasi kode login; sukses = token Sanctum diterbitkan. */
    public function verifyLoginCode(Request $request, AuthController $auth)
    {
        $validator = Validator::make($request->all(), [
            'mfa_token' => 'required|string|size:43',
            'code' => 'required|string|max:12',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        try {
            $user = $this->mfa->verifyLoginCode(
                $request->string('mfa_token')->toString(),
                $request->string('code')->toString(),
            );
        } catch (ValidationException $exception) {
            return response()->json(['errors' => $exception->errors()], 422);
        }

        if (! $user->is_active) {
            return response()->json(['message' => 'Akun Anda tidak aktif. Silakan hubungi admin.'], 403);
        }

        return $auth->completeLogin($user, $request);
    }

    /** Show a new set once; the previous set immediately stops working. */
    public function regenerateRecoveryCodes(Request $request): JsonResponse
    {
        $user = $request->user();
        if ($this->mfa->effectiveMethod($user) === null) {
            return response()->json(['message' => 'Aktifkan autentikasi dua faktor terlebih dahulu.'], 422);
        }
        if ($response = $this->verifySensitiveAction($request, $user)) {
            return $response;
        }
        $codes = $this->mfa->regenerateRecoveryCodes($user);
        $this->activityLogs->record($user, ActivityLog::TYPE_MFA_CHANGE, 'Kode pemulihan MFA dibuat ulang', $request);

        return response()->json(['codes' => $codes, 'remaining' => count($codes)]);
    }

    /** A one-time recovery code completes the same pending MFA grant as OTP. */
    public function verifyRecoveryCode(Request $request, AuthController $auth): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'mfa_token' => 'required|string|size:43',
            'code' => 'required|string|max:32',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        try {
            $user = $this->mfa->verifyRecoveryCode(
                $request->string('mfa_token')->toString(),
                $request->string('code')->toString(),
            );
        } catch (ValidationException $exception) {
            return response()->json(['errors' => $exception->errors()], 422);
        }
        if (! $user->is_active) {
            return response()->json(['message' => 'Akun Anda tidak aktif. Silakan hubungi admin.'], 403);
        }

        return $auth->completeLogin($user, $request);
    }

    private function needsConfirmationToDisable(User $user, string $method): bool
    {
        return $method === 'off' && $user->mfa_method !== null;
    }

    /** @return array<string, mixed> */
    private function summary(User $user): array
    {
        return [
            'method' => $user->mfa_method ?? 'off',
            'passkey_count' => $user->passkeys()->count(),
            'totp_enabled' => (bool) $user->totp_secret,
            'email_hint' => $this->mfa->maskEmail($user->email),
            'has_password' => (bool) $user->password,
            'recovery_codes_remaining' => $this->mfa->remainingRecoveryCodes($user),
        ];
    }
}
