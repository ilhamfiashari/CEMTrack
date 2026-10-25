<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MaintenanceSetting;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class MaintenanceController extends Controller
{
    /** Status publik: dipoll layar maintenance untuk tahu kapan harus memuat ulang. */
    public function status(): JsonResponse
    {
        return response()->json(MaintenanceSetting::publicPayload());
    }

    /**
     * Unduhan APK. Nginx meneruskan /storage/downloads/cemtrack.apk ke sini;
     * saat maintenance jawabannya 503 untuk SIAPA PUN (termasuk admin),
     * selain itu berkas disajikan nginx lewat X-Accel-Redirect sehingga
     * worker PHP tidak tertahan selama unduhan.
     */
    public function apk(): Response|JsonResponse
    {
        if (MaintenanceSetting::isActive()) {
            return MaintenanceSetting::blockedResponse();
        }

        $path = storage_path('app/public/downloads/cemtrack.apk');
        if (! is_file($path)) {
            return response()->json(['message' => 'Berkas tidak ditemukan.'], 404);
        }

        return response('', 200, [
            'X-Accel-Redirect' => '/_protected_downloads/cemtrack.apk',
            'Content-Type' => 'application/vnd.android.package-archive',
            'Content-Disposition' => 'attachment; filename="cemtrack.apk"',
            'Cache-Control' => 'no-store',
        ]);
    }
}
