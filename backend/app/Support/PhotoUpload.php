<?php

namespace App\Support;

use Closure;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

final class PhotoUpload
{
    public const MAX_BYTES = 1024 * 1024;

    public static function rules(): array
    {
        return [
            'nullable',
            'image',
            'mimes:jpg,jpeg,png',
            function (string $attribute, mixed $value, Closure $fail): void {
                if (! $value instanceof UploadedFile) {
                    return;
                }
                if ($value->getSize() >= self::MAX_BYTES) {
                    $fail('Ukuran foto harus kurang dari 1MB.');

                    return;
                }
                $image = @getimagesize($value->getRealPath());
                if ($image === false || ! in_array($image['mime'], ['image/jpeg', 'image/png'], true)) {
                    $fail('File tidak dikenali sebagai gambar JPG/PNG yang valid.');
                }
            },
        ];
    }

    public static function store(UploadedFile $photo, string $directory): string
    {
        $disk = Storage::disk('public');
        $path = $disk->putFile($directory, $photo);

        if (! is_string($path) || $path === '' || ! $disk->exists($path)
            || $disk->size($path) !== $photo->getSize()) {
            throw new RuntimeException('Foto gagal disimpan. Silakan coba kembali.');
        }

        // Nama unik pada setiap unggahan juga mencegah pemakaian foto lama
        // dari cache browser setelah pengguna menyimpan foto pengganti.
        return '/storage/'.$path;
    }
}
