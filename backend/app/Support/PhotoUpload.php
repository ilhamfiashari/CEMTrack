<?php

namespace App\Support;

use App\Models\UploadEndpointSetting;
use Closure;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

/**
 * Validasi unggahan foto terpusat - DIPAKAI DI SEMUA endpoint upload gambar
 * di aplikasi ini (foto profil, foto kendaraan sisi user & admin,
 * screenshot lapor bug), jadi satu perbaikan di sini otomatis berlaku ke
 * semuanya. Lihat rules() untuk tiga lapis pemeriksaan yang dijalankan.
 */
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
     * Signature biner (magic number) resmi tiap format gambar yang didukung
     * - byte pertama setiap file WAJIB cocok salah satu dari ini, dicek
     * TERLEPAS dari apa yang dilaporkan getimagesize() atau Content-Type/
     * ekstensi dari klien (keduanya bisa dipalsukan; byte file sungguhan
     * tidak bisa). Mengembalikan null kalau tidak cocok format manapun
     * yang didukung.
     *
     * Catatan jujur: ini memverifikasi file SUNGGUHAN berupa gambar dengan
     * format yang diklaim (menutup pemalsuan ekstensi/MIME) - ini BUKAN
     * pemindaian payload tersembunyi yang disisipkan SETELAH data gambar
     * valid (file "polyglot"). Pertahanan terhadap itu butuh decode+encode
     * ulang gambarnya (mis. lewat GD), yang sengaja tidak dilakukan di sini
     * karena mengubah isi file yang diunggah pengguna dan menambah beban
     * pemrosesan - risikonya dianggap rendah karena file yang tersimpan
     * tidak pernah dieksekusi sebagai kode (disajikan lewat MediaController
     * dengan Content-Type tetap, nama file acak, bukan di-include PHP).
     */
    private static function detectSignature(string $path): ?string
    {
        $handle = @fopen($path, 'rb');
        if ($handle === false) {
            return null;
        }
        $header = fread($handle, 12);
        fclose($handle);
        if (! is_string($header) || strlen($header) < 3) {
            return null;
        }

        // JPEG/JFIF - 3 byte pertama SELALU FF D8 FF di setiap file JPEG asli.
        if (substr($header, 0, 3) === "\xFF\xD8\xFF") {
            return 'image/jpeg';
        }

        // PNG - signature 8 byte tetap yang sama di setiap file PNG asli.
        if (strlen($header) >= 8 && substr($header, 0, 8) === "\x89\x50\x4E\x47\x0D\x0A\x1A\x0A") {
            return 'image/png';
        }

        // WEBP - container RIFF diikuti penanda 'WEBP' di byte ke-8..11.
        if (strlen($header) >= 12 && substr($header, 0, 4) === 'RIFF' && substr($header, 8, 4) === 'WEBP') {
            return 'image/webp';
        }

        return null;
    }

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

                // Lapis 1: parser gambar bawaan PHP - membaca struktur
                // sungguhan file (bukan Content-Type/ekstensi dari klien).
                $image = @getimagesize($value->getRealPath());
                if ($image === false || ! in_array($image['mime'], $allowedMimeTypes, true)) {
                    $fail('File tidak dikenali sebagai gambar yang valid.');

                    return;
                }

                // Lapis 2: cocokkan magic number mentah di awal file -
                // pemeriksaan KEDUA yang independen dari getimagesize(),
                // dan harus sama persis dengan MIME yang dilaporkan lapis 1
                // (kalau beda, filenya mencurigakan/tidak konsisten).
                $signatureMime = self::detectSignature($value->getRealPath());
                if ($signatureMime === null
                    || ! in_array($signatureMime, $allowedMimeTypes, true)
                    || $signatureMime !== $image['mime']) {
                    $fail('File tidak dikenali sebagai gambar yang valid.');
                }
            },
        ];
    }

    /**
     * Sama seperti rules(), TAPI tipe file/ukuran maksimum/status aktifnya
     * dibaca dari tabel upload_endpoint_settings (diubah admin lewat
     * "Pengaturan Upload File") alih-alih angka hardcode di controller.
     * $fallbackMimes/$fallbackMaxBytes dipakai HANYA kalau baris
     * pengaturannya belum ada (mis. migration belum jalan) - supaya endpoint
     * tetap berfungsi dengan nilai lama, bukan rusak total.
     *
     * @param  string[]  $fallbackMimes
     */
    public static function rulesForEndpoint(
        string $key,
        array $fallbackMimes = ['jpg', 'jpeg', 'png'],
        int $fallbackMaxBytes = self::MAX_BYTES,
    ): array {
        $setting = UploadEndpointSetting::where('key', $key)->first();

        if ($setting === null) {
            return self::rules($fallbackMimes, $fallbackMaxBytes);
        }

        if (! $setting->is_active) {
            return [
                'nullable',
                function (string $attribute, mixed $value, Closure $fail): void {
                    if ($value instanceof UploadedFile) {
                        $fail('Unggahan untuk jenis file ini sedang dinonaktifkan oleh admin.');
                    }
                },
            ];
        }

        return self::rules($setting->allowed_extensions, $setting->max_bytes);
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
