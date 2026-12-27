<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\LoginAttempt;
use App\Models\Passkey;
use App\Models\User;
use App\Services\ActivityLogService;
use App\Services\GoogleIdTokenVerifier;
use App\Services\MfaService;
use App\Support\PasswordHasher;
use App\Services\PasskeyService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

class PasskeyController extends Controller
{
    private const OAUTH_REAUTH_MAX_AGE_SECONDS = 300;

    public function __construct(
        private readonly PasskeyService $passkeys,
        private readonly GoogleIdTokenVerifier $googleIdTokens,
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function index(Request $request)
    {
        return response()->json([
            'passkeys' => $request->user()->passkeys()
                ->get(['id', 'name', 'last_used_at', 'created_at']),
        ]);
    }

    /**
     * Mulai pendaftaran. Aksi ini perlu re-autentikasi agar token Sanctum
     * curian tidak dapat menambah passkey milik penyerang.
     */
    public function registrationOptions(Request $request)
    {
        $user = $request->user();
        if ($response = $this->verifySensitiveAction($request, $user)) {
            return $response;
        }

        return response()->json(['publicKey' => $this->passkeys->registrationOptions($user)]);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'credential' => 'required|array',
            'credential.id' => 'required|string|max:512',
            'credential.rawId' => 'required|string|max:512',
            'credential.type' => 'required|in:public-key',
            'credential.response' => 'required|array',
            'name' => 'nullable|string|max:100',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $record = $this->passkeys->verifyRegistration($request->user(), $request->input('credential'));
        $credentialId = $this->passkeys->credentialId($record);

        if (Passkey::where('credential_id', $credentialId)->exists()) {
            return response()->json(['message' => 'Passkey ini sudah terdaftar.'], 422);
        }

        $passkey = $request->user()->passkeys()->create([
            'credential_id' => $credentialId,
            'credential_data' => $this->passkeys->serializeCredential($record),
            'name' => $request->string('name')->trim()->toString() ?: 'Passkey',
        ]);

        // Mendaftarkan passkey adalah pilihan eksplisit. Bila akun sedang
        // memakai metode lain (mis. OTP email), jangan diganti diam-diam.
        if ($request->user()->mfa_method === null) {
            $request->user()->forceFill(['mfa_method' => MfaService::METHOD_PASSKEY])->save();
        }

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_MFA_CHANGE,
            'Mendaftarkan passkey "'.$passkey->name.'"',
            $request,
        );

        return response()->json([
            'message' => 'Passkey berhasil didaftarkan.',
            'passkey' => $passkey->only(['id', 'name', 'last_used_at', 'created_at']),
        ], 201);
    }

    public function destroy(Request $request, Passkey $passkey)
    {
        abort_unless($passkey->user_id === $request->user()->id, 404);

        if ($response = $this->verifySensitiveAction($request, $request->user())) {
            return $response;
        }

        $passkey->delete();

        // Tanpa passkey tersisa, metode passkey tidak punya faktor lagi.
        $user = $request->user();
        if ($user->mfa_method === MfaService::METHOD_PASSKEY && ! $user->passkeys()->exists()) {
            $user->forceFill(['mfa_method' => null])->save();
        }

        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_MFA_CHANGE,
            'Menghapus passkey "'.$passkey->name.'"',
            $request,
        );

        return response()->json(['message' => 'Passkey dihapus.']);
    }

    public function assertionOptions(Request $request)
    {
        $validator = Validator::make($request->all(), ['mfa_token' => 'required|string|size:43']);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Token hanya lahir setelah password/Google identity lolos di endpoint login.
        // Service menolak token yang tidak cocok atau sudah kedaluwarsa.
        $token = $request->string('mfa_token')->toString();
        try {
            $grantUser = $this->passkeys->verifyGrantUser($token);
            return response()->json(['publicKey' => $this->passkeys->assertionOptions($grantUser, $token)]);
        } catch (\Illuminate\Validation\ValidationException $exception) {
            return response()->json(['errors' => $exception->errors()], 422);
        }
    }

    public function verifyAssertion(Request $request, AuthController $auth)
    {
        $validator = Validator::make($request->all(), [
            'mfa_token' => 'required|string|size:43',
            'credential' => 'required|array',
            'credential.id' => 'required|string|max:512',
            'credential.rawId' => 'required|string|max:512',
            'credential.type' => 'required|in:public-key',
            'credential.response' => 'required|array',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        try {
            $user = $this->passkeys->verifyAssertion(
                $request->string('mfa_token')->toString(),
                $request->input('credential'),
            );
        } catch (\Illuminate\Validation\ValidationException $exception) {
            $this->recordFailedAssertion($request);

            return response()->json(['errors' => $exception->errors()], 422);
        }

        if (! $user->is_active) {
            return response()->json(['message' => 'Akun Anda tidak aktif. Silakan hubungi admin.'], 403);
        }

        return $auth->completeLogin($user, $request, 'Passkey');
    }

    /** Passkey yang ditolak ikut tercatat, sama seperti kode MFA yang salah. */
    private function recordFailedAssertion(Request $request): void
    {
        try {
            $user = $this->passkeys->verifyGrantUser($request->string('mfa_token')->toString());
        } catch (\Throwable) {
            return; // Sesi login palsu atau kedaluwarsa: tidak ada akun untuk dicatat.
        }

        LoginAttempt::create([
            'email' => $user->email,
            'user_id' => $user->id,
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent(),
            'successful' => false,
            'reason' => 'wrong_mfa_code',
        ]);
    }

    /**
     * Password hanya dipakai oleh akun password. Akun Google harus membawa
     * ID token Google yang BARU, terverifikasi signature/audience/issuer-nya,
     * dan subject-nya harus sama dengan binding OAuth milik akun ini.
     */
    private function verifySensitiveAction(Request $request, User $user): ?\Illuminate\Http\JsonResponse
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
}
