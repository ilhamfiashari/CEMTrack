<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->float('avg_speed')->nullable()->after('end_time');
        });
    }

    public function down(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->dropColumn('avg_speed');
        });
    }
};
