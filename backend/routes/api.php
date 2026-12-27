<?php

use App\Http\Controllers\Api\AboutController;
use App\Http\Controllers\Api\AmbientWeatherController;
use App\Http\Controllers\Api\ActivityLogController;
use App\Http\Controllers\Api\AdminBugReportController;
use App\Http\Controllers\Api\AdminBackupController;
use App\Http\Controllers\Api\AdminMaintenanceController;
use App\Http\Controllers\Api\AdminUploadSettingsController;
use App\Http\Controllers\Api\AdminSecurityController;
use App\Http\Controllers\Api\AdminVehicleController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BugReportController;
use App\Http\Controllers\Api\ChemTrackingController;
use App\Http\Controllers\Api\EcoTipController;
use App\Http\Controllers\Api\EmissionInsightController;
use App\Http\Controllers\Api\PrivacyPolicyController;
use App\Http\Controllers\Api\GeocodingController;
use App\Http\Controllers\Api\MediaController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PredictionController;
use App\Http\Controllers\Api\MaintenanceController;
use App\Http\Controllers\Api\MfaController;
use App\Http\Controllers\Api\PasskeyController;
use App\Http\Controllers\Api\QuestionController;
use App\Http\Controllers\Api\SecurityAlertController;
use App\Http\Controllers\Api\SessionController;
use App\Http\Controllers\Api\VehicleController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Publik (foto profil/kendaraan dimuat sebagai <img>), tapi tetap dibatasi per IP
// supaya tidak bisa dipakai menyedot file atau menghabiskan I/O disk (CWE-770).
Route::get('/media/{directory}/{filename}', [MediaController::class, 'show'])
    ->whereIn('directory', ['users', 'vehicles', 'branding', 'bug-reports'])
    ->where('filename', '[A-Za-z0-9_-]+\.(?i:jpg|jpeg|png|webp)')
    ->middleware('throttle:300,1,media');

// Status maintenance (publik, hanya-baca): dipoll layar maintenance. Isinya
// minimal dan dibatasi per IP.
Route::get('/maintenance/status', [MaintenanceController::class, 'status'])
    ->middleware('throttle:120,1,maintenance-status');

// Shared weather for login, registration, and maintenance; server caches upstream data.
Route::get('/ambient-weather', [AmbientWeatherController::class, 'show'])
    ->middleware('throttle:12,1,ambient-weather');

// Unduhan APK: nginx merutekan /storage/downloads/cemtrack.apk ke sini supaya
// bisa diblokir saat maintenance (lihat MaintenanceController::apk()).
Route::get('/downloads/cemtrack.apk', [MaintenanceController::class, 'apk'])
    ->middleware('throttle:30,1,apk-download');

// Publik di level middleware (tanpa auth:sanctum) supaya bisa dibuka lewat
// navigasi browser langsung (tab baru dari tombol unduh), tapi TETAP
// terproteksi - lihat AdminBackupController::downloadToken()/
// downloadWithToken(): hanya menerima token sekali-pakai berumur 2 menit
// yang sebelumnya digenerate lewat endpoint admin terautentikasi.
Route::get('/backups/{id}/download', [AdminBackupController::class, 'downloadWithToken'])
    ->whereNumber('id')
    ->middleware('throttle:20,1,backup-download-token');

// Public routes - throttle per IP (trustProxies sudah dikonfigurasi di
// bootstrap/app.php supaya $request->ip() terbaca IP klien asli, bukan
// loopback nginx, jadi limit ini beneran per-pengguna bukan digabung satu
// bucket). Batasnya sengaja longgar (masih cukup buat typo password/OTP
// wajar) - cuma buat cegah brute force otomatis, bukan menghalangi user asli.
//
// Argumen ketiga ('login', 'forgot-password', dst) adalah PREFIKS kunci
// pembatas, dan wajib ada. Untuk permintaan tanpa login, Laravel menyusun
// kunci throttle dari sha1(domain|IP) saja - tanpa komponen route (lihat
// ThrottleRequests::resolveRequestSignature()). Tanpa prefiks, keenam route
// di bawah jatuh ke satu penghitung yang sama, sehingga 3x salah password
// langsung menghabiskan jatah /forgot-password (batasnya cuma 3) dan tombol
// "Lupa password" mati persis di saat pengguna paling membutuhkannya.
Route::post('/register', [AuthController::class, 'register'])
    ->middleware('throttle:5,1,register');
