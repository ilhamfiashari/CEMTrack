<?php

namespace App\Support;

use Closure;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

final class PhotoUpload
{
    public const MAX_BYTES = 1024 * 1024;

    private const MIME_BY_EXTENSION = [
        'jpg' => 'image/jpeg',
        'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
    ];

    /**
     * @param  string[]  $mimes  Ekstensi yang diterima (default: perilaku lama JPG/PNG saja).
     */
    public static function rules(array $mimes = ['jpg', 'jpeg', 'png'], int $maxBytes = self::MAX_BYTES): array
    {
        $allowedMimeTypes = array_values(array_unique(array_map(
            fn (string $ext) => self::MIME_BY_EXTENSION[$ext] ?? 'image/'.$ext,
            $mimes,
        )));

        return [
            'nullable',
            'image',
            'mimes:'.implode(',', $mimes),
            function (string $attribute, mixed $value, Closure $fail) use ($allowedMimeTypes, $maxBytes): void {
                if (! $value instanceof UploadedFile) {
                    return;
                }
                if ($value->getSize() >= $maxBytes) {
                    $maxMb = $maxBytes / (1024 * 1024);
                    $maxMbLabel = $maxMb == (int) $maxMb ? (string) (int) $maxMb : (string) $maxMb;
                    $fail("Ukuran foto harus kurang dari {$maxMbLabel}MB.");

                    return;
                }
                $image = @getimagesize($value->getRealPath());
                if ($image === false || ! in_array($image['mime'], $allowedMimeTypes, true)) {
                    $fail('File tidak dikenali sebagai gambar yang valid.');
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
