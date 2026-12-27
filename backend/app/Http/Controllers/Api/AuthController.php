<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\PasswordOtpMail;
use App\Mail\VerifyEmailMail;
use App\Models\ActivityLog;
use App\Models\LoginAttempt;
use App\Support\PasswordHasher;
use App\Support\PasswordRules;
use App\Models\LoginLog;
use App\Models\SecurityPolicy;
use App\Models\User;
use App\Services\ActivityLogService;
use App\Services\GoogleIdTokenVerifier;
use App\Services\LoginActivityLocationService;
use App\Services\LoginAnomalyService;
use App\Services\MfaService;
use App\Services\PasskeyService;
use App\Models\UploadEndpointSetting;
use App\Support\PhotoUpload;
use Carbon\Carbon;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;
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

    // Percobaan login salah yang diizinkan per akun sebelum dikunci, dan
    // lama penguncian, SEBELUMNYA konstanta tetap di sini
    // (MAX_LOGIN_ATTEMPTS_PER_ACCOUNT=10/LOGIN_LOCK_SECONDS=900) - sekarang
    // dibaca dinamis dari SecurityPolicy::current() (lihat login()) supaya
    // superadmin bisa mengubahnya lewat tab "Kebijakan Keamanan" tanpa
    // deploy ulang. Default model SecurityPolicy SAMA PERSIS dengan nilai
    // lama ini, jadi perilaku tidak berubah sampai kebijakannya benar-benar
    // diedit.

    /**
     * Berapa OTP yang boleh diminta untuk satu email dalam satu jam. Setelah
     * jatah ini habis, waktu tunggu dihitung dari request tertua di jendela
     * tersebut dan dikirim ke aplikasi untuk ditampilkan sebagai countdown.
     */
    const MAX_OTP_REQUESTS_PER_EMAIL = 3;

    const OTP_REQUEST_COOLDOWN_MINUTES = 60;

    /** Link verifikasi email yang boleh dikirim ulang ke satu akun per jam. */
    const MAX_VERIFICATION_EMAILS_PER_HOUR = 5;

    public function __construct(
        private readonly GoogleIdTokenVerifier $googleIdTokens,
        private readonly LoginActivityLocationService $loginActivityLocations,
        private readonly LoginAnomalyService $loginAnomaly,
        private readonly PasskeyService $passkeys,
        private readonly MfaService $mfa,
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'user_name' => 'required|string|max:255|unique:users',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => PasswordRules::rules(confirmed: true),
        ], [
            'password.regex' => PasswordRules::FORMAT_MESSAGE,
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

        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_REGISTER,
            'Akun dibuat menggunakan email '.$user->email,
            $request,
        );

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
        // cemtrack.id, bukan untuk <IP-SERVER-LAMA>; link HTTPS ke IP akan
        // selalu ditolak browser dengan ERR_CERT_COMMON_NAME_INVALID.
        $verifyUrl = rtrim((string) config('app.email_verification_url'), '/')
            .'/verify-email/'.rawurlencode($token);

        Mail::to($user->email)->send(new VerifyEmailMail($verifyUrl, $user->name));
    }

    /**
     * Membaca token email/reset yang dibuat dengan Crypt::encrypt(array).
     *
     * Crypt::decrypt() bawaan otomatis memanggil unserialize() tanpa batasan
     * kelas. Payload sudah terautentikasi (MAC) sehingga tidak bisa dipalsukan
     * tanpa APP_KEY, tetapi di sini deserialisasi dibatasi TANPA objek
     * (CWE-502), dan hasilnya wajib berupa array {user_id, expires}. Nilai
     * terenkripsi lain dari aplikasi (mis. cookie milik penyerang sendiri)
     * yang dikirim sebagai token ditolak sebagai token tidak valid, bukan
     * memicu error 500 (CWE-20/CWE-476).
     *
     * @return array{user_id: int, expires: int}
     *
     * @throws \Illuminate\Contracts\Encryption\DecryptException
     */
    private function decodeSignedToken(string $token): array
    {
        $raw = Crypt::decrypt($token, false);
        $data = is_string($raw) ? @unserialize($raw, ['allowed_classes' => false]) : null;

        if (! is_array($data)
            || ! isset($data['user_id'], $data['expires'])
            || ! is_numeric($data['user_id'])
            || ! is_numeric($data['expires'])) {
            throw new \Illuminate\Contracts\Encryption\DecryptException('Token tidak valid.');
        }

        return ['user_id' => (int) $data['user_id'], 'expires' => (int) $data['expires']];
    }

    /**
     * Dibuka lewat link di email verifikasi (web, bukan API) - menandai
     * email pengguna terverifikasi lalu menampilkan halaman konfirmasi
     * yang mengarahkan mereka kembali ke aplikasi untuk login.
     */
    public function verifyEmail(Request $request, $token)
    {
        try {
            $data = $this->decodeSignedToken($token);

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
            'email' => 'bail|required|string|email|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Jawaban SAMA untuk email yang tidak terdaftar, akun Google, akun yang
        // sudah terverifikasi, dan yang benar-benar dikirimi link. Endpoint ini
        // tidak boleh jadi alat memetakan siapa yang punya akun (CWE-204).
        $neutralResponse = response()->json([
            'message' => 'Jika email ini terdaftar dan belum diverifikasi, link baru sudah kami kirim. Kalau sudah diverifikasi, silakan login.',
        ]);

        $user = User::where('email', $request->string('email')->toString())->first();

        if (! $user || ! $user->password || $user->email_verified_at) {
            return $neutralResponse;
        }

        // Batas per alamat: berganti IP tidak bisa membanjiri satu kotak surat.
        if (RateLimiter::hit('resend-verification:'.$user->id, 3600) > self::MAX_VERIFICATION_EMAILS_PER_HOUR) {
            return $neutralResponse;
        }

        try {
            $this->sendVerificationEmail($user);
        } catch (\Throwable $e) {
            // Kegagalan SMTP dicatat, tidak dijawabkan: status yang berbeda
            // hanya akan muncul untuk email yang memang terdaftar.
            Log::error('Failed to send verification email on resend', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);
        }

        return $neutralResponse;
    }

    public function login(Request $request)
    {
        // Endpoint publik: klien jahat bisa mengirim array/objek JSON di field yang
        // seharusnya string, dan `$request->string()` di bawah melempar "Array to
        // string conversion" (500). Ditemukan oleh fuzz testing (tests/Fuzz).
        foreach (['auth_type', 'email', 'password', 'id_token'] as $field) {
            if (is_array($request->input($field))) {
                return response()->json(['message' => 'Format data tidak valid.'], 422);
            }
        }

        $authType = $request->input('auth_type', 'normal');

        // Google Identity Services mode redirect tidak boleh mengirim ID
        // token kembali melalui URL. Endpoint googleRedirect() menyimpan
        // respons login pada cache selama dua menit, lalu aplikasi web hanya
        // mengirim kode acak satu-kali-pakai ini ke endpoint login biasa.
        // Dengan begitu AuthBloc tetap memakai alur login yang sama tanpa
        // membocorkan kredensial Google ke history/referrer browser.
        $redirectCode = $request->string('id_token')->toString();
        if ($authType === 'google' && Str::startsWith($redirectCode, 'redirect.')) {
            $redirectResult = Cache::pull(
                'google-login-redirect:'.Str::after($redirectCode, 'redirect.'),
            );

            if (! is_array($redirectResult)
                || ! isset($redirectResult['status'], $redirectResult['body'])) {
                return response()->json([
                    'message' => 'Sesi login Google sudah tidak berlaku. Silakan coba lagi.',
                ], 401);
            }

            return response()->json(
                $redirectResult['body'],
                (int) $redirectResult['status'],
            );
        }

        if (! in_array($authType, ['normal', 'google'], true)) {
            return response()->json([
                'message' => 'Tipe autentikasi tidak didukung.',
            ], 422);
        }

        if ($authType === 'normal') {
            $validator = Validator::make($request->all(), [
                'email' => 'required|string|email|max:255',
                'password' => 'required|string|max:255',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            // Pembatas PER AKUN (selain throttle per-IP di route): penyerang dengan
            // banyak IP tetap tidak bisa menebak password satu akun (CWE-307).
            // Email tidak terdaftar dihitung sama, jadi tidak membocorkan mana
            // email yang ada.
            $accountKey = 'login-account:'.hash('sha256', Str::lower($request->string('email')->toString()));
            $policy = SecurityPolicy::current();
            $maxAttempts = $policy->max_login_attempts;
            $lockSeconds = $policy->login_lockout_minutes * 60;

            if (RateLimiter::tooManyAttempts($accountKey, $maxAttempts)) {
                $seconds = RateLimiter::availableIn($accountKey);

                LoginAttempt::create([
                    'email' => $request->string('email')->toString(),
                    // Tanpa user_id, percobaan ke akun superadmin lolos dari
                    // penyaringan peran di layar keamanan admin biasa.
                    'user_id' => User::where('email', $request->string('email')->toString())->value('id'),
                    'ip_address' => $request->ip(),
                    'user_agent' => $request->userAgent(),
                    'successful' => false,
                    'reason' => 'account_locked',
                ]);

                return response()->json([
                    'message' => 'Terlalu banyak percobaan login untuk akun ini. Coba lagi dalam '.max(1, (int) ceil($seconds / 60)).' menit.',
                    'retry_after' => $seconds,
                ], 429)->header('Retry-After', (string) $seconds);
            }

            $user = User::where('email', $request->email)
                ->where('is_active', 1)
                ->first();

            // Email tak dikenal (atau akun Google) tetap menjalani satu kali
            // hashing, supaya lama jawabannya tidak membedakan mana email
            // yang terdaftar (CWE-208).
            $passwordMatches = $user?->password
                ? PasswordHasher::check($request->password, $user->password)
                : PasswordHasher::burn($request->password);

            if (! $user || ! $passwordMatches) {
                RateLimiter::hit($accountKey, $lockSeconds);

                LoginAttempt::create([
                    'email' => $request->string('email')->toString(),
                    'user_id' => $user?->id,
                    'ip_address' => $request->ip(),
                    'user_agent' => $request->userAgent(),
                    'successful' => false,
                    'reason' => 'wrong_password',
                ]);

                return response()->json([
                    'message' => 'Email atau password salah',
                ], 401);
            }

            RateLimiter::clear($accountKey);

            // Upgrade bertahap: hash lama (mis. bcrypt, dari sebelum
            // HASH_DRIVER diganti ke argon2id) ditulis ulang pakai driver
            // AKTIF begitu pemiliknya berhasil login - tanpa memaksa semua
            // pengguna reset password sekaligus. Cast 'hashed' pada kolom
            // ini (lihat User::casts()) otomatis meng-hash ulang nilai
            // plaintext yang di-assign di sini.
            if (Hash::needsRehash($user->password)) {
                $user->password = $request->password;
                $user->save();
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

        // Faktor kedua hanya berlaku bagi akun yang memilihnya (mfa_method).
        try {
            $challenge = $this->mfa->loginChallenge($user);
        } catch (\RuntimeException) {
            return response()->json([
                'message' => 'Kode verifikasi tidak dapat dikirim ke email Anda. Silakan coba lagi.',
            ], 503);
        }

        if ($challenge !== null) {
            return response()->json($challenge, 202);
        }

        return $this->completeLogin($user, $request);
    }

    /**
     * Callback Google Identity Services untuk browser web.
     *
     * Mode redirect dipilih alih-alih popup/FedCM supaya Chrome mobile,
     * Safari iOS, Edge, dan Firefox tidak bergantung pada status focus
     * dokumen saat Google menutup dialog akun. CSRF token mengikuti pola
     * double-submit cookie yang diwajibkan GIS.
     */
    public function googleRedirect(Request $request)
    {
        $csrfToken = $request->input('g_csrf_token');
        $csrfCookie = $request->cookie('g_csrf_token');

        if (! is_string($csrfToken)
            || ! is_string($csrfCookie)
            || ! hash_equals($csrfCookie, $csrfToken)) {
            return response()->json([
                'message' => 'Permintaan login Google tidak valid.',
            ], 400);
        }

        $request->merge([
            'auth_type' => 'google',
            'id_token' => $request->input('credential'),
        ]);

        $response = $this->login($request);
        $code = Str::random(64);

        // Kode sengaja pendek umur dan Cache::pull() di login() menjamin
        // kode tidak dapat dipakai ulang. Status 202 (MFA/passkey) juga
        // dipertahankan agar aplikasi meneruskan verifikasi faktor kedua.
        Cache::put('google-login-redirect:'.$code, [
            'status' => $response->getStatusCode(),
            'body' => $response->getData(true),
        ], now()->addMinutes(2));

        return redirect()->to(
            'https://cemtrack.id/login?google_redirect_code='.rawurlencode($code),
        );
    }

    /**
     * Satu-satunya jalur penerbitan token setelah seluruh faktor login lolos.
     * Dipakai login biasa dan endpoint verifikasi passkey, agar audit login
     * selalu tercatat hanya setelah autentikasi lengkap.
     */
    public function completeLogin(User $user, Request $request, ?string $method = null)
    {
        // Saat maintenance hanya admin yang boleh punya sesi. Dihentikan di sini,
        // sebelum token dan catatan login dibuat, untuk SEMUA jalur login
        // (password, Google, passkey, MFA).
        if (\App\Models\MaintenanceSetting::isActive()
            && ! in_array($user->role, ['admin', 'superadmin'], true)) {
            return \App\Models\MaintenanceSetting::blockedResponse();
        }

        $newToken = $user->createToken('auth_token');
        $token = $newToken->plainTextToken;

        // Dihitung SEBELUM baris login ini sendiri ditulis, supaya
        // dibandingkan murni dengan riwayat login SEBELUMNYA, bukan dirinya
        // sendiri.
        $anomaly = $this->loginAnomaly->evaluate($user, $request->ip());

        LoginLog::create([
            'user_id' => $user->id,
            'ip_address' => $request->ip(),
            'location' => $this->loginActivityLocations->initialLocation($request->ip()),
            'user_agent' => $request->userAgent(),
            // id token Sanctum yang baru saja diterbitkan - dipakai tab
            // "Sesi Aktif" (AdminSecurityController::sessions()) untuk tahu
            // baris login mana yang sesinya MASIH hidup (tokennya belum
            // dicabut/kedaluwarsa) vs yang sudah berakhir.
            'token_id' => $newToken->accessToken->id,
            'logged_in_at' => Carbon::now(),
            'is_unusual' => $anomaly['is_unusual'],
            'risk_level' => $anomaly['risk_level'],
        ]);

        LoginAttempt::create([
            'email' => $user->email,
            'user_id' => $user->id,
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent(),
            'successful' => true,
        ]);

        // $method ditentukan pemanggil kalau jalur login-nya tidak bisa
        // ditebak dari kolom provider (mis. PasskeyController - akun
        // passkey tetap punya provider=null/google tergantung cara dia
        // dibuat, jadi tidak bisa dibedakan dari login password biasa).
        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_LOGIN,
            'Masuk menggunakan '.($method ?? ($user->provider === 'google' ? 'akun Google' : 'email & password')).' ('.$user->email.')',
            $request,
            metadata: ['method' => $method ?? ($user->provider === 'google' ? 'Google' : 'Email & Password')],
        );

        $policy = SecurityPolicy::current();

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user,
            // Penanda saja (TIDAK memblokir login) - admin/superadmin tanpa
            // 2FA tetap bisa masuk meski kebijakan mewajibkannya, supaya
            // tidak terkunci dari satu-satunya jalan untuk menyiapkan 2FA
            // itu sendiri. Frontend boleh memakai ini untuk menampilkan
            // pengingat, bukan untuk menolak akses.
            'mfa_setup_required' => $policy->require_2fa_for_admin
                && in_array($user->role, ['admin', 'superadmin'], true)
                && ! $user->mfa_method,
        ]);
    }

    public function logout(Request $request)
    {
        $user = $request->user();

        $this->activityLogs->record($user, ActivityLog::TYPE_LOGOUT, 'Keluar dari sistem', $request);

        // currentAccessToken() bisa null (mis. autentikasi berbasis sesi):
        // memanggil delete() pada null menyebabkan 500 (CWE-476).
        $user->currentAccessToken()?->delete();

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
            'email' => 'required|email|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $now = Carbon::now();
        $expiresAt = $now->copy()->addMinutes(self::PASSWORD_OTP_TTL_MINUTES);
        $user = User::where('email', $request->email)->first();

        if (! $user) {
            // Jatah per email berlaku juga untuk email yang tidak terdaftar.
            // Kalau hanya email terdaftar yang pernah dijawab 429, tiga
            // permintaan cukup untuk membedakan keduanya (CWE-204).
            return $this->unknownEmailOtpResponse($request->string('email')->toString(), $now, $expiresAt);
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

            return $this->otpLimitResponse($retryAt, $retryAfterSeconds);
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

    private function otpLimitResponse(Carbon $retryAt, int $retryAfterSeconds)
    {
        return response()->json([
            'message' => 'Batas 3 permintaan OTP telah tercapai. Silakan coba lagi setelah waktu tunggu berakhir.',
            'code' => 'otp_request_limit_reached',
            'retry_at' => $retryAt->toIso8601String(),
            'retry_after_seconds' => $retryAfterSeconds,
            'request_limit' => self::MAX_OTP_REQUESTS_PER_EMAIL,
        ], 429);
    }

    /** Jawaban forgotPassword() untuk email tanpa akun: sama persis, tanpa kirim apa pun. */
    private function unknownEmailOtpResponse(string $email, Carbon $now, Carbon $expiresAt)
    {
        $key = 'otp-request-unknown:'.hash('sha256', Str::lower($email));
        $count = RateLimiter::hit($key, self::OTP_REQUEST_COOLDOWN_MINUTES * 60);

        if ($count > self::MAX_OTP_REQUESTS_PER_EMAIL) {
            $seconds = RateLimiter::availableIn($key);

            return $this->otpLimitResponse($now->copy()->addSeconds($seconds), $seconds);
        }

        return response()->json($this->otpRequestResponse(
            $now,
            $expiresAt,
            self::MAX_OTP_REQUESTS_PER_EMAIL - $count,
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
            'email' => 'required|email|max:255',
            'otp' => 'required|string|max:12',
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
        //
        // Jatah diambil SEBELUM kodenya dicek, dalam satu UPDATE bersyarat.
        // Kalau dicek dulu baru dinaikkan, puluhan tebakan yang datang
        // bersamaan sama-sama membaca angka lama dan semuanya lolos (CWE-362).
        $reserved = DB::table('password_otps')
            ->where('id', $record->id)
            ->where('attempts', '<', self::MAX_OTP_VERIFY_ATTEMPTS)
            ->increment('attempts', 1, ['updated_at' => Carbon::now()]);

        if ($reserved === 0) {
            return response()->json([
                'message' => 'Terlalu banyak percobaan OTP. Silakan minta OTP baru.',
            ], 429);
        }

        if (! Hash::check($request->otp, $record->otp_hash)) {
            return response()->json(['message' => 'OTP salah.'], 422);
        }

        $verifiedAt = Carbon::now();
        $resetToken = Str::random(64);

        DB::table('password_otps')->where('id', $record->id)->update([
            'verified' => true,
            'verified_at' => $verifiedAt,
            'reset_token_hash' => hash('sha256', $resetToken),
            'updated_at' => $verifiedAt,
        ]);

        return response()->json([
            'message' => 'OTP terverifikasi. Anda dapat mengganti password sekarang.',
            // Hanya perangkat yang memasukkan OTP yang memegang token ini, dan
            // resetPasswordWithOtp() mewajibkannya. Email saja tidak cukup.
            'reset_token' => $resetToken,
            'reset_grant_expires_in_minutes' => self::PASSWORD_RESET_GRANT_TTL_MINUTES,
        ]);
    }

    public function resetPasswordWithOtp(Request $request)
    {
        // exists:users,email dilepas (email enumeration - lihat catatan di
        // forgotPassword()). Email tanpa OTP terverifikasi akan gagal di
        // pencarian record di bawah dan dijawab pesan generik yang sama.
        $validator = Validator::make($request->all(), [
            'email' => 'required|email|max:255',
            'reset_token' => 'required|string|size:64',
            'password' => PasswordRules::rules(),
        ], [
            'reset_token.*' => 'Sesi reset tidak valid. Verifikasi ulang kode OTP Anda.',
            'password.regex' => PasswordRules::FORMAT_MESSAGE,
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $resetUser = DB::transaction(function () use ($request) {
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

            if (! $record
                || ! is_string($record->reset_token_hash)
                || ! hash_equals($record->reset_token_hash, hash('sha256', $request->string('reset_token')->toString()))) {
                return null;
            }

            $user = User::where('email', $request->email)
                ->lockForUpdate()
                ->first();

            if (! $user) {
                return null;
            }

            $user->password = Hash::make($request->password);
            $user->password_changed_at = Carbon::now();

            if (! $user->email_verified_at) {
                $user->email_verified_at = Carbon::now();
            }

            $user->save();

            DB::table('password_otps')
                ->where('id', $record->id)
                ->where('used', false)
                ->update([
                    'used' => true,
                    'reset_token_hash' => null,
                    'updated_at' => Carbon::now(),
                ]);

            // Password reset harus mengakhiri seluruh sesi lama agar token
            // yang mungkin sudah dicuri tidak tetap dapat digunakan.
            $user->tokens()->delete();

            return $user;
        }, 3);

        if (! $resetUser) {
            return response()->json([
                'message' => 'OTP tidak valid, sudah digunakan, atau sudah kadaluarsa.',
            ], 422);
        }

        $this->activityLogs->record(
            $resetUser,
            ActivityLog::TYPE_PASSWORD_CHANGE,
            'Password diatur ulang lewat kode OTP email',
            $request,
        );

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
            'token' => 'required|string|max:2048',
            'password' => PasswordRules::rules(confirmed: true),
        ], [
            'password.regex' => PasswordRules::FORMAT_MESSAGE,
        ]);

        if ($validator->fails()) {
            return back()->withErrors($validator)->withInput();
        }

        try {
            $data = $this->decodeSignedToken($request->token);

            // Cek kadaluarsa manual (tambahan selain signed route)
            if (Carbon::now()->timestamp > $data['expires']) {
                return back()->withErrors(['token' => 'Link reset password sudah kadaluarsa.']);
            }

            $user = User::find($data['user_id']);
            if (! $user) {
                return back()->withErrors(['token' => 'User tidak ditemukan.']);
            }

            // Satu link untuk satu kali ganti password. Token terenkripsi tidak
            // punya baris di database, jadi pemakaiannya dicatat di cache
            // sampai masa berlakunya habis (CWE-294).
            $usedKey = 'password-reset-used:'.hash('sha256', $request->token);
            if (! Cache::add($usedKey, 1, Carbon::createFromTimestamp($data['expires']))) {
                return back()->withErrors(['token' => 'Link reset password sudah digunakan.']);
            }

            $user->update([
                'password' => Hash::make($request->password),
                'password_changed_at' => Carbon::now(),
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

            $this->activityLogs->record(
                $user,
                ActivityLog::TYPE_PASSWORD_CHANGE,
                'Password diatur ulang lewat link email',
                $request,
            );

            return back()->with('status', 'Password berhasil diperbarui! Silakan login kembali melalui aplikasi.');

        } catch (\Exception $e) {
            return back()->withErrors(['token' => 'Link reset tidak valid.']);
        }
    }

    public function changeProfile(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'photo' => PhotoUpload::rulesForEndpoint(UploadEndpointSetting::KEY_PROFILE_PHOTO),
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

        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_PROFILE_UPDATE,
            'Memperbarui data profil akun',
            $request,
        );

        return response()->json([
            'message' => 'user updated successfully.',
            'data' => $user->fresh(),
        ]);
    }

    /**
     * Riwayat login (multi-baris, dipaginasi) milik pengguna yang sedang
     * login sendiri - versi self-service dari AdminController::
     * userLoginLogs() (yang cuma bisa dipakai admin untuk melihat riwayat
     * user lain). Dipakai tabel "Aktivitas Akun" di layar Profil.
     */
    public function myLoginLogs(Request $request)
    {
        $user = $request->user();
        $perPage = Pagination::perPage($request);

        $paginated = LoginLog::where('user_id', $user->id)
            ->orderByDesc('logged_in_at')
            ->paginate($perPage);

        // Cache lookup lokasi per alamat IP UNIK dalam satu request - riwayat
        // login satu pengguna biasanya berulang dari jaringan yang sama
        // (rumah/kantor), jadi ini biasanya cuma memanggil ipapi.co sekali,
        // bukan sekali per baris (yang bisa bikin request ini lambat kalau
        // per_page besar, karena lookup lokasi IP memiliki timeout 2 detik
        // per panggilan).
        $locationCache = [];

        $data = collect($paginated->items())->values()->map(function ($log, $index) use (&$locationCache, $paginated) {
            $ip = $log->ip_address;
            if ($ip !== null && !array_key_exists($ip, $locationCache)) {
                $locationCache[$ip] = $this->locationForLoginLog($log);
            }

            return [
                'id' => $log->id,
                'ip_address' => $ip,
                'user_agent' => $log->user_agent,
                'logged_in_at' => $log->logged_in_at,
                'location' => $ip !== null ? $locationCache[$ip] : $log->location,
                // Cuma baris PALING BARU (index 0 di halaman pertama) yang
                // benar-benar berarti "sesi ini masih aktif sekarang" - lihat
                // penjelasan yang sama di myLoginLog().
                'is_current_session' => $index === 0 && $paginated->currentPage() === 1,
            ];
        });

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }

    /** Resolve once, then persist it so subsequent user/admin reads agree. */
    private function locationForLoginLog(LoginLog $log): ?string
    {
        if ($log->location !== null) {
            return $log->location;
        }

        $location = $this->loginActivityLocations->resolve($log->ip_address);
        if ($location !== null) {
            $log->forceFill(['location' => $location])->save();
        }

        return $location;
    }

    /**
     * Ubah password untuk user yang sedang login (butuh password lama),
     * berbeda dari resetPasswordWithOtp() yang dipakai untuk alur lupa
     * password (tanpa login, berbasis OTP).
     */
    public function updatePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'current_password' => 'required|string|max:255',
            'new_password' => PasswordRules::rules(confirmed: true),
        ], [
            'new_password.regex' => 'Password baru harus memiliki huruf besar, huruf kecil, dan angka atau simbol.',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = $request->user();

        if (! PasswordHasher::check($request->current_password, $user->password)) {
            return response()->json([
                'message' => 'Password lama salah.',
            ], 422);
        }

        if (PasswordHasher::check($request->new_password, $user->password)) {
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

        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_PASSWORD_CHANGE,
            'Password akun berhasil diperbarui',
            $request,
        );

        return response()->json([
            'message' => 'Password berhasil diperbarui.',
        ]);
    }
}
