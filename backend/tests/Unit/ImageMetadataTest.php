<?php

namespace Tests\Unit;

use App\Support\ImageMetadata;
use PHPUnit\Framework\TestCase;

/** CWE-200: foto yang disajikan publik tidak boleh membawa lokasi pemotretan. */
class ImageMetadataTest extends TestCase
{
    private const SECRET = 'GPS:-5.3585,105.3148';

    private function render(callable $encode): string
    {
        $image = imagecreatetruecolor(40, 24);
        imagefilledrectangle($image, 0, 0, 20, 24, imagecolorallocate($image, 200, 30, 30));
        ob_start();
        $encode($image);

        return (string) ob_get_clean();
    }

    private function assertSamePixels(string $expected, string $actual): void
    {
        $a = imagecreatefromstring($expected);
        $b = imagecreatefromstring($actual);
        foreach ([[2, 2], [19, 12], [21, 12], [38, 22]] as [$x, $y]) {
            $this->assertSame(imagecolorat($a, $x, $y), imagecolorat($b, $x, $y));
        }
    }

    private function exif(int $orientation): string
    {
        $tiff = "II*\0".pack('V', 8).pack('v', 1).pack('vvVvv', 0x0112, 3, 1, $orientation, 0).pack('V', 0).self::SECRET;

        return "\xFF\xE1".pack('n', strlen($tiff) + 8)."Exif\0\0".$tiff;
    }

    public function test_jpeg_kehilangan_gps_komentar_dan_data_tambahan_tetapi_tetap_tegak(): void
    {
        foreach ([false, true] as $progressive) {
            $plain = $this->render(function ($image) use ($progressive): void {
                imageinterlace($image, $progressive);
                imagejpeg($image, null, 90);
            });
            $comment = "\xFF\xFE".pack('n', strlen(self::SECRET) + 2).self::SECRET;
            $dirty = substr($plain, 0, 2).$this->exif(6).$comment.substr($plain, 2).'<?php '.self::SECRET;

            $clean = ImageMetadata::strip($dirty, 'image/jpeg');

            $this->assertNotNull($clean);
            $this->assertStringNotContainsString(self::SECRET, $clean);
            $this->assertStringNotContainsString('<?php', $clean);
            $this->assertStringContainsString(pack('nnNnn', 0x0112, 3, 1, 6, 0), $clean, 'Arah rotasi harus bertahan.');
            $this->assertSamePixels($plain, $clean);
        }
    }

    public function test_png_dan_webp_kehilangan_metadata(): void
    {
        $png = $this->render(fn ($image) => imagepng($image));
        $chunk = pack('N', strlen(self::SECRET)).'tEXt'.self::SECRET.pack('N', crc32('tEXt'.self::SECRET));
        $dirty = substr($png, 0, 33).$chunk.substr($png, 33).self::SECRET;
        $clean = ImageMetadata::strip($dirty, 'image/png');
        $this->assertSame($png, $clean);

        $webp = $this->render(fn ($image) => imagewebp($image, null, 90));
        $body = substr($webp, 12).'EXIF'.pack('V', strlen(self::SECRET)).self::SECRET;
        $clean = ImageMetadata::strip('RIFF'.pack('V', strlen($body) + 4).'WEBP'.$body, 'image/webp');
        $this->assertStringNotContainsString(self::SECRET, (string) $clean);
        $this->assertSamePixels($webp, (string) $clean);
    }

    public function test_struktur_rusak_ditolak(): void
    {
        $jpeg = $this->render(fn ($image) => imagejpeg($image, null, 90));

        $this->assertNull(ImageMetadata::strip("\xFF\xD8\xFF\xE0\xFF\xFFabc", 'image/jpeg'));
        $this->assertNull(ImageMetadata::strip(substr($jpeg, 0, 200), 'image/jpeg'));
        $this->assertNull(ImageMetadata::strip('bukan gambar', 'image/gif'));
    }
}
