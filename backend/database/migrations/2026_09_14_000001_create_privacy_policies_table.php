<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('privacy_policies', function (Blueprint $table) {
            $table->id();
            $table->longText('content');
            $table->timestamps();
        });

        // Isi dengan teks yang sebelumnya di-hardcode di
        // PrivacyPolicyDialog sisi Flutter (statis, sama untuk semua
        // pengguna) - supaya kontennya tidak berubah/kosong buat pengguna
        // yang sudah ada begitu fitur ini mulai ditarik dari server, sampai
        // admin mengeditnya sendiri lewat menu Kelola Kebijakan Privasi.
        DB::table('privacy_policies')->insert([
            'content' => <<<'TEXT'
Data yang Dikumpulkan
Lokasi GPS selama perjalanan berlangsung, data kendaraan yang Anda daftarkan, serta hasil perhitungan emisi (CO2, CH4, N2O) dari setiap perjalanan.

Penggunaan Data
Data dipakai untuk menghitung dan menampilkan rekap emisi, riwayat perjalanan, serta insight edukasi di dalam aplikasi. Data tidak dijual atau dibagikan untuk kepentingan iklan.

Pihak Ketiga
Titik rute dikirim ke layanan peta (Geoapify/Nominatim/Google Maps) semata untuk menampilkan preview rute dan reverse geocoding nama lokasi.

Kontrol Anda
Anda bisa mengekspor riwayat perjalanan sendiri lewat menu Pengaturan, dan menghubungi admin lewat Bantuan & FAQ untuk permintaan penghapusan akun.
TEXT,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function down(): void
    {
        Schema::dropIfExists('privacy_policies');
    }
};
