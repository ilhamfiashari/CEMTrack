<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('emission_insights', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->text('description');
            $table->timestamps();
        });

        // Isi dengan teks default yang sebelumnya di-hardcode di aplikasi,
        // supaya kartu "Tahukah Anda?" tidak kosong sebelum admin
        // mengubahnya lewat menu Kelola Insight.
        DB::table('emission_insights')->insert([
            'title' => 'Tahukah Anda?',
            'description' => 'Mengemudi dengan kecepatan stabil antara 40-60 km/jam dapat menurunkan emisi CO2 hingga 20%.',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function down(): void
    {
        Schema::dropIfExists('emission_insights');
    }
};
