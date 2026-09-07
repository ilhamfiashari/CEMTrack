<?php

use App\Http\Controllers\Api\AboutController;
use App\Http\Controllers\Api\AdminVehicleController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ChemTrackingController;
use App\Http\Controllers\Api\EmissionInsightController;
use App\Http\Controllers\Api\GeocodingController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PredictionController;
use App\Http\Controllers\Api\QuestionController;
use App\Http\Controllers\Api\VehicleController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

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
Route::post('/resend-verification', [AuthController::class, 'resendVerification'])
    ->middleware('throttle:3,1,resend-verification');
Route::post('/forgot-password', [AuthController::class, 'forgotPassword'])
    ->middleware('throttle:3,1,forgot-password');
Route::post('/verify-otp', [AuthController::class, 'verifyOtp'])
    ->middleware('throttle:10,1,verify-otp');
Route::post('/reset-password-otp', [AuthController::class, 'resetPasswordWithOtp'])
    ->middleware('throttle:5,1,reset-password-otp');

// Protected routes
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', function (Request $request) {
        return $request->user();
    });
    Route::post('/user', [AuthController::class, 'changeProfile']);
    Route::post('/update-password', [AuthController::class, 'updatePassword']);

    Route::post('/chem-track', [ChemTrackingController::class, 'store']);
    Route::get('/chem-track/{id}', [ChemTrackingController::class, 'showDetail']);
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
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::post('/notifications/{id}/read', [NotificationController::class, 'markRead']);

    Route::get('/vehicles', [VehicleController::class, 'index']);
    Route::get('/vehicles/{vehicle}', [VehicleController::class, 'show']);
    Route::post('/vehicles', [VehicleController::class, 'store']);
    Route::post('/vehicles/{vehicle}', [VehicleController::class, 'edit']);
    Route::delete('/vehicles/{id}', [VehicleController::class, 'delete']);

    Route::get('/about', [AboutController::class, 'index']);
    Route::get('/emission-insight', [EmissionInsightController::class, 'index']);

    Route::get('/question', [QuestionController::class, 'index']);
    // editQuestion/deleteQuestion sengaja TETAP di path '/question' (bukan
    // dipindah ke prefix /admin) supaya tidak perlu ubah endpoint yang
    // sudah dipanggil frontend (lihat question_remote_data_source.dart) -
    // middleware 'admin' saja yang ditambahkan di sini. Sebelumnya kedua
    // route ini TIDAK dijaga middleware admin sama sekali, jadi user biasa
    // (bukan admin) bisa edit/hapus konten FAQ siapa saja.
    Route::post('/question', [QuestionController::class, 'editQuestion'])
        ->middleware('admin');
    Route::delete('/question', [QuestionController::class, 'deleteQuestion'])
        ->middleware('admin');
    
    // Admin routes
    Route::middleware('admin')->prefix('admin')->group(function () {
        Route::get('/dashboard', [\App\Http\Controllers\Api\AdminController::class, 'dashboard']);
        Route::get('/users', [\App\Http\Controllers\Api\AdminController::class, 'users']);
        Route::get('/users/search', [\App\Http\Controllers\Api\AdminController::class, 'searchUsers']);
        Route::delete('/users', [\App\Http\Controllers\Api\AdminController::class, 'delete']);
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

        Route::get('/ai-report/raw', [PredictionController::class, 'getRawPredictionData']);
        Route::get('/ai-report', [PredictionController::class, 'getPredictionData']);

        Route::post('/about', [AboutController::class, 'store']);
        Route::post('/emission-insight', [EmissionInsightController::class, 'store']);

        Route::post('/question', [QuestionController::class, 'store']);
        Route::post('/question/edit-position', [QuestionController::class, 'editPosition']);
    });
});
