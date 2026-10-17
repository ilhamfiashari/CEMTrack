<?php

namespace Tests\Feature;

use App\Models\ActivityLog;
use App\Models\BugReport;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class BugReportTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    private function payload(array $overrides = []): array
    {
        return array_merge([
            'type' => 'bug',
            'category' => 'display',
            'page' => 'home',
            'title' => 'Tombol simpan tidak berfungsi',
            'description' => 'Tombol tidak merespon saat ditekan.',
            'allow_contact' => 'true',
        ], $overrides);
    }

    public function test_guest_cannot_submit_a_bug_report(): void
    {
        $this->postJson('/api/bug-reports', $this->payload())
            ->assertUnauthorized();
    }

    public function test_user_can_submit_a_bug_report_with_screenshot(): void
    {
        $user = User::factory()->create();
        $screenshot = UploadedFile::fake()->image('screenshot.png', 10, 10);

        $response = $this->actingAs($user)
            ->post('/api/bug-reports', $this->payload(['screenshot' => $screenshot]));

        $response->assertCreated();
        $response->assertJsonPath('data.type', 'bug');
        $response->assertJsonPath('data.allow_contact', true);

        $report = BugReport::first();
        $this->assertNotNull($report);
        $this->assertSame($user->id, $report->user_id);
        $this->assertMatchesRegularExpression('/^BUG-\d{6}-\d{2}$/', $report->report_code);
        $this->assertNotNull($report->screenshot);
        Storage::disk('public')->assertExists(substr($report->screenshot, strlen('/storage/')));

        $this->assertDatabaseHas('activity_logs', [
            'user_id' => $user->id,
            'type' => ActivityLog::TYPE_BUG_REPORT,
        ]);
    }

    public function test_user_can_submit_a_feature_suggestion_without_screenshot(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->postJson('/api/bug-reports', $this->payload([
            'type' => 'feature',
            'category' => 'new_feature',
            'title' => 'Tambahkan mode offline',
            'allow_contact' => 'false',
        ]));

        $response->assertCreated();
        $response->assertJsonPath('data.type', 'feature');
        $response->assertJsonPath('data.allow_contact', false);
        $response->assertJsonPath('data.screenshot', null);
    }

    public function test_allow_contact_accepts_multipart_boolean_strings(): void
    {
        // FormData.fromMap() di sisi Flutter mengirim bool sebagai literal
        // string "true"/"false" - Laravel's bawaan 'boolean' rule menolak
        // bentuk ini (cuma menerima true/false/1/0/"1"/"0"), jadi ini
        // mengunci perilaku yang sudah diperbaiki secara eksplisit.
        $user = User::factory()->create();

        $this->actingAs($user)
            ->postJson('/api/bug-reports', $this->payload(['allow_contact' => 'false']))
            ->assertCreated()
            ->assertJsonPath('data.allow_contact', false);
    }

    public function test_validation_rejects_missing_required_fields(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->postJson('/api/bug-reports', []);

        $response->assertStatus(422);
        $response->assertJsonValidationErrors([
            'type', 'category', 'page', 'title', 'description', 'allow_contact',
        ]);
    }

    public function test_validation_rejects_invalid_type(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)
            ->postJson('/api/bug-reports', $this->payload(['type' => 'not-a-real-type']))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['type']);
    }

    public function test_screenshot_accepts_webp_up_to_5mb_and_rejects_oversized_files(): void
    {
        $user = User::factory()->create();

        // UploadedFile::fake()->create() tidak menghasilkan byte gambar
        // sungguhan (gagal lolos getimagesize() di PhotoUpload::rules()) -
        // pakai ->image() yang memang membuat PNG asli, cuma diberi nama
        // .webp untuk menguji jalur validasi ekstensi/MIME WEBP.
        $webp = UploadedFile::fake()->image('screenshot.webp', 10, 10);

        $created = $this->actingAs($user)
            ->post('/api/bug-reports', $this->payload(['screenshot' => $webp]));
        $created->assertCreated();

        // Regresi: route /media/{directory}/{filename} sebelumnya menolak
        // ekstensi .webp lewat constraint regex-nya sendiri (terlepas dari
        // isi file aslinya), dan direktori 'bug-reports' belum ada di
        // whitelist - keduanya membuat thumbnail screenshot di halaman admin
        // 404 walau filenya tersimpan dengan benar.
        $path = $created->json('data.screenshot');
        $this->withHeader('Origin', 'http://localhost:5001')
            ->get(str_replace('/storage/', '/api/media/', $path))
            ->assertOk();

        $tooBig = UploadedFile::fake()->create('big.png', 6 * 1024, 'image/png');
        $this->actingAs($user)
            ->post('/api/bug-reports', $this->payload(['screenshot' => $tooBig]))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['screenshot']);
    }

    public function test_user_can_list_their_own_reports_with_summary(): void
    {
        $user = User::factory()->create();
        $other = User::factory()->create();

        $this->actingAs($user)->postJson('/api/bug-reports', $this->payload());
        $this->actingAs($other)->postJson('/api/bug-reports', $this->payload(['title' => 'Punya orang lain']));

        $response = $this->actingAs($user)->getJson('/api/bug-reports/me');

        $response->assertOk();
        $this->assertCount(1, $response->json('data'));
        $this->assertSame('Tombol simpan tidak berfungsi', $response->json('data.0.title'));
        $this->assertSame(1, $response->json('summary.total'));
        $this->assertSame(0, $response->json('summary.in_progress'));
        $this->assertSame(0, $response->json('summary.done'));
    }

    public function test_my_reports_filters_by_status_and_search_but_summary_ignores_filters(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user)->postJson('/api/bug-reports', $this->payload(['title' => 'Bug pertama']));
        $this->actingAs($user)->postJson('/api/bug-reports', $this->payload(['title' => 'Bug kedua']));

        $reportId = BugReport::where('title', 'Bug kedua')->firstOrFail()->id;
        $this->admin()->patchJson("/api/admin/bug-reports/{$reportId}", ['status' => 'done']);

        $byStatus = $this->actingAs($user)->getJson('/api/bug-reports/me?status=done');
        $byStatus->assertOk();
        $this->assertCount(1, $byStatus->json('data'));
        $this->assertSame('Bug kedua', $byStatus->json('data.0.title'));
        // Ringkasan tetap menghitung SEMUA laporan user, bukan hasil filter.
        $this->assertSame(2, $byStatus->json('summary.total'));
        $this->assertSame(1, $byStatus->json('summary.done'));

        $bySearch = $this->actingAs($user)->getJson('/api/bug-reports/me?q=pertama');
        $this->assertCount(1, $bySearch->json('data'));
        $this->assertSame('Bug pertama', $bySearch->json('data.0.title'));
    }

    public function test_my_reports_shows_admin_note_once_admin_replies(): void
    {
        $user = User::factory()->create();
        $this->actingAs($user)->postJson('/api/bug-reports', $this->payload());
        $reportId = BugReport::firstOrFail()->id;

        $this->admin()->patchJson("/api/admin/bug-reports/{$reportId}", [
            'status' => 'in_review',
            'admin_note' => 'Sedang ditinjau oleh tim pengembang.',
        ]);

        $response = $this->actingAs($user)->getJson('/api/bug-reports/me');
        $response->assertOk();
        $this->assertSame('in_review', $response->json('data.0.status'));
        $this->assertSame('Sedang ditinjau oleh tim pengembang.', $response->json('data.0.admin_note'));
        $this->assertNotNull($response->json('data.0.admin_note_at'));
    }

    private function admin()
    {
        return $this->actingAs(User::factory()->admin()->create());
    }
}
