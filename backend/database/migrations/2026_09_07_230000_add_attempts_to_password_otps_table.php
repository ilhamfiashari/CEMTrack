<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Penghitung salah-tebak per OTP.
     *
     * Throttle di route hanya membatasi per-IP, jadi penyerang dengan banyak
     * IP (proxy/botnet) tetap bisa menyapu 6 digit OTP secara paralel.
     * Dengan penghitung yang menempel pada BARIS OTP-nya sendiri, berapa pun
     * jumlah IP yang dipakai, satu OTP tetap mati setelah beberapa kali
     * salah - lihat AuthController::verifyOtp().
     */
    public function up(): void
    {
        Schema::table('password_otps', function (Blueprint $table) {
            $table->unsignedTinyInteger('attempts')->default(0)->after('otp_hash');
        });
    }

    public function down(): void
    {
        Schema::table('password_otps', function (Blueprint $table) {
            $table->dropColumn('attempts');
        });
    }
};
