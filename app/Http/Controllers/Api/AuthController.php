<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Facades\DB;
use App\Mail\ResetPasswordMail;
use App\Mail\PasswordOtpMail;
use Carbon\Carbon;
use Illuminate\Support\Facades\Storage;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'user_name' => 'required|string|max:255|unique:users',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => $validator->errors()], 422);
        }

        $user = User::create([
            'name' => $request->name,
            'user_name' => $request->user_name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role' => in_array($request->email, User::SUPERADMIN_EMAILS) ? 'superadmin' : 'user',
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Registrasi behasil! Silahkan login.',
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user
        ], 201);
    }

    public function login(Request $request)
    {
        $authType = $request->input('auth_type', 'normal');

        if ($authType === 'normal') {
            $validator = Validator::make($request->all(), [
                'email' => 'required|string|email',
                'password' => 'required|string',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            $user = User::where('email', $request->email)
                ->where('is_active', 1)
                ->first();

            if (!$user || !$user->password || !Hash::check($request->password, $user->password)) {
                return response()->json([
                    'message' => 'Email atau password salah'
                ], 401);
            }
        } else {
            // Social Login (Google/Facebook)
            $validator = Validator::make($request->all(), [
                'email' => 'required|string|email',
                'name' => 'required|string',
                'user_name' => 'required|string',
                'provider' => 'required|string',
                'provider_id' => 'required|string',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            $user = User::where('email', $request->email)->first();

            if ($user) {
                // If user exists and has a password, it means they registered via normal method
                if ($user->password) {
                    return response()->json([
                        'message' => 'Email sudah terdaftar, silakan login menggunakan password'
                    ], 422);
                }
                
                // If user exists and no password, it means they are a social user
                $user->update([
                    'provider' => $request->provider,
                    'provider_id' => $request->provider_id,
                ]);
            } else {
                // Check if user_name is unique before creating
                $existingUserName = User::where('user_name', $request->user_name)->first();
                if ($existingUserName) {
                    return response()->json([
                        'errors' => ['user_name' => ['Username sudah digunakan.']]
                    ], 422);
                }

                // Register new social user
                $user = User::create([
                    'name' => $request->name,
                    'user_name' => $request->user_name,
                    'email' => $request->email,
                    'password' => null,
                    'provider' => $request->provider,
                    'provider_id' => $request->provider_id,
                    'role' => in_array($request->email, User::SUPERADMIN_EMAILS) ? 'superadmin' : 'user',
                ]);
            }
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logged out successfully'
        ]);
    }

    public function forgotPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|exists:users,email',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => 'Akun tidak ditemukan'], 422);
        }

        $user = User::where('email', $request->email)->first();

        // Generate numeric 6-digit OTP
        $otp = str_pad((string)random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        // Store hashed OTP with expiry (15 minutes)
        DB::table('password_otps')->insert([
            'email' => $user->email,
            'otp_hash' => Hash::make($otp),
            'expires_at' => Carbon::now()->addMinutes(15),
            'verified' => false,
            'used' => false,
            'created_at' => Carbon::now(),
            'updated_at' => Carbon::now(),
        ]);

        // Send OTP email
        Mail::to($user->email)->send(new PasswordOtpMail($otp, $user->name, 15));

        return response()->json([
            'message' => 'OTP terkirim ke email jika terdaftar.'
        ]);
    }

    public function verifyOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|exists:users,email',
            'otp' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $record = DB::table('password_otps')
            ->where('email', $request->email)
            ->where('used', false)
            ->orderByDesc('created_at')
            ->first();

        if (!$record) {
            return response()->json(['message' => 'OTP tidak ditemukan. Silakan minta ulang.'], 422);
        }

        if (Carbon::now()->gt(Carbon::parse($record->expires_at))) {
            return response()->json(['message' => 'OTP sudah kadaluarsa.'], 422);
        }

        if (!Hash::check($request->otp, $record->otp_hash)) {
            return response()->json(['message' => 'OTP salah.'], 422);
        }

        DB::table('password_otps')->where('id', $record->id)->update(['verified' => true, 'updated_at' => Carbon::now()]);

        return response()->json(['message' => 'OTP terverifikasi. Anda dapat mengganti password sekarang.']);
    }

    public function resetPasswordWithOtp(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|exists:users,email',
            'password' => [
                'required',
                'string',
                'min:8',
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*[\d\W]).+$/'
            ],
        ], [
            'password.regex' => 'Password harus memiliki huruf besar, huruf kecil, dan angka atau simbol.'
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Ensure there exists a verified, unused OTP for this email
        $record = DB::table('password_otps')
            ->where('email', $request->email)
            ->where('used', false)
            ->where('verified', true)
            ->orderByDesc('created_at')
            ->first();

        if (!$record) {
            return response()->json(['message' => 'Tidak ada OTP terverifikasi. Silakan verifikasi OTP terlebih dahulu.'], 422);
        }

        $user = User::where('email', $request->email)->first();
        if (!$user) {
            return response()->json(['message' => 'User tidak ditemukan.'], 422);
        }

        $user->update(['password' => Hash::make($request->password)]);

        DB::table('password_otps')->where('id', $record->id)->update(['used' => true, 'updated_at' => Carbon::now()]);

        return response()->json(['message' => 'Password berhasil diperbarui. Silakan login dengan password baru.']);
    }

    public function showResetForm(Request $request, $token)
    {
        // Validasi signature URL (otomatis dilakukan oleh middleware signed jika didaftarkan, 
        // tapi kita cek manual jika tidak pakai middleware)
        if (!$request->hasValidSignature()) {
            abort(403, 'Link reset password tidak valid atau sudah kadaluarsa.');
        }

        return view('auth.reset-password', ['token' => $token]);
    }

    public function resetPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'token' => 'required',
            'password' => 'required|string|min:8|confirmed',
        ]);

        if ($validator->fails()) {
            return back()->withErrors($validator)->withInput();
        }

        try {
            $data = Crypt::decrypt($request->token);
            
            // Cek kadaluarsa manual (tambahan selain signed route)
            if (Carbon::now()->timestamp > $data['expires']) {
                return back()->withErrors(['token' => 'Link reset password sudah kadaluarsa.']);
            }

            $user = User::find($data['user_id']);
            if (!$user) {
                return back()->withErrors(['token' => 'User tidak ditemukan.']);
            }

            $user->update([
                'password' => Hash::make($request->password)
            ]);

            return back()->with('status', 'Password berhasil diperbarui! Silakan login kembali melalui aplikasi.');

        } catch (\Exception $e) {
            return back()->withErrors(['token' => 'Link reset tidak valid.']);
        }
    }

    function changeProfile(Request $request)
    {
        $request->validate([
            'name' => 'required|string',
            'photo' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048'
        ]);

        $updatedUser = ['name' => $request->name];

        if($request->hasFile('photo')) {
            $path = $request->file('photo')->store('users', 'public');
            $updatedUser['photo'] = Storage::url($path);
        }

        $user = $request->user();
        $user->update($updatedUser);

        return response()->json([
            'message' => 'user updated successfully.',
            'data' => $user->fresh(),
        ]);
    }

    /**
     * Ubah password untuk user yang sedang login (butuh password lama),
     * berbeda dari resetPasswordWithOtp() yang dipakai untuk alur lupa
     * password (tanpa login, berbasis OTP).
     */
    function updatePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password' => [
                'required',
                'string',
                'min:8',
                'confirmed',
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*[\d\W]).+$/'
            ],
        ], [
            'new_password.regex' => 'Password baru harus memiliki huruf besar, huruf kecil, dan angka atau simbol.'
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = $request->user();

        if (!$user->password || !Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'message' => 'Password lama salah.'
            ], 422);
        }

        if (Hash::check($request->new_password, $user->password)) {
            return response()->json([
                'message' => 'Password baru tidak boleh sama dengan password lama.'
            ], 422);
        }

        $user->update(['password' => Hash::make($request->new_password)]);

        return response()->json([
            'message' => 'Password berhasil diperbarui.'
        ]);
    }
}
