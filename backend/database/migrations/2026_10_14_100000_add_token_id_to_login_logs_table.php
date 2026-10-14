<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('login_logs', function (Blueprint $table) {
            // Tanpa FK formal - personal_access_tokens adalah tabel milik
            // paket Sanctum, bukan skema aplikasi ini, dan barisnya memang
            // boleh hilang (token dicabut) tanpa ikut menghapus riwayat login
            // ini. "Sesi aktif" = baris login_logs yang token_id-nya MASIH
            // ada di personal_access_tokens (lihat AdminSecurityController).
            $table->unsignedBigInteger('token_id')->nullable()->after('user_agent');
        });
    }

    public function down(): void
    {
        Schema::table('login_logs', function (Blueprint $table) {
            $table->dropColumn('token_id');
        });
    }
};
