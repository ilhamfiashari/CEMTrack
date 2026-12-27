<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Bukti bahwa yang menyimpan password baru adalah pihak yang memasukkan OTP.
 *
 * Tanpa kolom ini, setelah pemilik akun memverifikasi OTP-nya, siapa pun yang
 * tahu alamat emailnya bisa menyimpan password baru selama jendela reset
 * terbuka (CWE-288/CWE-640). Hanya hash token yang disimpan.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('password_otps', function (Blueprint $table) {
            $table->string('reset_token_hash', 64)->nullable()->after('verified_at');
        });
    }

    public function down(): void
    {
        Schema::table('password_otps', function (Blueprint $table) {
            $table->dropColumn('reset_token_hash');
        });
    }
};
