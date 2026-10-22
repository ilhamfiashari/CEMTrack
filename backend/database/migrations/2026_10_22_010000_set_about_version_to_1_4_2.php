<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    private const VERSION = '1.4.2';

    /**
     * Sama seperti 2026_10_18_030000_set_about_version_to_1_4_1: menambah
     * baris `abouts` TERBARU (bukan mengubah yang lama - lihat
     * AboutController::store()) dengan versi baru, menyalin nama/deskripsi
     * dari baris terbaru saat ini. Aman diulang - tidak menambah baris kalau
     * versi terbarunya sudah 1.4.2, dan tidak melakukan apa pun bila
     * tabelnya kosong.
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
