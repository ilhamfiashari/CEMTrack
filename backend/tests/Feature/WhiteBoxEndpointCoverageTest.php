<?php

namespace Tests\Feature;

use App\Models\About;
use App\Models\ChemTracking;
use App\Models\EmissionInsight;
use App\Models\Question;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\URL;
use Tests\TestCase;

class WhiteBoxEndpointCoverageTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create();
        $this->admin = User::factory()->admin()->create();
    }

    public function test_admin_can_publish_and_user_can_read_about_and_emission_insight(): void
    {
        $initialAboutCount = About::count();
        $initialInsightCount = EmissionInsight::count();

        $this->actingAs($this->user)->getJson('/api/about')
            ->assertSuccessful();
        $this->actingAs($this->user)->getJson('/api/emission-insight')
            ->assertSuccessful();

        $this->actingAs($this->admin)->postJson('/api/admin/about', [
            'appName' => 'CEMTrack',
            'version' => '1.0.0',
            'description' => 'Pelacak emisi',
        ])->assertSuccessful()->assertJsonPath('data.app_name', 'CEMTrack');

        $this->actingAs($this->admin)->postJson('/api/admin/emission-insight', [
            'title' => 'Kurangi idle',
            'description' => 'Matikan mesin saat berhenti lama.',
        ])->assertSuccessful()->assertJsonPath('data.title', 'Kurangi idle');

        $this->assertDatabaseCount((new About)->getTable(), $initialAboutCount + 1);
        $this->assertDatabaseCount((new EmissionInsight)->getTable(), $initialInsightCount + 1);
        $this->actingAs($this->user)->getJson('/api/about')
            ->assertJsonPath('data.version', '1.0.0');
        // index() mengembalikan koleksi (daftar), bukan satu objek - jadi
        // strukturnya diperiksa per-elemen lewat '*'.
        $this->actingAs($this->user)->getJson('/api/emission-insight')
            ->assertSuccessful()
            ->assertJsonStructure(['data' => ['*' => ['id', 'title', 'description']]]);
    }

    public function test_content_admin_validation_rejects_incomplete_payloads(): void
    {
        $this->actingAs($this->admin)->postJson('/api/admin/about', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['appName', 'version', 'description']);
        $this->actingAs($this->admin)->postJson('/api/admin/emission-insight', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'description']);
        $this->actingAs($this->admin)->postJson('/api/admin/question', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'description']);
    }

    public function test_admin_can_create_reorder_and_read_faq_items(): void
    {
        $firstId = $this->actingAs($this->admin)->postJson('/api/admin/question', [
            'title' => 'Pertama',
            'description' => 'Jawaban pertama',
        ])->assertSuccessful()->json('data.id');
        $secondId = $this->actingAs($this->admin)->postJson('/api/admin/question', [
            'title' => 'Kedua',
            'description' => 'Jawaban kedua',
        ])->assertSuccessful()->json('data.id');

        $this->actingAs($this->admin)->postJson('/api/admin/question/edit-position', [
            'positions' => [$secondId, $firstId],
        ])->assertSuccessful();

        $this->actingAs($this->user)->getJson('/api/question')
            ->assertSuccessful()
            ->assertJsonPath('data.0.title', 'Kedua')
            ->assertJsonPath('data.1.title', 'Pertama');
        $this->assertSame(1, Question::find($secondId)->position);
    }

    public function test_profile_change_and_notification_list_use_authenticated_user(): void
    {
        $ownVehicle = Vehicle::factory()->for($this->user)->create();
        $ownTracking = ChemTracking::factory()->for($this->user)->for($ownVehicle)->create();
        $otherUser = User::factory()->create();
        $otherVehicle = Vehicle::factory()->for($otherUser)->create();
        ChemTracking::factory()->for($otherUser)->for($otherVehicle)->create();

        $this->actingAs($this->user)->postJson('/api/user', ['name' => 'Nama Baru'])
            ->assertSuccessful()
            ->assertJsonPath('data.name', 'Nama Baru');

        $response = $this->actingAs($this->user)->getJson('/api/notifications')
            ->assertSuccessful()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $ownTracking->id);

        $this->assertSame($ownTracking->id, $response->json('data.0.id'));
    }

    public function test_history_executes_daily_aggregate_and_invalid_period_paths(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)->create();

        $this->actingAs($this->user)->getJson('/api/history?period=daily')
            ->assertSuccessful()
            ->assertJsonPath('period', 'daily')
            ->assertJsonCount(1, 'history_list');

        $this->actingAs($this->user)->getJson('/api/history?period=monthly')
            ->assertSuccessful()
            ->assertJsonPath('period', 'monthly');

        $this->actingAs($this->user)->getJson('/api/history?period=invalid')
            ->assertStatus(400)
            ->assertJsonPath('error', 'Invalid period');
    }

    public function test_vehicle_history_summary_and_detail_enforce_ownership(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create();
        ChemTracking::factory()->for($this->user)->for($vehicle)->create([
            'start_time' => now()->subHour(),
            'end_time' => now(),
        ]);
        $otherVehicle = Vehicle::factory()->create();

        $this->actingAs($this->user)->postJson('/api/vehicle-history-summary', [
            'vehicle_id' => $vehicle->id,
            'period' => 'daily',
        ])->assertSuccessful()
            ->assertJsonPath('vehicle.id', $vehicle->id)
            ->assertJsonCount(1, 'trend_chart.data');

        $this->actingAs($this->user)->getJson(
            "/api/vehicle-history-detail?vehicle_id={$vehicle->id}&per_page=5"
        )->assertSuccessful()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('pagination.total', 1);

        $this->actingAs($this->user)->postJson('/api/vehicle-history-summary', [
            'vehicle_id' => $otherVehicle->id,
        ])->assertStatus(404);
        $this->actingAs($this->user)->getJson(
            "/api/vehicle-history-detail?vehicle_id={$otherVehicle->id}"
        )->assertStatus(404);
    }

    public function test_admin_vehicle_lifecycle_executes_filter_sort_status_trip_update_and_delete_paths(): void
    {
        $vehicle = Vehicle::factory()->for($this->user)->create([
            'vehicle_name' => 'Mobil White Box',
            'plate_number' => 'BE 4242 WB',
        ]);
        ChemTracking::factory()->for($this->user)->for($vehicle)->create();

        $this->actingAs($this->admin)->getJson('/api/admin/vehicles?q=White&sort_by=distance&sort_order=asc')
            ->assertSuccessful()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('sort.applied', 'distance')
            ->assertJsonPath('sort.order', 'asc');

        $this->actingAs($this->admin)->getJson("/api/admin/vehicles/{$vehicle->id}")
            ->assertSuccessful()
            ->assertJsonPath('data.id', $vehicle->id);
        $this->actingAs($this->admin)->getJson("/api/admin/vehicles/{$vehicle->id}/trips")
            ->assertSuccessful()
            ->assertJsonCount(1, 'data');

        $this->actingAs($this->admin)->patchJson("/api/admin/vehicles/{$vehicle->id}/status", [
            'is_active' => false,
        ])->assertSuccessful();
        $this->assertSame('nonaktif', $vehicle->fresh()->status);

        $this->actingAs($this->admin)->postJson("/api/admin/vehicles/{$vehicle->id}", [
            'vehicle_name' => 'Mobil Diperbarui',
            'fuel_type' => 'Solar',
            'year' => 2024,
            'engine_capacity' => 1500,
            'status' => 'aktif',
            'plate_number' => 'BE 4242 WB',
        ])->assertSuccessful()->assertJsonPath('data.vehicle_name', 'Mobil Diperbarui');

        $this->actingAs($this->admin)->deleteJson("/api/admin/vehicles/{$vehicle->id}")
            ->assertSuccessful();
        $this->assertDatabaseMissing('vehicles', ['id' => $vehicle->id]);
    }

    public function test_resend_verification_handles_verified_social_and_unverified_accounts(): void
    {
        Mail::fake();

        $this->actingAsGuest()->postJson('/api/resend-verification', [
            'email' => $this->user->email,
        ])->assertOk();

        $social = User::factory()->create(['password' => null]);
        $this->actingAsGuest()->postJson('/api/resend-verification', [
            'email' => $social->email,
        ])->assertOk();
        Mail::assertNothingSent();

        $unverified = User::factory()->unverified()->create();
        $this->actingAsGuest()->postJson('/api/resend-verification', [
            'email' => $unverified->email,
        ])->assertSuccessful();
        Mail::assertSentCount(1);
    }

    public function test_email_verification_handles_invalid_expired_missing_and_valid_tokens(): void
    {
        $this->get('/verify-email/bukan-token-valid')
            ->assertSuccessful()
            ->assertSee('Link verifikasi tidak valid.');

        $expiredToken = Crypt::encrypt([
            'user_id' => $this->user->id,
            'expires' => now()->subMinute()->timestamp,
        ]);
        $this->get(route('verification.verify', ['token' => $expiredToken]))
            ->assertSuccessful()
            ->assertSee('Link verifikasi sudah kadaluarsa.');

        $missingUserToken = Crypt::encrypt([
            'user_id' => 999999,
            'expires' => now()->addMinute()->timestamp,
        ]);
        $this->get(route('verification.verify', ['token' => $missingUserToken]))
            ->assertSuccessful()
            ->assertSee('Akun tidak ditemukan.');

        $unverified = User::factory()->unverified()->create();
        $validToken = Crypt::encrypt([
            'user_id' => $unverified->id,
            'expires' => now()->addMinute()->timestamp,
        ]);
        $this->get(route('verification.verify', ['token' => $validToken]))
            ->assertSuccessful()
            ->assertSee('telah berhasil diverifikasi.');
        $this->assertNotNull($unverified->fresh()->email_verified_at);
    }

    public function test_signed_password_reset_form_and_update_execute_success_and_failure_paths(): void
    {
        $token = Crypt::encrypt([
            'user_id' => $this->user->id,
            'expires' => now()->addMinute()->timestamp,
        ]);

        $this->get(route('password.reset', ['token' => $token]))->assertForbidden();

        $signedUrl = URL::temporarySignedRoute(
            'password.reset',
            now()->addMinute(),
            ['token' => $token],
        );
        $this->get($signedUrl)->assertSuccessful()->assertViewIs('auth.reset-password');

        $this->from($signedUrl)->post('/password/update', [
            'token' => $token,
            'password' => 'PasswordBaru1!',
            'password_confirmation' => 'PasswordBaru1!',
        ])->assertRedirect($signedUrl)->assertSessionHas('status');

        $this->assertTrue(Hash::check('PasswordBaru1!', $this->user->fresh()->password));

        $this->from($signedUrl)->post('/password/update', [
            'token' => 'token-rusak',
            'password' => 'PasswordLain1!',
            'password_confirmation' => 'PasswordLain1!',
        ])->assertRedirect($signedUrl)->assertSessionHasErrors('token');
    }
}
