<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// emission_insights sebelumnya cuma menyimpan SATU baris "terbaru" yang
// dipakai (EmissionInsight::latest()->first()) - kolom di bawah ini
// menyamakan strukturnya dengan eco_tips (lihat
// 2026_09_13_000000_create_eco_tips_table.php) supaya bisa dikelola sebagai
// DAFTAR multi-entri (banyak insight aktif sekaligus, tampil bergantian di
// kartu "Tahukah Anda?" sisi pengguna), bukan cuma satu.
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('emission_insights', function (Blueprint $table) {
            $table->unsignedInteger('sort_order')->default(0)->after('description');
            $table->boolean('is_active')->default(true)->after('sort_order');
        });
    }

    public function down(): void
    {
        Schema::table('emission_insights', function (Blueprint $table) {
            $table->dropColumn(['sort_order', 'is_active']);
        });
    }
};