Route::post('/login', [AuthController::class, 'login'])
    ->middleware('throttle:5,1,login');
// Callback server-side dari Google Identity Services redirect. Tidak memakai
// popup sehingga tetap berfungsi pada browser mobile yang membatasi focus.
Route::post('/google/redirect', [AuthController::class, 'googleRedirect'])
    ->middleware('throttle:10,1,google-redirect');
Route::post('/passkeys/login/options', [PasskeyController::class, 'assertionOptions'])
    ->middleware('throttle:10,1,passkey-login');
Route::post('/passkeys/login/verify', [PasskeyController::class, 'verifyAssertion'])
    ->middleware('throttle:10,1,passkey-login');
Route::post('/mfa/email/resend', [MfaController::class, 'resendLoginCode'])
    ->middleware('throttle:10,1,mfa-email-resend');
Route::post('/mfa/email/verify', [MfaController::class, 'verifyLoginCode'])
    ->middleware('throttle:10,1,mfa-email-verify');
Route::post('/mfa/totp/verify', [MfaController::class, 'verifyLoginTotp'])
    ->middleware('throttle:10,1,mfa-totp-verify');
Route::post('/mfa/recovery/verify', [MfaController::class, 'verifyRecoveryCode'])
    ->middleware('throttle:10,1,mfa-recovery-verify');
Route::post('/resend-verification', [AuthController::class, 'resendVerification'])
    ->middleware('throttle:3,1,resend-verification');
Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])
    // Per-email dibatasi tepat 3 kali/jam oleh AuthController agar API dapat
    // mengirim retry_at yang sama dengan countdown UI. Batas per-IP ini
    // tetap menjadi lapisan tambahan untuk menahan spam lintas email.
    ->middleware('throttle:10,60,forgot-password');
Route::post('/verify-otp', [AuthController::class, 'verifyOtp'])
    ->middleware('throttle:10,1,verify-otp');
Route::post('/reset-password-otp', [AuthController::class, 'resetPasswordWithOtp'])
    ->middleware('throttle:5,1,reset-password-otp');

