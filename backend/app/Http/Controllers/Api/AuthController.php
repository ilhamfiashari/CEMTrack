<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\PasswordOtpMail;
use App\Mail\VerifyEmailMail;
use App\Models\LoginLog;
use App\Models\User;
use App\Services\GoogleIdTokenVerifier;
use App\Support\PhotoUpload;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Laravel\Sanctum\PersonalAccessToken;

class AuthController extends Controller
{
    /**
     * Masa berlaku link verifikasi email, dalam jam.
     */
    const EMAIL_VERIFICATION_TTL_HOURS = 24;

    /**
     * Masa berlaku kode yang dikirim ke email. Setelah kode ini berhasil
     * diverifikasi, pengguna mendapat jendela terpisah untuk menyimpan
     * password baru (lihat PASSWORD_RESET_GRANT_TTL_MINUTES).
     */
    const PASSWORD_OTP_TTL_MINUTES = 1;

    /**
     * Masa berlaku otorisasi reset SETELAH OTP dinyatakan benar. Ini tidak
     * memakai sisa masa OTP dari saat email dikirim: pengguna yang memasukkan
     * OTP dengan benar tepat sebelum menit ke-15 tetap punya waktu wajar untuk
     * mengisi dan menyimpan password baru.
     */
    const PASSWORD_RESET_GRANT_TTL_MINUTES = 15;

    /**
     * Berapa kali satu OTP boleh salah ditebak sebelum dianggap hangus.
     * Menempel pada baris OTP-nya, jadi tidak bisa diakali dengan berganti
     * IP seperti throttle di route - lihat verifyOtp().
     */
    const MAX_OTP_VERIFY_ATTEMPTS = 5;

    /**
     * Berapa OTP yang boleh diminta untuk satu email dalam satu jam. Setelah
     * jatah ini habis, waktu tunggu dihitung dari request tertua di jendela
     * tersebut dan dikirim ke aplikasi untuk ditampilkan sebagai countdown.
     */
    const MAX_OTP_REQUESTS_PER_EMAIL = 3;

    const OTP_REQUEST_COOLDOWN_MINUTES = 60;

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
        // Jangan membangun URL dari host request atau APP_URL yang kebetulan
        // masih berupa IP VPS. Sertifikat TLS diterbitkan untuk domain
        // cemtrack.id, bukan untuk 103.247.10.78; link HTTPS ke IP akan
        // selalu ditolak browser dengan ERR_CERT_COMMON_NAME_INVALID.
        $verifyUrl = rtrim((string) config('app.email_verification_url'), '/')
            .'/verify-email/'.rawurlencode($token);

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
        // Sengaja TIDAK memakai exists:users,email. Sebelumnya email yang
        // tidak terdaftar dijawab 422 "Akun tidak ditemukan" sementara yang
        // terdaftar dijawab 200 - selisih itu cukup untuk memetakan siapa
        // saja yang punya akun di sini (email enumeration). Sekarang kedua
        // kasus dijawab sama persis, dan pesannya sudah netral sejak awal
        // ("jika terdaftar").
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $now = Carbon::now();
        $expiresAt = $now->copy()->addMinutes(self::PASSWORD_OTP_TTL_MINUTES);
        $neutralResponse = response()->json($this->otpRequestResponse(
            $now,
            $expiresAt,
            self::MAX_OTP_REQUESTS_PER_EMAIL,
        ));

        $user = User::where('email', $request->email)->first();

        if (! $user) {
            return $neutralResponse;
        }

        // Batas per-EMAIL, bukan cuma per-IP seperti throttle di route.
        // Tanpa ini, penyerang berganti-ganti IP bisa membanjiri inbox satu
        // korban dengan OTP terus-menerus (mail bombing) sekaligus memaksa
        // server mengirim email tanpa henti.
        $recentOtps = DB::table('password_otps')
            ->where('email', $user->email)
            ->where('created_at', '>', $now->copy()->subMinutes(self::OTP_REQUEST_COOLDOWN_MINUTES))
            ->orderBy('created_at')
            ->get(['id', 'created_at']);

        if ($recentOtps->count() >= self::MAX_OTP_REQUESTS_PER_EMAIL) {
            $retryAt = Carbon::parse($recentOtps->first()->created_at)
                ->addMinutes(self::OTP_REQUEST_COOLDOWN_MINUTES);
            $retryAfterSeconds = max(0, (int) $now->diffInSeconds($retryAt, false));

            Log::info('Password OTP request throttled per email', [
                'email' => $user->email,
            ]);

            return response()->json([
                'message' => 'Batas 3 permintaan OTP telah tercapai. Silakan coba lagi setelah waktu tunggu berakhir.',
                'code' => 'otp_request_limit_reached',
                'retry_at' => $retryAt->toIso8601String(),
                'retry_after_seconds' => $retryAfterSeconds,
                'request_limit' => self::MAX_OTP_REQUESTS_PER_EMAIL,
            ], 429);
        }

