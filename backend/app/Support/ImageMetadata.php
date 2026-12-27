<?php

namespace App\Support;

/**
 * Membuang metadata dari foto unggahan tanpa mengompres ulang gambarnya.
 *
 * Foto dari kamera HP membawa EXIF: koordinat GPS tempat pemotretan, model
 * HP, dan waktunya. Foto profil dan kendaraan di aplikasi ini disajikan lewat
 * URL publik, jadi metadata itu ikut bocor ke siapa pun yang membukanya
 * (CWE-200). Data setelah akhir gambar (berkas "polyglot") juga dibuang.
 *
 * Yang dipertahankan: piksel, profil warna, dan arah rotasi. Berkas yang
 * strukturnya tidak dikenali dikembalikan sebagai null supaya pemanggil
 * menolaknya, bukan menyimpannya apa adanya.
 */
final class ImageMetadata
{
    public static function strip(string $bytes, string $mime): ?string
    {
        return match ($mime) {
            'image/jpeg' => self::jpeg($bytes),
            'image/png' => self::png($bytes),
            'image/webp' => self::webp($bytes),
            default => null,
        };
    }

    private static function jpeg(string $bytes): ?string
    {
        $length = strlen($bytes);
        if (! str_starts_with($bytes, "\xFF\xD8")) {
            return null;
        }

        $kept = '';
        $orientation = 1;
        $at = 2;

        while ($at + 4 <= $length) {
            if ($bytes[$at] !== "\xFF") {
                return null;
            }
            $marker = ord($bytes[$at + 1]);
            if ($marker === 0xFF) { // byte pengisi
                $at++;

                continue;
            }
            if ($marker === 0xD9) {
                break;
            }

            $size = unpack('n', $bytes, $at + 2)[1];
            if ($size < 2 || $at + 2 + $size > $length) {
                return null;
            }
            $segment = substr($bytes, $at, 2 + $size);
            $at += 2 + $size;

            if ($marker === 0xE1 && substr($segment, 4, 6) === "Exif\0\0") {
                $orientation = self::orientation(substr($segment, 10)) ?? $orientation;
            }

            // APP0 (JFIF), APP2 (profil warna ICC), dan APP14 (Adobe) dibutuhkan
            // untuk warna yang benar. APPn lain dan komentar dibuang.
            $isMetadata = ($marker >= 0xE0 && $marker <= 0xEF && ! in_array($marker, [0xE0, 0xE2, 0xEE], true))
                || $marker === 0xFE
                || ($marker === 0xE2 && ! str_starts_with(substr($segment, 4), 'ICC_PROFILE'));
            if (! $isMetadata) {
                $kept .= $segment;
            }

            if ($marker === 0xDA) {
                $end = self::endOfScan($bytes, $at);
                if ($end === null) {
                    return null;
                }
                $kept .= substr($bytes, $at, $end - $at);
                $at = $end;
            }
        }

        if (! str_contains($kept, "\xFF\xDA")) {
            return null;
        }

        return "\xFF\xD8".($orientation > 1 ? self::orientationSegment($orientation) : '').$kept."\xFF\xD9";
    }

    /** Posisi penanda berikutnya setelah data terkompresi (FF00 dan RSTn bukan penanda). */
    private static function endOfScan(string $bytes, int $at): ?int
    {
        while (($at = strpos($bytes, "\xFF", $at)) !== false && isset($bytes[$at + 1])) {
            $next = ord($bytes[$at + 1]);
            if ($next !== 0x00 && $next !== 0xFF && ($next < 0xD0 || $next > 0xD7)) {
                return $at;
            }
            $at += $next === 0xFF ? 1 : 2;
        }

        return null;
    }

    private static function orientation(string $tiff): ?int
    {
        $short = match (substr($tiff, 0, 2)) {
            'II' => 'v',
            'MM' => 'n',
            default => null,
        };
        if ($short === null || strlen($tiff) < 10) {
            return null;
        }
        $ifd = unpack($short === 'v' ? 'V' : 'N', $tiff, 4)[1];
        if ($ifd < 8 || $ifd + 2 > strlen($tiff)) {
            return null;
        }

        $count = min(unpack($short, $tiff, $ifd)[1], 200);
        for ($i = 0; $i < $count; $i++) {
            $entry = $ifd + 2 + $i * 12;
            if ($entry + 12 > strlen($tiff)) {
                return null;
            }
            if (unpack($short, $tiff, $entry)[1] === 0x0112) {
                $value = unpack($short, $tiff, $entry + 8)[1];

                return $value >= 1 && $value <= 8 ? $value : null;
            }
        }

        return null;
    }

    /** EXIF minimal berisi satu isian saja: arah rotasi. */
    private static function orientationSegment(int $orientation): string
    {
        $payload = "Exif\0\0MM\0*".pack('N', 8).pack('n', 1)
            .pack('nnNnn', 0x0112, 3, 1, $orientation, 0).pack('N', 0);

        return "\xFF\xE1".pack('n', strlen($payload) + 2).$payload;
    }

    private static function png(string $bytes): ?string
    {
        $kept = substr($bytes, 0, 8);
        $length = strlen($bytes);
        $at = 8;

        while ($at + 12 <= $length) {
            $size = unpack('N', $bytes, $at)[1];
            if ($at + 12 + $size > $length) {
                return null;
            }
            $type = substr($bytes, $at + 4, 4);
            if (! in_array($type, ['eXIf', 'tEXt', 'zTXt', 'iTXt', 'tIME'], true)) {
                $kept .= substr($bytes, $at, 12 + $size);
            }
            if ($type === 'IEND') {
                return $kept;
            }
            $at += 12 + $size;
        }

        return null;
    }

    private static function webp(string $bytes): ?string
    {
        $length = strlen($bytes);
        if ($length < 20) {
            return null;
        }
        $end = min($length, 8 + unpack('V', $bytes, 4)[1]);
        $kept = '';
        $at = 12;

        while ($at + 8 <= $end) {
            $type = substr($bytes, $at, 4);
            $size = unpack('V', $bytes, $at + 4)[1];
            $padded = $size + ($size % 2);
            if ($at + 8 + $size > $end) {
                return null;
            }
            $chunk = str_pad(substr($bytes, $at, 8 + $padded), 8 + $padded, "\0");
            if ($type === 'VP8X' && $size >= 1) {
                // Matikan tanda "ada EXIF" (0x08) dan "ada XMP" (0x04).
                $chunk[8] = chr(ord($chunk[8]) & ~0x0C);
            }
            if ($type !== 'EXIF' && $type !== 'XMP ') {
                $kept .= $chunk;
            }
            $at += 8 + $padded;
        }

        return $kept === '' ? null : 'RIFF'.pack('V', strlen($kept) + 4).'WEBP'.$kept;
    }
}
