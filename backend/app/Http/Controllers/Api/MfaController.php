<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\MfaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

/**
 * Pengaturan autentikasi dua faktor (opsional) milik akun yang sedang login,
 * plus langkah OTP-email saat login. Passkey didaftarkan lewat PasskeyController.
 */
class MfaController extends Controller
{
    public function __construct(private readonly MfaService $mfa) {}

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
     * Pilih metode MFA: 'off', 'passkey', atau 'email_otp'.
     *
     * - email_otp : wajib `code` dari email (sekaligus bukti akses ke kotak surat).
     * - off       : wajib `code`, atau `current_password` untuk akun ber-password.
     * - passkey   : minimal satu passkey harus sudah terdaftar (pendaftarannya
     *               sendiri sudah butuh re-autentikasi).
     */
    public function update(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'method' => 'required|in:off,passkey,email_otp',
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
        } elseif ($method === 'email_otp' || $this->needsConfirmationToDisable($user, $method)) {
            $usedPassword = $method === 'off'
                && $request->filled('current_password')
                && $user->password
                && Hash::check($request->string('current_password')->toString(), $user->password);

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

        return response()->json($this->summary($user) + [
            'message' => match ($method) {
                'off' => 'Autentikasi dua faktor dinonaktifkan.',
                'passkey' => 'Autentikasi dua faktor memakai passkey diaktifkan.',
                default => 'Autentikasi dua faktor memakai OTP email diaktifkan.',
            },
        ]);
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
            'email_hint' => $this->mfa->maskEmail($user->email),
            'has_password' => (bool) $user->password,
        ];
    }
}
