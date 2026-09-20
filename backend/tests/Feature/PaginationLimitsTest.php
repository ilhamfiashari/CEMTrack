<?php

namespace Tests\Feature;

use App\Models\LoginLog;
use App\Models\User;
use App\Support\Pagination;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Tests\TestCase;

/** CWE-770: ukuran halaman dari klien tidak boleh membuka seluruh tabel. */
class PaginationLimitsTest extends TestCase
{
    use RefreshDatabase;

    public function test_helper_menjepit_nilai_dan_menolak_input_tidak_valid(): void
    {
        $per = fn ($v) => Pagination::perPage(Request::create('/x', 'GET', ['per_page' => $v]));

        $this->assertSame(100, $per('1000000'));
        $this->assertSame(1, $per('0'));
        $this->assertSame(1, $per('-5'));
        $this->assertSame(10, $per('abc'));
        $this->assertSame(10, $per(['1']));
        $this->assertSame(25, $per('25'));
        $this->assertSame(10, Pagination::perPage(Request::create('/x')));
    }

    public function test_riwayat_login_sendiri_dibatasi_100_per_halaman(): void
    {
        $user = User::factory()->create();
        for ($i = 0; $i < 120; $i++) {
            LoginLog::create([
                'user_id' => $user->id,
                'ip_address' => '203.0.113.'.($i % 250 + 1),
                'user_agent' => 'PHPUnit',
                'logged_in_at' => now()->subMinutes($i),
            ]);
        }

        $response = $this->actingAs($user, 'sanctum')
            ->getJson('/api/login-logs/me/history?per_page=1000000')
            ->assertOk();

        $this->assertLessThanOrEqual(100, $response->json('pagination.per_page'));
        $this->assertLessThanOrEqual(100, count($response->json('data')));
    }

    public function test_daftar_kendaraan_dibatasi_dan_input_aneh_tidak_menyebabkan_error(): void
    {
        $user = User::factory()->create();

        foreach (['1000000', '-3', 'abc', '0', '1e9'] as $value) {
            $this->actingAs($user, 'sanctum')
                ->getJson('/api/vehicles?per_page='.urlencode($value))
                ->assertOk();
        }
    }
}
