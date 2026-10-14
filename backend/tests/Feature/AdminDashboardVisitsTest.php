<?php

namespace Tests\Feature;

use App\Models\LoginLog;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

/**
 * "Grafik Jumlah Kunjungan User" di Dashboard Admin - dihitung dari
 * login_logs sungguhan (bukan data dummy).
 */
class AdminDashboardVisitsTest extends TestCase
{
    use RefreshDatabase;

    private function logLoginAt(User $user, string $when): void
    {
        LoginLog::create([
            'user_id' => $user->id,
            'ip_address' => '203.0.113.5',
            'user_agent' => 'PHPUnit',
            'logged_in_at' => Carbon::parse($when),
        ]);
    }

    public function test_endpoint_butuh_admin(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user, 'sanctum')
            ->getJson('/api/admin/dashboard/visits')
            ->assertForbidden();
    }

    public function test_menghitung_total_dan_user_unik_per_hari_7_hari_terakhir(): void
    {
        Carbon::setTestNow(Carbon::parse('2026-10-14 12:00:00'));

        $admin = User::factory()->admin()->create();
        $alice = User::factory()->create();
        $bob = User::factory()->create();

        // Hari ini: 2 login (alice & bob) - 2 total, 2 unik.
        $this->logLoginAt($alice, '2026-10-14 08:00:00');
        $this->logLoginAt($bob, '2026-10-14 09:00:00');
        // Kemarin: alice login 2x - 2 total, 1 unik.
        $this->logLoginAt($alice, '2026-10-13 08:00:00');
        $this->logLoginAt($alice, '2026-10-13 10:00:00');
        // 10 hari lalu: di luar jendela 7 hari, tidak boleh ikut terhitung.
        $this->logLoginAt($alice, '2026-10-04 08:00:00');

        $response = $this->actingAs($admin, 'sanctum')
            ->getJson('/api/admin/dashboard/visits?period=weekly')
            ->assertOk()
            ->assertJsonPath('data.period', 'weekly')
            ->assertJsonCount(7, 'data.labels')
            ->assertJsonCount(7, 'data.total_visits')
            ->assertJsonCount(7, 'data.unique_users');

        $totals = $response->json('data.total_visits');
        $unique = $response->json('data.unique_users');

        // Bucket terakhir (hari ini) dan kedua-terakhir (kemarin).
        $this->assertSame(2, $totals[6]);
        $this->assertSame(2, $unique[6]);
        $this->assertSame(2, $totals[5]);
        $this->assertSame(1, $unique[5]);

        // Total login dalam jendela 7 hari = 4 (login 10 hari lalu TIDAK ikut).
        $this->assertSame(4, array_sum($totals));

        Carbon::setTestNow();
    }

    public function test_period_monthly_mengembalikan_30_bucket_harian(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin, 'sanctum')
            ->getJson('/api/admin/dashboard/visits?period=monthly')
            ->assertOk()
            ->assertJsonPath('data.period', 'monthly')
            ->assertJsonCount(30, 'data.labels');
    }

    public function test_period_yearly_mengembalikan_12_bucket_bulanan(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin, 'sanctum')
            ->getJson('/api/admin/dashboard/visits?period=yearly')
            ->assertOk()
            ->assertJsonPath('data.period', 'yearly')
            ->assertJsonCount(12, 'data.labels');
    }

    public function test_summary_puncak_dan_rata_rata_dihitung_benar(): void
    {
        Carbon::setTestNow(Carbon::parse('2026-10-14 12:00:00'));

        $admin = User::factory()->admin()->create();
        $alice = User::factory()->create();
        $bob = User::factory()->create();
        $carol = User::factory()->create();

        // Hari ini: 3 login - puncak jendela 7 hari.
        $this->logLoginAt($alice, '2026-10-14 08:00:00');
        $this->logLoginAt($bob, '2026-10-14 09:00:00');
        $this->logLoginAt($carol, '2026-10-14 10:00:00');

        $response = $this->actingAs($admin, 'sanctum')
            ->getJson('/api/admin/dashboard/visits?period=weekly')
            ->assertOk();

        $this->assertSame(3, $response->json('data.summary.peak_value'));
        $this->assertNotNull($response->json('data.summary.peak_label'));
        $this->assertEqualsWithDelta(3 / 7, $response->json('data.summary.average'), 0.1);
    }

    public function test_tanpa_login_sama_sekali_tidak_error(): void
    {
        $admin = User::factory()->admin()->create();

        $response = $this->actingAs($admin, 'sanctum')
            ->getJson('/api/admin/dashboard/visits?period=weekly')
            ->assertOk();

        $this->assertSame(array_fill(0, 7, 0), $response->json('data.total_visits'));
        $this->assertNull($response->json('data.summary.peak_label'));
        $this->assertNull($response->json('data.summary.trend_pct'));
    }
}
