<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Jam mulai & selesai pengukuran emisi per trip (nullable - data lama
     * tetap valid tanpa nilai ini, fallback ke created_at di query history).
     */
    public function up(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->dateTime('start_time')->nullable()->after('duration');
            $table->dateTime('end_time')->nullable()->after('start_time');
        });
    }

    public function down(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->dropColumn(['start_time', 'end_time']);
        });
    }
};
