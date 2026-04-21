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
        Schema::create('chem_trackings', function (Blueprint $table) {
            $table->id();

            $table->foreignId('user_id')
                ->constrained('users')
                ->onDelete('cascade');

            $table->foreignId('vehicle_id')
                ->constrained('vehicles')
                ->onDelete('cascade')
                ->onUpdate('cascade');

            $table->string('fuel_type')
                ->default('Bensin');
            $table->integer('year');
            $table->integer('engine_capacity');
            $table->integer('fuel_consumption');
            $table->double('distance')->nullable();
            $table->string('duration')->nullable();
            $table->double('co2')->nullable();
            $table->double('ch4')->nullable();
            $table->double('n2o')->nullable();
            $table->string('traffic_condition')->nullable();

            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('chem_trackings');
    }
};
