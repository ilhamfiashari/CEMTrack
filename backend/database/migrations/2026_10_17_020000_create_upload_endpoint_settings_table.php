<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * "Pengaturan Upload File" (Pengaturan > Data Aplikasi) - membuat tipe
 * file/ukuran maksimum/status aktif per endpoint upload BENAR-BENAR bisa
 * diubah admin dan langsung berlaku ke validasi (lihat
 * App\Support\PhotoUpload::rulesForEndpoint(), dipakai di
 * AuthController::changeProfile, VehicleController::store/update,
 * AdminVehicleController::update, BugReportController::store).
 *
 * Baris yang di-seed di sini SENGAJA sama persis dengan nilai yang
 * sebelumnya hardcode di tiap controller (PhotoUpload::rules() default
 * jpg/jpeg/png 1MB, kecuali bug_report_screenshot yang sudah lebih longgar
 * sejak awal) - memasang migration ini TIDAK mengubah perilaku apa pun
 * sampai admin benar-benar mengedit lewat halaman ini.
 *
 * role_access murni informasi tampilan (role mana yang memakai endpoint
 * ini) - akses sesungguhnya tetap dijaga middleware route seperti biasa,
 * kolom ini tidak pernah dipakai untuk otorisasi.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('upload_endpoint_settings', function (Blueprint $table) {
            $table->id();
            $table->string('key')->unique();
            $table->string('label');
            $table->string('description')->nullable();
            // 'admin' | 'user' | 'admin_user'
            $table->string('role_access');
            $table->json('allowed_extensions');
            $table->unsignedInteger('max_bytes');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        $now = now();
        DB::table('upload_endpoint_settings')->insert([
            [
                'key' => 'profile_photo',
                'label' => 'Foto Profil',
                'description' => 'Foto profil akun - dipakai Profil (user) dan Profil Admin.',
                'role_access' => 'admin_user',
                'allowed_extensions' => json_encode(['jpg', 'jpeg', 'png']),
                'max_bytes' => 1 * 1024 * 1024,
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'key' => 'vehicle_photo_user',
                'label' => 'Foto Kendaraan (User)',
                'description' => 'Foto kendaraan saat pengguna menambah/mengubah kendaraan sendiri.',
                'role_access' => 'user',
                'allowed_extensions' => json_encode(['jpg', 'jpeg', 'png']),
                'max_bytes' => 1 * 1024 * 1024,
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'key' => 'vehicle_photo_admin',
                'label' => 'Foto Kendaraan (Admin)',
                'description' => 'Foto kendaraan saat admin mengubah data kendaraan pengguna di Manajemen Kendaraan.',
                'role_access' => 'admin',
                'allowed_extensions' => json_encode(['jpg', 'jpeg', 'png']),
                'max_bytes' => 1 * 1024 * 1024,
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'key' => 'bug_report_screenshot',
                'label' => 'Lampiran Laporan Bug',
                'description' => 'Screenshot opsional pada form Lapor Bug & Saran Fitur.',
                'role_access' => 'user',
                'allowed_extensions' => json_encode(['jpg', 'jpeg', 'png', 'webp']),
                'max_bytes' => 5 * 1024 * 1024,
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ]);
    }

    public function down(): void
    {
        Schema::dropIfExists('upload_endpoint_settings');
    }
};
