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
        Schema::create('vehicles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->cascadeOnDelete();
            $table->string('vehicle_name');
            $table->string('photo')->nullable();
            $table->string('fuel_type')->default('Bensin');
            $table->integer('year');
            $table->integer('engine_capacity');
            $table->integer('fuel_consumption');
            $table->string('fuel_variant')->nullable();
            $table->string('status')->default('aktif');
            $table->string('plate_number')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('vehicles');
    }
};
