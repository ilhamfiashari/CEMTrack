<?php

namespace Tests\Unit;

use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\ChemTrackingController;
use ReflectionMethod;
use Tests\TestCase;

/**
 * Regresi: pembanding nyaris-nol (mis. 0,0000014 kg) pernah menghasilkan
 * "+390859226.9%" di kartu Ringkasan Emisi.
 */
class PercentChangeTest extends TestCase
{
    private function admin(float $current, float $previous, bool $diff = false): float
    {
        $m = new ReflectionMethod(AdminController::class, 'calculateChange');
        $m->setAccessible(true);

        return (float) $m->invoke(app(AdminController::class), $current, $previous, $diff);
    }

    private function user(float $current, float $previous): float
    {
        $m = new ReflectionMethod(ChemTrackingController::class, 'percentChange');
        $m->setAccessible(true);

        return (float) $m->invoke(app(ChemTrackingController::class), $current, $previous);
    }

    public function test_pembanding_nyaris_nol_tidak_meledak(): void
    {
        $this->assertSame(100.0, $this->admin(0.55, 0.0000014));
        $this->assertSame(100.0, $this->user(0.55, 0.0000014));
    }

    public function test_pembanding_nol_atau_kosong_tetap_aman(): void
    {
        $this->assertSame(100.0, $this->admin(0.55, 0.0));
        $this->assertSame(0.0, $this->admin(0.0, 0.0));
        $this->assertSame(0.0, $this->user(0.0, 0.0));
    }

    public function test_perubahan_normal_dihitung_benar(): void
    {
        $this->assertSame(50.0, $this->admin(1.5, 1.0));
        $this->assertSame(-50.0, $this->admin(0.5, 1.0));
        $this->assertSame(50.0, $this->user(1.5, 1.0));
    }

    public function test_pembanding_tepat_di_batas_masih_dihitung(): void
    {
        $this->assertSame(100.0, $this->admin(0.01, 0.005));
    }

    public function test_selisih_langsung_tidak_terpengaruh_batas(): void
    {
        $this->assertSame(0.55, $this->admin(0.55, 0.0, true));
        $this->assertSame(-1.0, $this->admin(1.0, 2.0, true));
    }
}
