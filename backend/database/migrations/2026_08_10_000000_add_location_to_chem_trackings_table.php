<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->decimal('start_lat', 10, 7)->nullable()->after('avg_speed');
            $table->decimal('start_lng', 10, 7)->nullable()->after('start_lat');
            $table->decimal('end_lat', 10, 7)->nullable()->after('start_lng');
            $table->decimal('end_lng', 10, 7)->nullable()->after('end_lat');
            $table->string('start_location_name')->nullable()->after('end_lng');
            $table->string('end_location_name')->nullable()->after('start_location_name');
        });
    }

    public function down(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->dropColumn([
                'start_lat',
                'start_lng',
                'end_lat',
                'end_lng',
                'start_location_name',
                'end_location_name',
            ]);
        });
    }
};
