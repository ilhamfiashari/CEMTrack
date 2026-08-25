<?php

namespace Tests\Unit;

use App\Http\Controllers\Api\ChemTrackingController;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use ReflectionClass;

/**
 * Unit test untuk fungsi perhitungan murni di ChemTrackingController -
 * bagian yang tidak menyentuh database maupun request, jadi bisa diuji
 * langsung tanpa perlu booting Laravel.
 *
 * Fungsi-fungsi ini private (dipakai internal oleh dailyRecap/showDetail),
 * jadi diakses lewat Reflection. Sengaja tidak diubah jadi public hanya
 * demi testing - visibility-nya memang mencerminkan desain yang benar.
 */
class EmissionCalculationTest extends TestCase
{
    private ChemTrackingController $controller;
    private ReflectionClass $reflection;

    protected function setUp(): void
    {
        parent::setUp();

        // newInstanceWithoutConstructor: konstruktor asli butuh
        // GeocodingService (yang bikin HTTP request), padahal fungsi yang
        // diuji di sini sama sekali tidak memakainya.
        $this->reflection = new ReflectionClass(ChemTrackingController::class);
        $this->controller = $this->reflection->newInstanceWithoutConstructor();
    }

    private function call(string $method, ...$args)
    {
        // Sejak PHP 8.1 method private sudah bisa langsung di-invoke lewat
        // Reflection tanpa setAccessible() (yang di PHP 8.5 malah deprecated).
        return $this->reflection->getMethod($method)
            ->invoke($this->controller, ...$args);
    }

    // ================================================================
    // efficiencyScoreFromGramPerKm - skor efisiensi 1..5 (0 = tanpa data)
    // Band diadaptasi dari label CO2 kendaraan UE/UK VCA.
    // ================================================================

    public function test_skor_efisiensi_null_dilaporkan_nol_bukan_skor_terburuk(): void
    {
        // 0 berarti "belum ada data", harus bisa dibedakan frontend dari
        // skor 1 yang artinya "efisiensi buruk".
        $this->assertSame(0, $this->call('efficiencyScoreFromGramPerKm', null));
    }

    #[DataProvider('bandEfisiensiProvider')]
    public function test_skor_efisiensi_sesuai_band(float $gramPerKm, int $expected): void
    {
        $this->assertSame(
            $expected,
            $this->call('efficiencyScoreFromGramPerKm', $gramPerKm),
            "Emisi {$gramPerKm} g/km seharusnya dapat skor {$expected}"
        );
    }

    public static function bandEfisiensiProvider(): array
    {
        return [
            'nol emisi (kendaraan listrik)' => [0.0, 5],
            'tepat di batas atas band 5'    => [100.0, 5],
            'sedikit di atas band 5'        => [100.01, 4],
            'tepat di batas atas band 4'    => [120.0, 4],
            'sedikit di atas band 4'        => [120.01, 3],
            'tepat di batas atas band 3'    => [165.0, 3],
            'sedikit di atas band 3'        => [165.01, 2],
            'tepat di batas atas band 2'    => [225.0, 2],
            'sedikit di atas band 2'        => [225.01, 1],
            'emisi sangat tinggi'           => [1000.0, 1],
        ];
    }

    // ================================================================
    // parseDurationToMinutes - "HH:MM:SS" -> total menit (dibulatkan bawah)
    // ================================================================

    #[DataProvider('durasiProvider')]
    public function test_parse_durasi_ke_menit($input, int $expected): void
    {
        $this->assertSame($expected, $this->call('parseDurationToMinutes', $input));
    }

    public static function durasiProvider(): array
    {
        return [
            'satu setengah jam'          => ['01:30:00', 90],
            'detik diabaikan (dibulatkan ke bawah)' => ['00:45:30', 45],
            'lebih dari dua jam'         => ['02:05:59', 125],
            'durasi nol'                 => ['00:00:00', 0],
            'perjalanan panjang'         => ['10:05:00', 605],
            'tanpa bagian detik'         => ['01:15', 75],
            'string kosong'              => ['', 0],
            'null'                       => [null, 0],
            'format tidak valid'         => ['90', 0],
        ];
    }

    // ================================================================
    // percentChange - perbandingan periode ini vs periode lalu
    // ================================================================

    public function test_persentase_naik_seratus_persen_kalau_periode_lalu_nol(): void
    {
        // Menghindari pembagian dengan nol - user yang baru mulai memakai
        // aplikasi minggu ini tidak boleh bikin response error.
        $this->assertSame(100.0, $this->call('percentChange', 50, 0));
    }

    public function test_persentase_nol_kalau_dua_periode_sama_sama_kosong(): void
    {
        $this->assertSame(0.0, $this->call('percentChange', 0, 0));
    }

    #[DataProvider('persentaseProvider')]
    public function test_persentase_perubahan($current, $previous, float $expected): void
    {
        $this->assertSame($expected, $this->call('percentChange', $current, $previous));
    }

    public static function persentaseProvider(): array
    {
        return [
            'naik 50%'            => [150, 100, 50.0],
            'turun 50%'           => [50, 100, -50.0],
            'tidak berubah'       => [100, 100, 0.0],
            'naik dua kali lipat' => [200, 100, 100.0],
            'dibulatkan 1 desimal' => [1, 3, -66.7],
            'turun jadi nol'      => [0, 80, -100.0],
        ];
    }

    // ================================================================
    // timeOfDayLabel - label waktu untuk insight "jam sibuk"
    // ================================================================

    #[DataProvider('waktuProvider')]
    public function test_label_waktu_harian(int $hour, string $expected): void
    {
        $this->assertSame($expected, $this->call('timeOfDayLabel', $hour));
    }

    public static function waktuProvider(): array
    {
        return [
            'jam 4 - awal pagi'        => [4, 'pagi'],
            'jam 10 - akhir pagi'      => [10, 'pagi'],
            'jam 11 - awal siang'      => [11, 'siang'],
            'jam 14 - akhir siang'     => [14, 'siang'],
            'jam 15 - awal sore'       => [15, 'sore'],
            'jam 18 - akhir sore'      => [18, 'sore'],
            'jam 19 - awal malam'      => [19, 'malam'],
            'jam 23 - malam'           => [23, 'malam'],
            'tengah malam'             => [0, 'malam'],
            'jam 3 - masih malam'      => [3, 'malam'],
        ];
    }
}
