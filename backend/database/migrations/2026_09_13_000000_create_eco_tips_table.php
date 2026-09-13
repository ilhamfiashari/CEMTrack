<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('eco_tips', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->text('description');
            $table->unsignedInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // Isi dengan teks default yang sebelumnya di-hardcode di kartu "Tips
        // Ramah Lingkungan" di beranda, supaya carousel tidak kosong sebelum
        // admin menambah tips lain lewat menu Kelola Tips Ramah Lingkungan.
        DB::table('eco_tips')->insert([
            'title' => 'Tips Ramah Lingkungan',
            'description' => 'Pertahankan kecepatan stabil 30-60 km/jam untuk membantu mengurangi emisi dan menghemat bahan bakar.',
            'sort_order' => 0,
            'is_active' => true,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function down(): void
    {
        Schema::dropIfExists('eco_tips');
    }
};
