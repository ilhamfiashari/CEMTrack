<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    private const VERSION = '1.3.0';

    /**
     * Versi aplikasi yang tampil di "Tentang Aplikasi" adalah baris `abouts`
     * TERBARU (setiap simpan di CMS admin menambah baris baru, lihat
     * AboutController::store). Migrasi ini melakukan hal yang sama: menyalin
     * nama dan deskripsi terbaru dengan versi 1.3.0. Aman diulang - tidak
     * menambah baris kalau versi terbarunya sudah 1.3.0, dan tidak melakukan
     * apa pun bila tabelnya kosong.
     */
    public function up(): void
    {
        $latest = DB::table('abouts')->orderByDesc('id')->first();

        if (! $latest || $latest->version === self::VERSION) {
            return;
        }

        DB::table('abouts')->insert([
            'app_name' => $latest->app_name,
            'version' => self::VERSION,
            'description' => $latest->description,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function down(): void
    {
        // Riwayat versi sengaja dipertahankan; mengembalikan cukup dengan
        // menyimpan versi lama lewat CMS admin.
    }
};
