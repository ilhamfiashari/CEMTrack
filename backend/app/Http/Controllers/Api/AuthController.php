<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\PasswordOtpMail;
use App\Mail\VerifyEmailMail;
use App\Models\LoginLog;
use App\Models\User;
use App\Services\GoogleIdTokenVerifier;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

class AuthController extends Controller
{
    /**
     * Masa berlaku link verifikasi email, dalam jam.
     */
    const EMAIL_VERIFICATION_TTL_HOURS = 24;

    public function __construct(
        private readonly GoogleIdTokenVerifier $googleIdTokens,
    ) {}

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
        ]);

        // 'role' bukan fillable (lihat komentar di User.php) - di-set lewat
        // assignment atribut langsung, bukan mass-assignment.
        $user->role = in_array($request->email, User::SUPERADMIN_EMAILS) ? 'superadmin' : 'user';
        $user->save();

        // Pengiriman email verifikasi sengaja tidak boleh menggagalkan
        // registrasi - akun sudah terlanjur dibuat di atas, dan pengguna
        // masih bisa minta link verifikasi baru lewat endpoint
        // resend-verification kalau pengiriman awal ini gagal (mis. SMTP
        // sedang bermasalah). Tanpa try/catch ini, kegagalan SMTP membuat
        // seluruh proses pendaftaran crash (500) padahal akunnya sendiri
        // sudah berhasil tersimpan.
        $emailSent = true;
        try {
            $this->sendVerificationEmail($user);
        } catch (\Throwable $e) {
            $emailSent = false;
            Log::warning('Failed to send verification email on register', [
                'email' => $user->email,
                'error' => $e->getMessage(),
            ]);
        }

        // Tidak ada access_token yang diterbitkan di sini - akun baru harus
        // memverifikasi email dulu (klik link yang dikirim) sebelum bisa
        // login. Ini memastikan email yang didaftarkan benar milik
        // pengguna, bukan cuma sekadar aktif dipakai langsung.
        return response()->json([
            'message' => $emailSent
                ? 'Registrasi berhasil! Kami sudah mengirim link verifikasi ke email Anda. Silakan cek email dan verifikasi akun sebelum login.'
                : 'Registrasi berhasil, tapi kami gagal mengirim email verifikasi saat ini. Silakan minta link verifikasi baru lewat menu "Kirim ulang verifikasi".',
            'email' => $user->email,
        ], 201);
    }

    private function sendVerificationEmail(User $user)
    {
        $token = Crypt::encrypt([
            'user_id' => $user->id,
            'expires' => Carbon::now()->addHours(self::EMAIL_VERIFICATION_TTL_HOURS)->timestamp,
        ]);

        // urlencode wajib - token base64 dari Crypt::encrypt() bisa
        // mengandung '/' yang akan merusak routing kalau ditaruh mentah
        // di path URL (dianggap pemisah segmen tambahan oleh Laravel).
        $verifyUrl = url('/verify-email/'.urlencode($token));

        Mail::to($user->email)->send(new VerifyEmailMail($verifyUrl, $user->name));
    }

    /**
     * Dibuka lewat link di email verifikasi (web, bukan API) - menandai
     * email pengguna terverifikasi lalu menampilkan halaman konfirmasi
     * yang mengarahkan mereka kembali ke aplikasi untuk login.
     */
    public function verifyEmail(Request $request, $token)
    {
        try {
            $data = Crypt::decrypt($token);

            if (Carbon::now()->timestamp > $data['expires']) {
                return view('auth.verify-email-result', [
                    'success' => false,
                    'message' => 'Link verifikasi sudah kadaluarsa. Silakan minta link verifikasi baru lewat aplikasi.',
                ]);
            }

            $user = User::find($data['user_id']);
            if (! $user) {
                return view('auth.verify-email-result', [
                    'success' => false,
                    'message' => 'Akun tidak ditemukan.',
                ]);
            }

            if (! $user->email_verified_at) {
                // Set langsung ke atribut (bukan lewat update() mass-assign)
                // karena email_verified_at sengaja TIDAK dimasukkan ke daftar
                // Fillable User - ini operasi sistem, bukan input pengguna.
                $user->email_verified_at = Carbon::now();
                $user->save();
            }

            return view('auth.verify-email-result', [
                'success' => true,
                'message' => 'Email '.$user->email.' telah berhasil diverifikasi.',
                // Diarahkan kembali ke halaman login web app setelah verifikasi,
                // supaya pengguna tidak perlu pindah tab/cari sendiri.
                'loginUrl' => 'https://cemtrack.id/#/login',
            ]);
        } catch (\Exception $e) {
            return view('auth.verify-email-result', [
                'success' => false,
                'message' => 'Link verifikasi tidak valid.',
            ]);
        }
    }

    /**
     * Kirim ulang email verifikasi - dipakai kalau email pertama hilang/
     * kadaluarsa. Hanya berlaku untuk akun manual yang belum terverifikasi.
     */
    public function resendVerification(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|exists:users,email',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = User::where('email', $request->email)->first();

        if (! $user->password) {
            return response()->json([
                'message' => 'Akun ini menggunakan login sosial dan tidak memerlukan verifikasi email.',
            ], 422);
        }

        if ($user->email_verified_at) {
            return response()->json([
                'message' => 'Email ini sudah terverifikasi. Silakan login.',
            ], 422);
        }

        try {
            $this->sendVerificationEmail($user);
        } catch (\Throwable $e) {
            Log::warning('Failed to send verification email on resend', [
                'email' => $user->email,
                'error' => $e->getMessage(),
            ]);

            return response()->json([
                'message' => 'Gagal mengirim email verifikasi saat ini. Silakan coba lagi beberapa saat lagi.',
            ], 503);
        }

        return response()->json([
            'message' => 'Link verifikasi baru telah dikirim ke email Anda.',
        ]);
    }

    public function login(Request $request)
    {
        $authType = $request->input('auth_type', 'normal');

        if (! in_array($authType, ['normal', 'google'], true)) {
            return response()->json([
                'message' => 'Tipe autentikasi tidak didukung.',
            ], 422);
        }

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

            if (! $user || ! $user->password || ! Hash::check($request->password, $user->password)) {
                return response()->json([
                    'message' => 'Email atau password salah',
                ], 401);
            }

            // Akun manual (bukan social login) wajib verifikasi email dulu
            // sebelum bisa login - memastikan email yang didaftarkan benar
            // milik pengguna.
            if (! $user->email_verified_at) {
                return response()->json([
                    'message' => 'Email Anda belum diverifikasi. Silakan cek email Anda dan klik link verifikasi, atau minta link baru.',
                    'email_verified' => false,
                ], 403);
            }
        } else {
            // Google Login. Email dan subject hanya boleh berasal dari ID
            // token yang signature/audience/issuer/expiry-nya diverifikasi di
            // server. Nilai identity dari body tidak pernah dipercaya.
            $validator = Validator::make($request->all(), [
                'id_token' => 'required|string|max:8192',
                'email' => 'nullable|string|email|max:255',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            try {
                $claims = $this->googleIdTokens->verify($request->string('id_token')->toString());
            } catch (\Throwable $e) {
                Log::error('Google ID token verification unavailable', [
                    'error' => $e->getMessage(),
                ]);

                return response()->json([
                    'message' => 'Layanan autentikasi Google sedang tidak tersedia.',
                ], 503);
            }

            if (! $claims) {
                return response()->json([
                    'message' => 'Google ID token tidak valid.',
                ], 401);
            }

            $trustedEmail = Str::lower((string) $claims['email']);
            $trustedSubject = (string) $claims['sub'];
            $trustedName = trim((string) ($claims['name'] ?? '')) ?: Str::before($trustedEmail, '@');

            // Jika client masih mengirim email untuk observability, nilainya
            // wajib identik dengan claim yang telah diverifikasi.
            if ($request->filled('email') && Str::lower($request->string('email')->toString()) !== $trustedEmail) {
                return response()->json([
                    'message' => 'Identitas Google tidak cocok dengan request.',
                ], 401);
            }

            $user = User::whereRaw('LOWER(email) = ?', [$trustedEmail])->first();

            if ($user) {
                if ($user->password) {
                    return response()->json([
                        'message' => 'Email sudah terdaftar, silakan login menggunakan password',
                    ], 422);
                }

                if (! $user->is_active) {
                    return response()->json([
                        'message' => 'Akun Anda tidak aktif. Silakan hubungi admin.',
                    ], 403);
                }

                if ($user->provider && $user->provider !== 'google') {
                    return response()->json([
                        'message' => 'Akun ini terhubung ke provider login lain.',
                    ], 422);
                }

                // Token Google yang valid merupakan re-authentication yang
                // aman untuk memigrasikan binding lama ke claim `sub` resmi.
                $user->update([
                    'provider' => 'google',
                    'provider_id' => $trustedSubject,
                ]);
            } else {
                $baseUserName = preg_replace(
                    '/[^a-z0-9._-]/',
                    '',
                    Str::lower(Str::before($trustedEmail, '@')),
                ) ?: 'google-user';
                $userName = Str::limit($baseUserName, 220, '');
                $suffix = 1;

                while (User::where('user_name', $userName)->exists()) {
                    $suffix++;
                    $userName = Str::limit($baseUserName, 210, '').'-'.$suffix;
                }

                $user = User::create([
                    'name' => $trustedName,
                    'user_name' => $userName,
                    'email' => $trustedEmail,
                    'password' => null,
                    'provider' => 'google',
                    'provider_id' => $trustedSubject,
                ]);

                $user->role = in_array($trustedEmail, User::SUPERADMIN_EMAILS, true) ? 'superadmin' : 'user';
                $user->is_active = true;
                $user->email_verified_at = Carbon::now();
                $user->save();
            }
        }

        // Defense in depth: semua metode login harus melewati pemeriksaan
        // status tepat sebelum token Sanctum diterbitkan.
        if (! $user->is_active) {
            return response()->json([
                'message' => 'Akun Anda tidak aktif. Silakan hubungi admin.',
            ], 403);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        LoginLog::create([
            'user_id' => $user->id,
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent(),
            'logged_in_at' => Carbon::now(),
        ]);

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logged out successfully',
        ]);
    }

    public function forgotPassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|exists:users,email',
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Akun tidak ditemukan'], 422);
        }

        $user = User::where('email', $request->email)->first();

        // Generate numeric 6-digit OTP
        $otp = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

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
        try {
            Mail::to($user->email)->send(new PasswordOtpMail($otp, $user->name, 15));
        } catch (\Throwable $e) {
            Log::warning('Failed to send password OTP email', [
                'email' => $user->email,
                'error' => $e->getMessage(),
            ]);

            return response()->json([
                'message' => 'Gagal mengirim OTP saat ini. Silakan coba lagi beberapa saat lagi.',
            ], 503);
        }

        return response()->json([
            'message' => 'OTP terkirim ke email jika terdaftar.',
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

        if (! $record) {
            return response()->json(['message' => 'OTP tidak ditemukan. Silakan minta ulang.'], 422);
        }

        if (Carbon::now()->gt(Carbon::parse($record->expires_at))) {
            return response()->json(['message' => 'OTP sudah kadaluarsa.'], 422);
        }

        if (! Hash::check($request->otp, $record->otp_hash)) {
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
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*[\d\W]).+$/',
            ],
        ], [
            'password.regex' => 'Password harus memiliki huruf besar, huruf kecil, dan angka atau simbol.',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $passwordReset = DB::transaction(function () use ($request) {
            // Periksa expiry lagi tepat saat mutasi. Row lock membuat dua
            // request paralel tidak dapat memakai OTP yang sama dua kali.
            $record = DB::table('password_otps')
                ->where('email', $request->email)
                ->where('used', false)
                ->where('verified', true)
                ->where('expires_at', '>', Carbon::now())
                ->orderByDesc('created_at')
                ->lockForUpdate()
                ->first();

            if (! $record) {
                return false;
            }

            $user = User::where('email', $request->email)
                ->lockForUpdate()
                ->first();

            if (! $user) {
                return false;
            }

            $user->password = Hash::make($request->password);

            if (! $user->email_verified_at) {
                $user->email_verified_at = Carbon::now();
            }

            $user->save();

            DB::table('password_otps')
                ->where('id', $record->id)
                ->where('used', false)
                ->update([
                    'used' => true,
                    'updated_at' => Carbon::now(),
                ]);

            // Password reset harus mengakhiri seluruh sesi lama agar token
            // yang mungkin sudah dicuri tidak tetap dapat digunakan.
            $user->tokens()->delete();

            return true;
        }, 3);

        if (! $passwordReset) {
            return response()->json([
                'message' => 'OTP tidak valid, sudah digunakan, atau sudah kadaluarsa.',
            ], 422);
        }

        return response()->json(['message' => 'Password berhasil diperbarui. Silakan login dengan password baru.']);
    }

    public function showResetForm(Request $request, $token)
    {
        // Validasi signature URL (otomatis dilakukan oleh middleware signed jika didaftarkan,
        // tapi kita cek manual jika tidak pakai middleware)
        if (! $request->hasValidSignature()) {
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
            if (! $user) {
                return back()->withErrors(['token' => 'User tidak ditemukan.']);
            }

            $user->update([
                'password' => Hash::make($request->password),
            ]);

            // Sama seperti resetPasswordWithOtp() - reset password lewat link
            // email sudah membuktikan kepemilikan email, jadi tandai
            // terverifikasi juga kalau belum, biar tidak diblokir saat login.
            if (! $user->email_verified_at) {
                $user->email_verified_at = Carbon::now();
                $user->save();
            }

            return back()->with('status', 'Password berhasil diperbarui! Silakan login kembali melalui aplikasi.');

        } catch (\Exception $e) {
            return back()->withErrors(['token' => 'Link reset tidak valid.']);
        }
    }

    public function changeProfile(Request $request)
    {
        $request->validate([
            'name' => 'required|string',
            'photo' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
        ]);

        $updatedUser = ['name' => $request->name];

        if ($request->hasFile('photo')) {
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
    public function updatePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string',
            'new_password' => [
                'required',
                'string',
                'min:8',
                'confirmed',
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*[\d\W]).+$/',
            ],
        ], [
            'new_password.regex' => 'Password baru harus memiliki huruf besar, huruf kecil, dan angka atau simbol.',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = $request->user();

        if (! $user->password || ! Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'message' => 'Password lama salah.',
            ], 422);
        }

        if (Hash::check($request->new_password, $user->password)) {
            return response()->json([
                'message' => 'Password baru tidak boleh sama dengan password lama.',
            ], 422);
        }

        $user->update(['password' => Hash::make($request->new_password)]);

        return response()->json([
            'message' => 'Password berhasil diperbarui.',
        ]);
    }
}
