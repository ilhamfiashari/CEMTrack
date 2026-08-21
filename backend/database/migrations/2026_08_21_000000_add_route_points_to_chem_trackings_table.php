<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * route_points: jejak GPS penuh sepanjang trip (array [{lat, lng}, ...]
     * dari _routePoints di sisi app), dipakai buat gambar rute lengkap di
     * layar detail perjalanan - sebelumnya cuma start/end point yang
     * tersimpan. max_speed: kecepatan tertinggi (km/jam) selama trip,
     * juga baru mulai direkam mulai dari trip yang dibuat setelah
     * migration ini - data lama tetap valid dengan nilai null (layar
     * detail tinggal fallback ke pesan "rute tidak tersedia").
     */
    public function up(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->json('route_points')->nullable()->after('end_location_name');
            $table->float('max_speed')->nullable()->after('avg_speed');
        });
    }

    public function down(): void
    {
        Schema::table('chem_trackings', function (Blueprint $table) {
            $table->dropColumn(['route_points', 'max_speed']);
        });
    }
};
