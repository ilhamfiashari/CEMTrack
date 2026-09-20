<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // NULL = MFA nonaktif (bawaan). Nilai lain: 'passkey' / 'email_otp'.
            // Sebelumnya MFA otomatis berlaku begitu akun punya passkey; kini
            // faktor kedua hanya diberlakukan kalau pengguna memilihnya.
            $table->string('mfa_method', 20)->nullable()->after('password');
        });

        // Akun yang sudah mendaftarkan passkey sebelumnya sudah memilih MFA
        // passkey - pertahankan agar perilaku loginnya tidak berubah diam-diam.
        DB::table('users')
            ->whereIn('id', DB::table('passkeys')->select('user_id'))
            ->update(['mfa_method' => 'passkey']);
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('mfa_method');
        });
    }
};
