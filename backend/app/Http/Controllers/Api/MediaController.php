<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

class MediaController extends Controller
{
    public function show(string $directory, string $filename): BinaryFileResponse
    {
        // Route hanya menerima direktori foto publik dan nama file gambar,
        // bukan path arbitrer atau file privat. Tidak membutuhkan token,
        // sama seperti foto pada public/storage sebelumnya.
        $disk = Storage::disk('public');
        $path = $directory.'/'.$filename;
        abort_unless($disk->exists($path), 404);
        $image = @getimagesize($disk->path($path));
        abort_unless(
            $image !== false && in_array($image['mime'], ['image/jpeg', 'image/png', 'image/webp'], true),
            404,
        );

        // Melalui grup API agar middleware CORS juga berjalan pada request
        // gambar. Static file pada php artisan serve melewati middleware.
        return response()->file($disk->path($path), [
            'Content-Type' => $image['mime'],
            'Cache-Control' => 'public, max-age=86400',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }
}
