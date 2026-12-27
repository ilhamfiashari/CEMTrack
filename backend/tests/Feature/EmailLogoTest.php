<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\View;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Logo email harus berupa gambar dengan piringan putih SOLID di dalamnya,
 * bukan PNG transparan di atas latar CSS: client email mode gelap membalik
 * warna latar CSS tetapi tidak mengubah isi gambar.
 */
class EmailLogoTest extends TestCase
{
    private const LOGO_PATH = 'storage/app/public/branding/cemtrack-logo-email.png';

    /** @return array<string, array{0: string, 1: array<string, mixed>}> */
    public static function emailViews(): array
    {
        return [
            'verifikasi email' => ['emails.verify-email', ['name' => 'Uji', 'verifyUrl' => 'https://cemtrack.id/x']],
            'reset password' => ['emails.reset-password', ['name' => 'Uji', 'resetUrl' => 'https://cemtrack.id/x']],
            'otp reset password' => ['emails.reset-password-otp', ['name' => 'Uji', 'otp' => '123456', 'minutes' => 15]],
            'otp mfa login' => ['emails.mfa-otp', ['name' => 'Uji', 'otp' => '123456', 'minutes' => 10, 'purpose' => 'login']],
            'otp mfa ubah' => ['emails.mfa-otp', ['name' => 'Uji', 'otp' => '123456', 'minutes' => 10, 'purpose' => 'change']],
            'percobaan' => ['emails.test-delivery', []],
        ];
    }

    /**
     * @param  array<string, mixed>  $data
     */
    #[DataProvider('emailViews')]
    public function test_semua_email_memakai_logo_piringan_putih(string $view, array $data): void
    {
        $html = View::make($view, $data)->render();

        $this->assertStringContainsString('storage/branding/cemtrack-logo-email.png', $html);
        // Logo lama (PNG transparan + latar CSS) tidak boleh dipakai lagi.
        $this->assertStringNotContainsString('branding/cemtrack-logo.png', $html);
        $this->assertStringNotContainsString('logo-frame', $html);
        // Footer hak cipta seragam dengan label di aplikasi.
        $this->assertMatchesRegularExpression('/&copy;\s*'.date('Y').' CEMTrack\s*</', $html);
        $this->assertDoesNotMatchRegularExpression('/&copy;[^<]*CEMTrack App/', $html);
        $this->assertStringNotContainsString('All rights reserved', $html);
    }

    public function test_berkas_logo_email_adalah_lingkaran_putih_solid(): void
    {
        $path = base_path(self::LOGO_PATH);
        $this->assertFileExists($path);

        $image = imagecreatefrompng($path);
        $size = imagesx($image);
        $this->assertSame($size, imagesy($image), 'logo harus persegi');

        $alphaAt = fn (int $x, int $y): int => (imagecolorat($image, $x, $y) >> 24) & 0x7F; // 0 = opak, 127 = transparan
        $rgbAt = function (int $x, int $y) use ($image): array {
            $c = imagecolorat($image, $x, $y);

            return [($c >> 16) & 0xFF, ($c >> 8) & 0xFF, $c & 0xFF];
        };

        // Sudut di luar lingkaran transparan.
        $this->assertSame(127, $alphaAt(0, 0));
        $this->assertSame(127, $alphaAt($size - 1, $size - 1));
        // Bagian dalam lingkaran opak, dan area kosong dekat tepi berwarna putih (bukan gelap).
        $this->assertSame(0, $alphaAt((int) ($size / 2), (int) ($size * 0.04)));
        [$r, $g, $b] = $rgbAt((int) ($size * 0.12), (int) ($size * 0.5));
        $this->assertGreaterThan(235, min($r, $g, $b), 'area dalam dekat tepi harus putih solid');
    }
}
