<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Passkey;
use App\Services\PasskeyService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class PasskeyController extends Controller
{
    public function __construct(private readonly PasskeyService $passkeys) {}

    public function index(Request $request)
    {
        return response()->json([
            'passkeys' => $request->user()->passkeys()
                ->get(['id', 'name', 'last_used_at', 'created_at']),
        ]);
    }

    /** Mulai pendaftaran; password saat ini mencegah token curian menambah MFA penyerang. */
    public function registrationOptions(Request $request)
    {
        $validator = Validator::make($request->all(), ['current_password' => 'required|string']);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = $request->user();
        if (! $user->password || ! Hash::check($request->string('current_password')->toString(), $user->password)) {
            return response()->json(['message' => 'Password saat ini salah.'], 422);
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

        return response()->json([
            'message' => 'Passkey berhasil diaktifkan. Login berikutnya memerlukan verifikasi perangkat.',
            'passkey' => $passkey->only(['id', 'name', 'last_used_at', 'created_at']),
        ], 201);
    }

    public function destroy(Request $request, Passkey $passkey)
    {
        abort_unless($passkey->user_id === $request->user()->id, 404);

        $validator = Validator::make($request->all(), ['current_password' => 'required|string']);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        if (! $request->user()->password || ! Hash::check($request->string('current_password')->toString(), $request->user()->password)) {
            return response()->json(['message' => 'Password saat ini salah.'], 422);
        }

        $passkey->delete();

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
            return response()->json(['errors' => $exception->errors()], 422);
        }

        if (! $user->is_active) {
            return response()->json(['message' => 'Akun Anda tidak aktif. Silakan hubungi admin.'], 403);
        }

        return $auth->completeLogin($user, $request);
    }
}
