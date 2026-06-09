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
        Schema::table('vehicles', function (Blueprint $table) {
            if (! Schema::hasColumn('vehicles', 'user_id')) {
                $table->foreignId('user_id')->nullable()->after('id')->constrained('users')->cascadeOnDelete();
            }

            if (! Schema::hasColumn('vehicles', 'photo')) {
                $table->string('photo')->nullable()->after('vehicle_name');
            }

            if (! Schema::hasColumn('vehicles', 'fuel_type')) {
                $table->string('fuel_type')->default('Bensin')->after('photo');
            }

            if (! Schema::hasColumn('vehicles', 'year')) {
                $table->integer('year')->nullable()->after('fuel_type');
            }

            if (! Schema::hasColumn('vehicles', 'engine_capacity')) {
                $table->integer('engine_capacity')->nullable()->after('year');
            }

            if (! Schema::hasColumn('vehicles', 'fuel_consumption')) {
                $table->integer('fuel_consumption')->nullable()->after('engine_capacity');
            }

            if (! Schema::hasColumn('vehicles', 'fuel_variant')) {
                $table->string('fuel_variant')->nullable()->after('fuel_consumption');
            }

            if (! Schema::hasColumn('vehicles', 'status')) {
                $table->string('status')->default('aktif')->after('fuel_variant');
            }

            if (! Schema::hasColumn('vehicles', 'plate_number')) {
                $table->string('plate_number')->nullable()->after('status');
            }
        });

        Schema::table('chem_trackings', function (Blueprint $table) {
            if (Schema::hasColumn('chem_trackings', 'fuel_type')) {
                $table->dropColumn('fuel_type');
            }

            if (Schema::hasColumn('chem_trackings', 'year')) {
                $table->dropColumn('year');
            }

            if (Schema::hasColumn('chem_trackings', 'engine_capacity')) {
                $table->dropColumn('engine_capacity');
            }

            if (Schema::hasColumn('chem_trackings', 'fuel_consumption')) {
                $table->dropColumn('fuel_consumption');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            if (! Schema::hasColumn('chem_trackings', 'fuel_type')) {
                $table->string('fuel_type')->default('Bensin');
            }

            if (! Schema::hasColumn('chem_trackings', 'year')) {
                $table->integer('year');
            }

            if (! Schema::hasColumn('chem_trackings', 'engine_capacity')) {
                $table->integer('engine_capacity');
            }

            if (! Schema::hasColumn('chem_trackings', 'fuel_consumption')) {
                $table->integer('fuel_consumption');
            }
        });
    }
};