// Protected routes
//
// Seluruh grup diberi throttle dasar per-PENGGUNA (bukan per-IP: untuk
// request terautentikasi Laravel menyusun kunci dari ID user). Batas 120/menit
// jauh di atas pemakaian normal aplikasi - tujuannya menahan token yang bocor
// dipakai untuk menyedot/menggilas data, bukan membatasi pemakaian wajar.
// Endpoint yang mahal atau sensitif diperketat lagi satu per satu di bawah.
Route::middleware(['auth:sanctum', 'throttle:120,1,api'])->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', function (Request $request) {
        return $request->user();
    });
    // Penanda sesi masih aktif selama pengukuran emisi berjalan - lihat
    // SessionController::heartbeat(). Batasnya longgar karena klien
    // memanggilnya berkala, tapi tetap ada supaya tidak bisa dipakai
    // sebagai endpoint spam gratis.
    Route::post('/session/heartbeat', [SessionController::class, 'heartbeat'])
        ->middleware('throttle:60,1,heartbeat');
    // Upload foto profil - dibatasi lebih ketat karena setiap request
    // menulis file ke disk server.
    Route::post('/user', [AuthController::class, 'changeProfile'])
        ->middleware('throttle:20,1,change-profile');
    // Menebak password lama lewat endpoint ini harus semahal mungkin:
    // pemegang token curian yang berhasil menebaknya bisa memakai password
    // itu di perangkat lain, bukan cuma di sesi yang sudah dibajak.
    Route::post('/update-password', [AuthController::class, 'updatePassword'])
        ->middleware('throttle:5,1,update-password');
    Route::get('/login-logs/me/history', [AuthController::class, 'myLoginLogs']);
    // "Riwayat Aktivitas" di Pengaturan (Admin & User) - superset dari
    // login-logs di atas (lihat ActivityLogController). store() dibatasi ke
    // jenis aktivitas yang memang hanya diketahui klien (preferensi lokal,
    // ekspor file) - lihat ActivityLog::CLIENT_REPORTABLE_TYPES.
    // Peringatan "login tidak lazim" milik akun sendiri - lihat
    // SecurityAlertController. Beda dari /admin/security/* yang
    // admin-only dan melihat SEMUA pengguna.
    Route::get('/security/login-alert', [SecurityAlertController::class, 'pending']);
    Route::post('/security/login-alert/{loginLog}/acknowledge', [SecurityAlertController::class, 'acknowledge'])
        ->middleware('throttle:10,1,security-alert');

    Route::get('/activity-logs/me', [ActivityLogController::class, 'index']);
    Route::post('/activity-logs', [ActivityLogController::class, 'store'])
        ->middleware('throttle:30,1,activity-log-write');
    Route::get('/passkeys', [PasskeyController::class, 'index']);
    Route::post('/passkeys/registration/options', [PasskeyController::class, 'registrationOptions'])
        ->middleware('throttle:5,1,passkey-write');
    Route::post('/passkeys', [PasskeyController::class, 'store'])
        ->middleware('throttle:5,1,passkey-write');
    Route::delete('/passkeys/{passkey}', [PasskeyController::class, 'destroy'])
        ->middleware('throttle:5,1,passkey-write');
    Route::get('/mfa', [MfaController::class, 'show']);
    Route::post('/mfa/recovery/regenerate', [MfaController::class, 'regenerateRecoveryCodes'])
        ->middleware('throttle:3,60,mfa-recovery-regenerate');
    Route::post('/mfa/code', [MfaController::class, 'sendCode'])
        ->middleware('throttle:5,1,mfa-code');
    Route::post('/mfa/method', [MfaController::class, 'update'])
        ->middleware('throttle:10,1,mfa-method');
    Route::post('/mfa/totp/setup', [MfaController::class, 'setupTotp'])
        ->middleware('throttle:5,1,mfa-totp-setup');
    Route::post('/mfa/totp/confirm', [MfaController::class, 'confirmTotp'])
        ->middleware('throttle:5,1,mfa-totp-setup');

    // Menyimpan trip memicu reverse-geocoding ke layanan eksternal
    // (Nominatim) yang punya batas pemakaiannya sendiri - jangan biarkan
    // satu akun menghabiskan kuota IP server.
    Route::post('/chem-track', [ChemTrackingController::class, 'store'])
        ->middleware('throttle:20,1,chem-track-store');
    Route::get('/chem-track/{id}', [ChemTrackingController::class, 'showDetail']);
    Route::get('/trips', [ChemTrackingController::class, 'tripList']);
    Route::get('/vehicle-emission-summary', [ChemTrackingController::class, 'vehicleEmissionSummary']);
    Route::get('/history', [ChemTrackingController::class, 'history']);
    Route::get('/daily-recap', [ChemTrackingController::class, 'dailyRecap']);
    Route::post('/vehicle-history-summary', [ChemTrackingController::class, 'getVehicleHistorySummary']);
    Route::get('/vehicle-history-detail', [ChemTrackingController::class, 'getVehicleHistoryDetail']);
    // GeocodingService (Nominatim/OSM, layanan gratis) mensyaratkan maks
    // 1 request/detik dari seluruh aplikasi - throttle di sini jaga-jaga
    // supaya satu user yang spam endpoint ini tidak bikin IP server
    // ke-ban dari Nominatim (yang juga dipakai ChemTrackingController::
    // store() buat reverse-geocode titik awal/akhir trip).
    // Prefiks 'geocode' dipakai dengan alasan yang sama seperti route publik
    // di atas: untuk pengguna yang sudah login kuncinya cuma ID user, jadi
    // route ber-throttle berikutnya akan ikut memakai penghitung yang sama
    // kalau prefiksnya dibiarkan kosong.
    Route::get('/geocode/reverse', [GeocodingController::class, 'reverse'])
        ->middleware('throttle:20,1,geocode');
    // "Lapor Bug & Saran Fitur" di Pengaturan - menulis file screenshot
    // (opsional) ke disk, jadi dibatasi seperti unggahan lain di grup ini.
    Route::post('/bug-reports', [BugReportController::class, 'store'])
        ->middleware('throttle:10,1,bug-report-write');
    // Tab "Tracking Laporan" - laporan milik pengirim sendiri saja (beda
    // dari /admin/bug-reports yang admin-only dan melihat semua pengguna).
    Route::get('/bug-reports/me', [BugReportController::class, 'myReports']);

    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::post('/notifications/mark-all-read', [NotificationController::class, 'markAllRead']);
    Route::post('/notifications/{id}/read', [NotificationController::class, 'markRead'])->whereNumber('id');

    Route::get('/vehicles', [VehicleController::class, 'index']);
    Route::get('/vehicles/{vehicle}', [VehicleController::class, 'show']);
    // store/edit menerima unggahan foto (tulis file ke disk), jadi
    // dibatasi lebih ketat dari batas dasar grup.
    Route::post('/vehicles', [VehicleController::class, 'store'])
        ->middleware('throttle:20,1,vehicle-write');
    Route::post('/vehicles/{vehicle}', [VehicleController::class, 'edit'])
        ->middleware('throttle:20,1,vehicle-write');
    Route::delete('/vehicles/{id}', [VehicleController::class, 'delete'])
        ->middleware('throttle:20,1,vehicle-write');

    Route::get('/about', [AboutController::class, 'index']);
    Route::get('/emission-insight', [EmissionInsightController::class, 'index']);
    Route::get('/eco-tips', [EcoTipController::class, 'index']);
    Route::get('/privacy-policy', [PrivacyPolicyController::class, 'index']);

    Route::get('/question', [QuestionController::class, 'index']);
    // editQuestion/deleteQuestion sengaja TETAP di path '/question' (bukan
    // dipindah ke prefix /admin) supaya tidak perlu ubah endpoint yang
    // sudah dipanggil frontend (lihat question_remote_data_source.dart) -
    // middleware 'admin' saja yang ditambahkan di sini. Sebelumnya kedua
    // route ini TIDAK dijaga middleware admin sama sekali, jadi user biasa
    // (bukan admin) bisa edit/hapus konten FAQ siapa saja.
    Route::post('/question', [QuestionController::class, 'editQuestion'])
        ->middleware(['admin', 'audit:Mengubah FAQ']);
    Route::delete('/question', [QuestionController::class, 'deleteQuestion'])
        ->middleware(['admin', 'audit:Menghapus FAQ']);
    
    // Admin routes
    Route::middleware('admin')->prefix('admin')->group(function () {
        Route::get('/dashboard', [\App\Http\Controllers\Api\AdminController::class, 'dashboard']);
        Route::get('/dashboard/visits', [\App\Http\Controllers\Api\AdminDashboardVisitsController::class, 'index']);
        Route::get('/users', [\App\Http\Controllers\Api\AdminController::class, 'users']);
        Route::get('/users/search', [\App\Http\Controllers\Api\AdminController::class, 'searchUsers']);
        // Penghapusan akun permanen - penjagaannya ada di
        // AdminController::delete() (superadmin tidak bisa dihapus, admin
        // tidak bisa menghapus dirinya sendiri maupun sesama admin).
        // Dibatasi ketat: operasinya merusak dan tidak bisa dibatalkan.
        Route::delete('/users', [\App\Http\Controllers\Api\AdminController::class, 'delete'])
            ->middleware('throttle:10,1,admin-destructive');
        Route::patch('/users/{id}/status', [\App\Http\Controllers\Api\AdminController::class, 'updateUserStatus']);
        Route::get('/users/{id}/login-logs', [\App\Http\Controllers\Api\AdminController::class, 'userLoginLogs']);
        Route::get('/users/{id}/trips', [\App\Http\Controllers\Api\AdminController::class, 'userTrips']);
        // Dipakai tombol "lihat rute" di tabel "Riwayat Emisi Perjalanan"
        // pada Manajemen User & Manajemen Kendaraan - lihat
        // ChemTrackingController::adminShowDetail() untuk aturan
        // visibilitasnya (sama seperti userTrips di atas).
        Route::get('/chem-track/{id}', [\App\Http\Controllers\Api\ChemTrackingController::class, 'adminShowDetail']);
        // Promosi/demosi role user<->admin - hanya superadmin.
        Route::middleware('superadmin')->patch('/users/{id}/role', [\App\Http\Controllers\Api\AdminController::class, 'updateUserRole']);

        // Route::get('/vehicles', [VehicleController::class, 'adminIndex']);
        // Route::get('/vehicles/{vehicle}', [VehicleController::class, 'adminShow']);
        // Route::put('/vehicles/{vehicle}', [VehicleController::class, 'adminUpdate']);

        Route::get('/vehicles', [AdminVehicleController::class, 'getVehicles']);
        Route::get('/vehicles/{id}', [AdminVehicleController::class, 'getVehicle']);
        Route::get('/vehicles/{id}/trips', [AdminVehicleController::class, 'getVehicleTrips']);
        Route::post('/vehicles/{vehicle}', [AdminVehicleController::class, 'updateVehicle']);
        Route::patch('/vehicles/{id}/status', [AdminVehicleController::class, 'updateVehicleStatus']);
        Route::delete('/vehicles/{id}', [AdminVehicleController::class, 'deleteVehicle']);

        // Laporan AI memanggil layanan prediksi eksternal dan menghitung
        // agregat berat - paling mahal di seluruh API, jadi dibatasi jauh
        // lebih ketat daripada endpoint admin lainnya.
        Route::get('/ai-report/raw', [PredictionController::class, 'getRawPredictionData'])
            ->middleware('throttle:10,1,ai-report');
        Route::get('/ai-report', [PredictionController::class, 'getPredictionData'])
            ->middleware('throttle:10,1,ai-report');

        Route::post('/about', [AboutController::class, 'store'])->middleware('audit:Memperbarui info aplikasi');
        Route::post('/privacy-policy', [PrivacyPolicyController::class, 'store'])->middleware('audit:Memperbarui kebijakan privasi');

        Route::get('/emission-insight', [EmissionInsightController::class, 'adminIndex']);
        Route::post('/emission-insight', [EmissionInsightController::class, 'store'])->middleware('audit:Menambahkan insight emisi');
        Route::put('/emission-insight/{id}', [EmissionInsightController::class, 'update'])->middleware('audit:Mengubah insight emisi');
        Route::delete('/emission-insight/{id}', [EmissionInsightController::class, 'destroy'])->middleware('audit:Menghapus insight emisi');

        Route::get('/eco-tips', [EcoTipController::class, 'adminIndex']);
        Route::post('/eco-tips', [EcoTipController::class, 'store'])->middleware('audit:Menambahkan tips ramah lingkungan');
        Route::put('/eco-tips/{id}', [EcoTipController::class, 'update'])->middleware('audit:Mengubah tips ramah lingkungan');
        Route::delete('/eco-tips/{id}', [EcoTipController::class, 'destroy'])->middleware('audit:Menghapus tips ramah lingkungan');

        Route::post('/question', [QuestionController::class, 'store'])->middleware('audit:Menambahkan FAQ');
        Route::post('/question/edit-position', [QuestionController::class, 'editPosition'])->middleware('audit:Mengubah urutan FAQ');

        // Halaman "Keamanan & Akses". Tab "Pengguna Sistem" sengaja TIDAK
        // punya endpoint sendiri di sini - memakai ulang /admin/users &
        // /admin/users/search di atas (sudah punya role/status/last_login).
        Route::prefix('security')->group(function () {
            Route::get('/stats', [AdminSecurityController::class, 'stats']);
            Route::get('/sessions', [AdminSecurityController::class, 'sessions']);
            Route::delete('/sessions/{loginLogId}', [AdminSecurityController::class, 'revokeSession'])
                ->middleware('throttle:20,1,security-session-revoke');
            Route::get('/login-attempts', [AdminSecurityController::class, 'loginAttempts']);
            Route::get('/policy', [AdminSecurityController::class, 'policy']);
            // Mengubah kebijakan keamanan (panjang password minimum, batas
            // percobaan login, dst) berdampak ke SELURUH akun - dibatasi
            // superadmin saja, sama seperti promosi/demosi role di atas.
            Route::post('/policy', [AdminSecurityController::class, 'updatePolicy'])
                ->middleware(['superadmin', 'throttle:10,1,security-policy-write', 'audit:Mengubah kebijakan keamanan']);
            Route::get('/activity', [AdminSecurityController::class, 'activity']);
        });

        // Halaman "Rekap Laporan Bug & Fitur" (Pengaturan > Data Aplikasi) -
        // baris yang dibaca di sini ditulis lewat POST /bug-reports (lihat
        // BugReportController::store()).
        Route::prefix('bug-reports')->group(function () {
            Route::get('/', [AdminBugReportController::class, 'index']);
            Route::get('/stats', [AdminBugReportController::class, 'stats']);
            Route::get('/export', [AdminBugReportController::class, 'export']);
            Route::patch('/{id}', [AdminBugReportController::class, 'update'])->middleware('audit:Memperbarui laporan pengguna');
        });

        // "Pengaturan Upload File" (Pengaturan > Data Aplikasi) - lihat
        // App\Support\PhotoUpload::rulesForEndpoint().
        Route::prefix('upload-settings')->group(function () {
            Route::get('/', [AdminUploadSettingsController::class, 'index']);
            Route::patch('/{key}', [AdminUploadSettingsController::class, 'update']);
        });

        // Mode maintenance: baca untuk admin, ubah khusus superadmin.
        Route::prefix('maintenance')->group(function () {
            Route::get('/', [AdminMaintenanceController::class, 'show']);
            Route::put('/', [AdminMaintenanceController::class, 'update'])
                ->middleware(['superadmin', 'throttle:10,1,maintenance-write']);
            Route::post('/end', [AdminMaintenanceController::class, 'end'])
                ->middleware(['superadmin', 'throttle:10,1,maintenance-write']);
        });

        // "Backup Data" (Pengaturan > Data Aplikasi) - seluruh isi backup
        // mencakup data semua pengguna, jadi DIBATASI SUPERADMIN SAJA (bukan
        // cuma restore-nya) - lihat App\Services\BackupService.
        Route::prefix('backups')->middleware('superadmin')->group(function () {
            Route::get('/', [AdminBackupController::class, 'index']);
            Route::post('/', [AdminBackupController::class, 'store'])
                ->middleware('throttle:5,1,backup-create');
            Route::get('/{id}/download', [AdminBackupController::class, 'download'])
                ->middleware('throttle:10,1,backup-download');
            Route::post('/{id}/download/token', [AdminBackupController::class, 'downloadToken'])
                ->middleware('throttle:10,1,backup-download');
            Route::delete('/{id}', [AdminBackupController::class, 'destroy'])
                ->middleware('throttle:10,1,admin-destructive');
            Route::post('/{id}/restore/prepare', [AdminBackupController::class, 'prepareRestore'])
                ->middleware('throttle:5,1,backup-restore');
            Route::post('/{id}/restore', [AdminBackupController::class, 'restore'])
                ->middleware('throttle:5,1,admin-destructive');
        });
    });
});
