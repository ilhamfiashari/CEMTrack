<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            // Menandai kapan notifikasi hasil pengukuran ini dibaca pengguna
            // - null berarti belum dibaca (ditampilkan dengan indikator merah).
            $table->timestamp('read_at')->nullable()->after('end_location_name');
        });
    }

    public function down(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->dropColumn('read_at');
        });
    }
};
