<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('login_logs', function (Blueprint $table) {
            // Dihitung sekali oleh LoginAnomalyService saat baris ini dibuat
            // (lihat AuthController::completeLogin()) - dibandingkan dengan IP
            // dan lokasi login-login sebelumnya milik user yang sama.
            $table->boolean('is_unusual')->default(false)->after('token_id');
            $table->string('risk_level', 10)->nullable()->after('is_unusual');
            // NULL = belum direspons pengguna. Diisi lewat
            // SecurityAlertController::acknowledge() saat pengguna menekan
            // "Ya, Ini Saya" atau "Amankan Akun" pada peringatan login.
            $table->timestamp('reviewed_at')->nullable()->after('risk_level');
            $table->string('reviewed_action', 20)->nullable()->after('reviewed_at');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('login_logs', function (Blueprint $table) {
            $table->dropColumn(['is_unusual', 'risk_level', 'reviewed_at', 'reviewed_action']);
        });
    }
};
