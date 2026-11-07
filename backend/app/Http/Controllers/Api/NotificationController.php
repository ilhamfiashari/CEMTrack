<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    /**
     * Daftar notifikasi pengguna - saat ini bersumber dari riwayat
     * pengukuran emisi (chem_trackings) miliknya sendiri, diurutkan dari
     * yang paling baru. Pesan ditampilkan apa adanya (waktu, jarak, lokasi)
     * dan diformat di sisi Flutter, bukan di sini.
     */
    public function index(Request $request)
    {
        $trackings = $request->user()
            ->chemTrackings()
            ->latest('created_at')
            ->get([
                'id',
                'start_time',
                'end_time',
                'distance',
                'duration',
                'start_location_name',
                'end_location_name',
                'co2',
                'created_at',
                'read_at',
            ]);

        return response()->json([
            'message' => 'Notifications fetched successfully.',
            'data' => $trackings,
        ]);
    }

    /**
     * Jumlah notifikasi yang belum dibaca - dipakai untuk badge angka di
     * ikon lonceng, supaya tidak perlu menarik seluruh daftar notifikasi
     * hanya untuk menghitung berapa yang belum dibaca.
     */
    public function unreadCount(Request $request)
    {
        $count = $request->user()
            ->chemTrackings()
            ->whereNull('read_at')
            ->count();

        return response()->json([
            'message' => 'Unread notification count fetched successfully.',
            'data' => ['count' => $count],
        ]);
    }

    /**
     * Tandai satu notifikasi (baris chem_tracking) sebagai sudah dibaca.
     * Idempotent - dipanggil ulang pada notifikasi yang sudah dibaca tidak
     * mengubah apa pun.
     */
    public function markRead(Request $request, string $id)
    {
        // whereNumber() hanya membatasi bentuk string. Digit yang jauh lebih
        // besar dari PHP_INT_MAX tetap cocok dengan route dan sebelumnya
        // gagal saat dikonversi ke parameter `int`, lalu berubah menjadi 500.
        $validatedId = filter_var($id, FILTER_VALIDATE_INT, [
            'options' => ['min_range' => 1],
        ]);
        if ($validatedId === false) {
            return response()->json(['message' => 'Notification not found.'], 404);
        }

        $tracking = $request->user()->chemTrackings()->find($validatedId);

        if (! $tracking) {
            return response()->json(['message' => 'Notification not found.'], 404);
        }

        if ($tracking->read_at === null) {
            $tracking->read_at = now();
            $tracking->save();
        }

        return response()->json([
            'message' => 'Notification marked as read.',
            'data' => $tracking,
        ]);
    }

    /**
     * Tandai seluruh notifikasi milik pengguna sebagai sudah dibaca sekaligus
     * (dipakai tombol "Tandai semua sudah dibaca" di panel notifikasi).
     */
    public function markAllRead(Request $request)
    {
        $request->user()
            ->chemTrackings()
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        return response()->json([
            'message' => 'All notifications marked as read.',
        ]);
    }
}
