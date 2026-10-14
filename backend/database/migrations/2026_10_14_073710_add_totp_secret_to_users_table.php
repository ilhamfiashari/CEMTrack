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
        Schema::table('users', function (Blueprint $table) {
            // Dienkripsi lewat cast 'encrypted' di model (lihat User::casts()),
            // jadi kolomnya disimpan sebagai teks terenkripsi, bukan base32 polos.
            $table->text('totp_secret')->nullable()->after('mfa_method');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('totp_secret');
        });
    }
};
