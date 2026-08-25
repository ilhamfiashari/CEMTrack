<?php

namespace Tests\Unit;

use App\Http\Controllers\Api\AdminController;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use ReflectionClass;

/**
 * Unit test untuk fungsi perhitungan murni di AdminController - angka yang
 * tampil di kartu ringkasan dashboard admin (tren naik/turun, eco score,
 * format angka).
 */
class AdminMetricsTest extends TestCase
{
    private AdminController $controller;
    private ReflectionClass $reflection;

    protected function setUp(): void
    {
        parent::setUp();

        $this->reflection = new ReflectionClass(AdminController::class);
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
    // calculateChange - tren kartu dashboard admin
    // ================================================================

    #[DataProvider('perubahanPersenProvider')]
    public function test_perubahan_dalam_persen($current, $previous, float $expected): void
    {
        $this->assertSame($expected, $this->call('calculateChange', $current, $previous));
    }

    public static function perubahanPersenProvider(): array
    {
        return [
            'naik 50%'             => [150, 100, 50.0],
            'turun 25%'            => [75, 100, -25.0],
            'tidak berubah'        => [100, 100, 0.0],
            'dibulatkan 2 desimal' => [1, 3, -66.67],
        ];
    }

    public function test_perubahan_seratus_persen_kalau_periode_lalu_nol(): void
    {
        $this->assertSame(100.0, $this->call('calculateChange', 10, 0));
    }

    public function test_perubahan_nol_kalau_dua_periode_kosong(): void
    {
        $this->assertSame(0.0, $this->call('calculateChange', 0, 0));
    }

    public function test_mode_selisih_langsung_bukan_persen(): void
    {
        // Dipakai kartu yang trennya lebih masuk akal ditampilkan sebagai
        // selisih absolut ("+5 user minggu ini"), bukan persentase.
        $this->assertSame(5.0, $this->call('calculateChange', 15, 10, true));
        $this->assertSame(-3.0, $this->call('calculateChange', 7, 10, true));
    }

    public function test_mode_selisih_langsung_tetap_jalan_walau_periode_lalu_nol(): void
    {
        // Cabang pembagian-nol di-skip total saat isDirectDiff aktif.
        $this->assertSame(8.0, $this->call('calculateChange', 8, 0, true));
    }

    // ================================================================
    // calculateEcoScore - skor 0..100, makin tinggi makin ramah lingkungan
    // ================================================================

    public function test_eco_score_seratus_kalau_belum_ada_baseline(): void
    {
        // Belum ada perjalanan sama sekali -> jangan tampilkan 0 (yang
        // terbaca sebagai "sangat buruk"), tapi 100.
        $this->assertSame(100, $this->call('calculateEcoScore', 0, 0));
        $this->assertSame(100, $this->call('calculateEcoScore', 50, -1));
    }

    public function test_eco_score_sempurna_kalau_emisi_nol(): void
    {
        $this->assertSame(100.0, (float) $this->call('calculateEcoScore', 0, 1000));
    }

    public function test_eco_score_setengah_kalau_emisi_separuh_baseline(): void
    {
        $this->assertSame(50.0, (float) $this->call('calculateEcoScore', 500, 1000));
    }

    public function test_eco_score_nol_kalau_emisi_sama_dengan_baseline(): void
    {
        $this->assertSame(0.0, (float) $this->call('calculateEcoScore', 1000, 1000));
    }

    public function test_eco_score_tidak_pernah_negatif(): void
    {
        // Emisi jauh di atas baseline harus di-clamp ke 0, bukan -200.
        $this->assertSame(0.0, (float) $this->call('calculateEcoScore', 3000, 1000));
    }

    public function test_eco_score_tidak_pernah_lebih_dari_seratus(): void
    {
        $this->assertSame(100.0, (float) $this->call('calculateEcoScore', -500, 1000));
    }

    // ================================================================
    // formatNumber
    // ================================================================

    #[DataProvider('angkaKecilProvider')]
    public function test_format_angka_di_bawah_seribu($input, string $expected): void
    {
        $this->assertSame($expected, $this->call('formatNumber', $input));
    }

    public static function angkaKecilProvider(): array
    {
        return [
            'dibulatkan 1 desimal' => [123.45, '123.5'],
            'nol'                  => [0, '0.0'],
            'tepat di bawah 1000'  => [999.94, '999.9'],
            'bilangan bulat'       => [42, '42.0'],
        ];
    }

    /**
     * CATATAN: ini mendokumentasikan perilaku yang ADA SEKARANG, bukan
     * perilaku yang benar. Untuk nilai >= 1000 fungsi ini menempelkan
     * akhiran 'K' TANPA membagi 1000 dulu - jadi 1500 jadi "1500.0K"
     * (harusnya "1.5K").
     *
     * Saat ini tidak berdampak ke pengguna karena di satu-satunya tempat
     * pemakaiannya (dashboard()) hasilnya langsung di-cast (float), yang
     * membuang akhiran 'K' itu: (float)"1500.0K" === 1500.0. Tapi kalau
     * suatu saat hasilnya dipakai langsung sebagai teks tampilan, angkanya
     * akan salah 1000x lipat.
     */
    public function test_format_angka_seribu_ke_atas_masih_keliru(): void
    {
        $this->assertSame('1500.0K', $this->call('formatNumber', 1500));
        $this->assertSame('20041.7K', $this->call('formatNumber', 20041.69));
    }

    public function test_cast_float_di_pemanggil_menetralkan_akhiran_K(): void
    {
        // Membuktikan kenapa bug di atas belum kelihatan di produksi.
        $this->assertSame(1500.0, (float) $this->call('formatNumber', 1500));
    }
}