        // Generate numeric 6-digit OTP
        $otp = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        // Store hashed OTP with expiry. Masa OTP dihitung sejak dikirim.
        $otpId = DB::table('password_otps')->insertGetId([
            'email' => $user->email,
            'otp_hash' => Hash::make($otp),
            'attempts' => 0,
            'expires_at' => $expiresAt,
            'verified' => false,
            'used' => false,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        // Send OTP email
        try {
            Mail::to($user->email)->send(new PasswordOtpMail(
                $otp,
                $user->name,
                self::PASSWORD_OTP_TTL_MINUTES,
            ));
        } catch (\Throwable $e) {
            Log::warning('Failed to send password OTP email', [
                'email' => $user->email,
                'error' => $e->getMessage(),
            ]);

            // Jangan menghabiskan jatah request jika email gagal dikirim.
            DB::table('password_otps')->where('id', $otpId)->delete();

            return response()->json([
                'message' => 'Gagal mengirim OTP saat ini. Silakan coba lagi beberapa saat lagi.',
            ], 503);
        }

        return response()->json($this->otpRequestResponse(
            $now,
            $expiresAt,
            max(0, self::MAX_OTP_REQUESTS_PER_EMAIL - $recentOtps->count() - 1),
        ));
    }

    /**
     * Payload satu sumber waktu untuk UI OTP. Selisih expires_at dan
     * server_time dipakai aplikasi sehingga jam perangkat tidak mengubah
     * durasi countdown yang tampil.
     */
    private function otpRequestResponse(Carbon $serverTime, Carbon $expiresAt, int $remainingRequests): array
    {
        return [
            'message' => 'OTP terkirim ke email jika terdaftar.',
            'server_time' => $serverTime->toIso8601String(),
            'otp_expires_at' => $expiresAt->toIso8601String(),
            'otp_expires_in_seconds' => self::PASSWORD_OTP_TTL_MINUTES * 60,
            'remaining_requests' => $remainingRequests,
            'request_limit' => self::MAX_OTP_REQUESTS_PER_EMAIL,
        ];
    }

    public function verifyOtp(Request $request)
    {
        // exists:users,email dilepas dengan alasan yang sama seperti di
        // forgotPassword(): jawabannya tidak boleh membedakan email yang
        // terdaftar dari yang tidak. Email yang tidak terdaftar otomatis
        // tidak punya baris OTP, jadi jatuh ke cabang "OTP tidak ditemukan"
        // yang sama dengan email terdaftar yang belum meminta OTP.
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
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
            return response()->json([
                'message' => 'Waktu OTP telah habis. Silakan minta OTP lagi.',
                'code' => 'otp_expired',
            ], 422);
        }

        // Batas salah-tebak yang menempel pada OTP-nya sendiri. Throttle di
        // route hanya per-IP, sehingga penyerang dengan banyak IP masih bisa
        // menyapu 6 digit (1 juta kemungkinan) secara paralel. Dengan
        // penghitung ini, satu OTP mati setelah beberapa kali salah tanpa
        // peduli dari mana asal requestnya.
        if ($record->attempts >= self::MAX_OTP_VERIFY_ATTEMPTS) {
            return response()->json([
                'message' => 'Terlalu banyak percobaan OTP. Silakan minta OTP baru.',
            ], 429);
        }

        if (! Hash::check($request->otp, $record->otp_hash)) {
            // Naikkan penghitung lewat increment atomik supaya percobaan
            // yang datang bersamaan tidak saling menimpa hitungannya.
            DB::table('password_otps')
                ->where('id', $record->id)
                ->increment('attempts', 1, ['updated_at' => Carbon::now()]);

            return response()->json(['message' => 'OTP salah.'], 422);
        }

        $verifiedAt = Carbon::now();

        DB::table('password_otps')->where('id', $record->id)->update([
            'verified' => true,
            'verified_at' => $verifiedAt,
            'updated_at' => $verifiedAt,
        ]);

        return response()->json([
            'message' => 'OTP terverifikasi. Anda dapat mengganti password sekarang.',
            'reset_grant_expires_in_minutes' => self::PASSWORD_RESET_GRANT_TTL_MINUTES,
        ]);
    }

