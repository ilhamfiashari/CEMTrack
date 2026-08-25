<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Menyamakan kolom vehicles.fuel_consumption menjadi nullable di semua
 * lingkungan.
 *
 * Latar belakangnya: migration pembuatan tabel (2026_04_21_012551) membuat
 * kolom ini NOT NULL tanpa default, sedangkan migration penyesuaian
 * (2026_06_03_000000) hanya menambahkannya sebagai nullable KALAU kolomnya
 * belum ada. Akibatnya skema jadi berbeda tergantung riwayat database:
 *
 *   - Produksi: kolom ini nullable (ditambahkan belakangan lewat migration
 *     2026_06_03 pada database yang tabelnya dibuat versi lama).
 *   - Database baru: kolom ini NOT NULL, karena sudah dibuat sejak
 *     migration awal sehingga blok penyesuaian di 2026_06_03 dilewati.
 *
 * Padahal aplikasi tidak pernah mengirim fuel_consumption (tidak divalidasi
 * di VehicleController, dan aplikasi Flutter juga tidak mengirimkannya).
 * Di database baru dengan sql_mode STRICT_TRANS_TABLES - yang merupakan
 * default MySQL dan juga dipakai server produksi - insert kendaraan baru
 * jadi selalu gagal dengan error 1364.
 *
 * Ditemukan lewat pengujian otomatis, karena database pengujian selalu
 * dibuat dari nol sehingga memakai skema versi "database baru".
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('vehicles', function (Blueprint $table) {
            $table->integer('fuel_consumption')->nullable()->change();
        });
    }

    public function down(): void
    {
        // Sengaja tidak dikembalikan ke NOT NULL: baris yang sudah terlanjur
        // punya fuel_consumption NULL akan membuat perubahan itu gagal.
    }
};
