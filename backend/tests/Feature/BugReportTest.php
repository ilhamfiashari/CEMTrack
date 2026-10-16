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

        $this->actingAs($user)
            ->post('/api/bug-reports', $this->payload(['screenshot' => $webp]))
            ->assertCreated();

        $tooBig = UploadedFile::fake()->create('big.png', 6 * 1024, 'image/png');
        $this->actingAs($user)
            ->post('/api/bug-reports', $this->payload(['screenshot' => $tooBig]))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['screenshot']);
    }
}
