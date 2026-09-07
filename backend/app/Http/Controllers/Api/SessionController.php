<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class SessionController extends Controller
{
    /**
     * Penanda "saya masih aktif" untuk menahan idle timeout 2 jam.
     *
     * Tidak melakukan apa pun sendiri: cukup dengan request ini berhasil
     * melewati guard sanctum, Guard sudah memperbarui last_used_at token,
     * dan itulah yang dibaca idle timeout di AppServiceProvider.
     *
     * Dipakai aplikasi HANYA selama pengukuran emisi berjalan - saat itu
     * aplikasi bisa berjam-jam tanpa memanggil endpoint apa pun (semua
     * perhitungan jarak/emisi jalan lokal di perangkat), sehingga tanpa
     * heartbeat ini sesi bisa habis persis sebelum trip disimpan.
     *
     * Sengaja mengembalikan sisa waktu idle supaya klien bisa menyesuaikan
     * jeda heartbeat-nya kalau kebijakan servernya berubah, tanpa perlu
     * rilis ulang aplikasi.
     */
    public function heartbeat(Request $request)
    {
        $token = $request->user()->currentAccessToken();

        return response()->json([
            'message' => 'Session refreshed.',
            'data' => [
                'idle_timeout_minutes' => (int) config('sanctum.idle_timeout', 0),
                'expires_at' => $token?->expires_at?->toIso8601String(),
            ],
        ]);
    }
}