    public function resetPasswordWithOtp(Request $request)
    {
        // exists:users,email dilepas (email enumeration - lihat catatan di
        // forgotPassword()). Email tanpa OTP terverifikasi akan gagal di
        // pencarian record di bawah dan dijawab pesan generik yang sama.
        $validator = Validator::make($request->all(), [
            'email' => 'required|email',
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
                // OTP telah dicek saat verifyOtp(). Dari titik itu yang
                // berlaku adalah jendela otorisasi reset, bukan sisa masa
                // kode yang mungkin tinggal beberapa detik saat pengguna
                // berpindah ke layar password baru.
                ->where('verified_at', '>', Carbon::now()->subMinutes(self::PASSWORD_RESET_GRANT_TTL_MINUTES))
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
        // Aturan password disamakan dengan resetPasswordWithOtp() dan
        // updatePassword(). Sebelumnya jalur ini hanya meminta min:8, jadi
        // pengguna bisa memasang password lemah lewat link email padahal
        // ditolak di dua jalur lain - kebijakan yang paling longgar
        // menentukan keamanan sebenarnya, jadi tidak boleh ada yang bocor.
        $validator = Validator::make($request->all(), [
            'token' => 'required',
            'password' => [
                'required',
                'string',
                'min:8',
                'confirmed',
                'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*[\d\W]).+$/',
            ],
        ], [
            'password.regex' => 'Password harus memiliki huruf besar, huruf kecil, dan angka atau simbol.',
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

            // Cabut SEMUA sesi lama, persis seperti resetPasswordWithOtp().
            // Reset password lewat link email umumnya dilakukan justru karena
            // akunnya dicurigai diakses orang lain - kalau token lama tetap
            // hidup, penyusupnya sama sekali tidak terusir.
            $user->tokens()->delete();

            return back()->with('status', 'Password berhasil diperbarui! Silakan login kembali melalui aplikasi.');

        } catch (\Exception $e) {
            return back()->withErrors(['token' => 'Link reset tidak valid.']);
        }
    }

    public function changeProfile(Request $request)
    {
        $request->validate([
            'name' => 'required|string',
            'photo' => PhotoUpload::rules(),
            'phone' => 'nullable|string|max:30',
            'date_of_birth' => 'nullable|date',
            'gender' => 'nullable|string|in:Laki-laki,Perempuan',
            'address' => 'nullable|string|max:500',
        ]);

        $updatedUser = ['name' => $request->name];

        // Field opsional - hanya ditulis kalau memang dikirim, supaya request
        // yang cuma ganti nama/foto (mis. dari popup Edit Profil versi lama)
        // tidak sengaja mengosongkan data yang sudah tersimpan sebelumnya.
        foreach (['phone', 'date_of_birth', 'gender', 'address'] as $field) {
            if ($request->has($field)) {
                $updatedUser[$field] = $request->input($field);
            }
        }

        if ($request->hasFile('photo')) {
            $updatedUser['photo'] = PhotoUpload::store($request->file('photo'), 'users');
        }

        $user = $request->user();
        $user->update($updatedUser);

        return response()->json([
            'message' => 'user updated successfully.',
            'data' => $user->fresh(),
        ]);
    }

    /**
     * Aktivitas login TERBARU milik pengguna yang sedang login sendiri -
     * versi self-service dari AdminController::userLoginLogs() (yang cuma
     * bisa dipakai admin untuk melihat riwayat user lain). Dipakai kartu
     * "Aktivitas Akun" di layar Profil.
     */
    public function myLoginLog(Request $request)
    {
        $user = $request->user();
        $log = LoginLog::where('user_id', $user->id)
            ->latest('logged_in_at')
            ->first();

        return response()->json([
            'data' => $log ? [
                'ip_address' => $this->maskIp($log->ip_address),
                'user_agent' => $log->user_agent,
                'logged_in_at' => $log->logged_in_at,
                'location' => $this->lookupIpLocation($log->ip_address),
                // Permintaan ini sendiri baru bisa sampai ke sini kalau
                // token Sanctum yang dipakai masih valid - jadi benar bahwa
                // sesi saat ini aktif setiap kali endpoint ini berhasil
                // merespons.
                'session_status' => 'Aktif sekarang',
                'login_method' => $user->provider === 'google'
                    ? 'Google'
                    : 'Email & Password',
                'last_active' => $this->relativeTimeLabel($log->logged_in_at),
            ] : null,
        ]);
    }

    /**
     * Sensor sebagian alamat IP sebelum dikirim ke client (mis.
     * "182.3.45.67" -> "182.3.xxx.xxx") - kartu "Aktivitas Akun" cuma perlu
     * meyakinkan pengguna dari kota/jaringan mana login terakhir terjadi,
     * bukan menampilkan alamat IP penuh yang bisa jadi info sensitif kalau
     * layar ini kebetulan terlihat orang lain (mis. screen share/screenshot).
     * Lokasi geografis tetap dihitung dari IP ASLI (lihat lookupIpLocation)
     * sebelum disensor di sini - hanya representasi yang dikirim ke
     * frontend yang disamarkan.
     */
    private function maskIp(?string $ip): ?string
    {
        if (! $ip) return null;

        if (str_contains($ip, '.')) {
            $parts = explode('.', $ip);
            if (count($parts) === 4) {
                return "{$parts[0]}.{$parts[1]}.xxx.xxx";
            }
        }

        if (str_contains($ip, ':')) {
            $parts = explode(':', $ip);
            $visible = array_slice($parts, 0, 2);
            return implode(':', $visible) . ':xxxx:xxxx';
        }

        return $ip;
    }

    /**
     * Label relatif Bahasa Indonesia ("Baru saja", "5 menit lalu", dst.) -
     * TIDAK memakai Carbon::diffForHumans() bawaan karena locale app ini
     * default-nya 'en' (lihat config/app.php) dan tidak ada
     * Carbon::setLocale('id') global di manapun - mengubahnya di sini akan
     * jadi efek samping global yang tidak terduga untuk request lain.
     */
    private function relativeTimeLabel(?Carbon $time): ?string
    {
        if (! $time) return null;

        // diffInMinutes()/diffInHours()/diffInDays() di versi Carbon ini
        // mengembalikan float (mis. 5.7703300166667), bukan int seperti versi
        // lama - dibulatkan ke bawah secara eksplisit di sini supaya labelnya
        // tidak menampilkan pecahan mentah ("5.77 menit lalu").
        $seconds = (int) $time->diffInSeconds(now());
        if ($seconds < 60) return 'Baru saja';

        $minutes = (int) $time->diffInMinutes(now());
        if ($minutes < 60) return "{$minutes} menit lalu";

        $hours = (int) $time->diffInHours(now());
        if ($hours < 24) return "{$hours} jam lalu";

        $days = (int) $time->diffInDays(now());
        if ($days < 30) return "{$days} hari lalu";

        return $time->format('d M Y');
    }

    /**
     * Kota/negara dari alamat IP login terakhir, dipakai kartu "Aktivitas
     * Akun" di layar Profil. Null (bukan error) kalau IP-nya privat/lokal
     * (127.0.0.1, 192.168.x, dst. - selalu terjadi saat dev lokal, tidak
     * bisa digeolokasi) atau layanan lookup-nya gagal/timeout - fitur ini
     * murni tambahan kosmetik, jadi kegagalannya TIDAK BOLEH sampai
     * menggagalkan seluruh respons Aktivitas Akun.
     */
    private function lookupIpLocation(?string $ip): ?string
    {
        if (! $ip || ! filter_var($ip, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE)) {
            return null;
        }

        try {
            $response = Http::timeout(2)->get("https://ipapi.co/{$ip}/json/");
            if (! $response->successful()) return null;

            $data = $response->json();
            if (! is_array($data) || isset($data['error'])) return null;

            $city = $data['city'] ?? null;
            $country = $data['country_name'] ?? null;
            if ($city && $country) return "{$city}, {$country}";
            return $country ?? $city;
        } catch (\Throwable $e) {
            return null;
        }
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

        $user->update([
            'password' => Hash::make($request->new_password),
            'password_changed_at' => now(),
        ]);

        // Ganti password harus mengakhiri sesi di perangkat LAIN - kalau
        // password diganti justru karena curiga akunnya diakses orang lain,
        // token yang sudah terlanjur dipegang penyusup tidak boleh tetap
        // hidup. Sesi yang sedang dipakai sekarang sengaja dipertahankan
        // supaya pengguna tidak ikut ter-logout dari perangkatnya sendiri
        // (alur ini beda dari reset via OTP, yang mencabut SEMUA token
        // karena pemiliknya memang belum tentu sedang login).
        // currentAccessToken() TIDAK selalu berupa PersonalAccessToken: pada
        // autentikasi sesi first-party (dan pada actingAs() di test) Sanctum
        // mengembalikan TransientToken yang tidak punya kolom id sama sekali.
        // Tanpa pemeriksaan tipe ini, mengakses ->id di sana melempar error.
        $currentToken = $user->currentAccessToken();
        $currentTokenId = $currentToken instanceof PersonalAccessToken
            ? $currentToken->id
            : null;

        $user->tokens()
            ->when($currentTokenId, fn ($query) => $query->where('id', '!=', $currentTokenId))
            ->delete();

        return response()->json([
            'message' => 'Password berhasil diperbarui.',
        ]);
    }
}
