<?php

namespace Tests\Feature;

use App\Models\BugReport;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminBugReportTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;
    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->admin()->create();
        $this->user = User::factory()->create();
    }

    private function report(array $overrides = []): BugReport
    {
        $type = $overrides['type'] ?? 'bug';

        return BugReport::create(array_merge([
            'user_id' => $this->user->id,
            'report_code' => BugReport::generateReportCode($type),
            'type' => $type,
            'category' => 'display',
            'page' => 'home',
            'title' => 'Tombol simpan tidak berfungsi',
            'description' => 'Deskripsi.',
            'allow_contact' => true,
            'status' => 'new',
            'priority' => 'medium',
        ], $overrides));
    }

    public function test_regular_user_cannot_access_admin_bug_reports(): void
    {
        $this->report();

        $this->actingAs($this->user)
            ->getJson('/api/admin/bug-reports')
            ->assertForbidden();
    }

    public function test_admin_can_list_and_filter_reports(): void
    {
        $this->report(['type' => 'bug', 'title' => 'Bug A']);
        $this->report(['type' => 'feature', 'title' => 'Feature A']);
        $this->report(['type' => 'bug', 'title' => 'Bug B', 'status' => 'done']);

        $response = $this->actingAs($this->admin)->getJson('/api/admin/bug-reports');
        $response->assertOk();
        $this->assertCount(3, $response->json('data'));
        $this->assertSame(3, $response->json('pagination.total'));

        $byType = $this->actingAs($this->admin)
            ->getJson('/api/admin/bug-reports?type=feature');
        $byType->assertOk();
        $this->assertCount(1, $byType->json('data'));
        $this->assertSame('Feature A', $byType->json('data.0.title'));

        $byStatus = $this->actingAs($this->admin)
            ->getJson('/api/admin/bug-reports?status=done');
        $byStatus->assertOk();
        $this->assertCount(1, $byStatus->json('data'));

        $bySearch = $this->actingAs($this->admin)
            ->getJson('/api/admin/bug-reports?q=Bug+A');
        $bySearch->assertOk();
        $this->assertCount(1, $bySearch->json('data'));
        $this->assertSame('Bug A', $bySearch->json('data.0.title'));

        // Reporter diikutkan di payload (dipakai kolom "Pelapor" di tabel admin).
        $this->assertSame($this->user->name, $byType->json('data.0.reporter.name'));
    }

    public function test_admin_can_fetch_stats_summary(): void
    {
        $this->report(['type' => 'bug']);
        $this->report(['type' => 'feature']);
        $this->report(['type' => 'bug', 'status' => 'done']);

        $response = $this->actingAs($this->admin)->getJson('/api/admin/bug-reports/stats');

        $response->assertOk();
        $data = $response->json('data');
        $this->assertSame(3, $data['total']['count']);
        $this->assertSame(2, $data['bug']['count']);
        $this->assertSame(1, $data['feature']['count']);
        $this->assertCount(2, $data['type_breakdown']);
        $this->assertCount(5, $data['status_breakdown']);
        $this->assertCount(3, $data['recent']);
    }

    public function test_admin_can_update_status_and_priority(): void
    {
        $report = $this->report();

        $response = $this->actingAs($this->admin)
            ->patchJson("/api/admin/bug-reports/{$report->id}", [
                'status' => 'in_progress',
                'priority' => 'high',
            ]);

        $response->assertOk();
        $response->assertJsonPath('data.status', 'in_progress');
        $response->assertJsonPath('data.priority', 'high');
        $this->assertSame('in_progress', $report->fresh()->status);
        $this->assertSame('high', $report->fresh()->priority);
    }

    public function test_admin_can_reply_with_a_note_visible_to_the_reporter(): void
    {
        $report = $this->report();

        $response = $this->actingAs($this->admin)
            ->patchJson("/api/admin/bug-reports/{$report->id}", [
                'admin_note' => 'Sedang ditinjau oleh tim pengembang.',
            ]);

        $response->assertOk();
        $response->assertJsonPath('data.admin_note', 'Sedang ditinjau oleh tim pengembang.');
        $this->assertNotNull($response->json('data.admin_note_at'));

        $mine = $this->actingAs($this->user)->getJson('/api/bug-reports/me');
        $this->assertSame('Sedang ditinjau oleh tim pengembang.', $mine->json('data.0.admin_note'));
    }

    public function test_clearing_admin_note_sets_it_back_to_null(): void
    {
        $report = $this->report(['admin_note' => 'Catatan lama', 'admin_note_at' => now()]);

        $response = $this->actingAs($this->admin)
            ->patchJson("/api/admin/bug-reports/{$report->id}", ['admin_note' => '']);

        $response->assertOk();
        $this->assertNull($response->json('data.admin_note'));
        $this->assertNull($response->json('data.admin_note_at'));
    }

    public function test_update_rejects_invalid_status_and_empty_payload(): void
    {
        $report = $this->report();

        $this->actingAs($this->admin)
            ->patchJson("/api/admin/bug-reports/{$report->id}", ['status' => 'not-a-status'])
            ->assertStatus(422);

        $this->actingAs($this->admin)
            ->patchJson("/api/admin/bug-reports/{$report->id}", [])
            ->assertStatus(422);
    }

    public function test_update_on_missing_report_returns_404(): void
    {
        $this->actingAs($this->admin)
            ->patchJson('/api/admin/bug-reports/999999', ['status' => 'done'])
            ->assertNotFound();
    }

    public function test_export_returns_csv_matching_filters(): void
    {
        $this->report(['type' => 'bug', 'title' => 'Bug Export']);
        $this->report(['type' => 'feature', 'title' => 'Feature Export']);

        $response = $this->actingAs($this->admin)
            ->get('/api/admin/bug-reports/export?type=bug');

        $response->assertOk();
        $response->assertHeader('Content-Type', 'text/csv; charset=UTF-8');
        $content = $response->streamedContent();
        $this->assertStringContainsString('Bug Export', $content);
        $this->assertStringNotContainsString('Feature Export', $content);
    }
}
