<?php

namespace Tests\Feature;

use App\Models\UploadEndpointSetting;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class AdminUploadSettingsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    public function test_regular_user_cannot_access_upload_settings(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->getJson('/api/admin/upload-settings')->assertForbidden();
        $this->actingAs($user)
            ->patchJson('/api/admin/upload-settings/profile_photo', ['is_active' => true])
            ->assertForbidden();
    }

    public function test_admin_can_list_seeded_endpoints_with_summary(): void
    {
        $admin = User::factory()->admin()->create();

        $response = $this->actingAs($admin)->getJson('/api/admin/upload-settings');

        $response->assertOk();
        $this->assertCount(4, $response->json('data'));
        $this->assertSame(4, $response->json('summary.total'));
        $this->assertSame(2, $response->json('summary.admin'));
        $this->assertSame(3, $response->json('summary.user'));
        $this->assertSame(4, $response->json('summary.active_rules'));
        $this->assertSame(
            ['jpg', 'jpeg', 'png', 'webp'],
            $response->json('constraints.supported_extensions'),
        );
    }

    public function test_admin_can_update_allowed_extensions_and_max_size(): void
    {
        $admin = User::factory()->admin()->create();

        $response = $this->actingAs($admin)->patchJson('/api/admin/upload-settings/profile_photo', [
            'allowed_extensions' => ['png', 'webp'],
            'max_bytes' => 2 * 1024 * 1024,
            'is_active' => true,
        ]);

        $response->assertOk();
        $this->assertSame(['png', 'webp'], $response->json('data.allowed_extensions'));
        $this->assertSame(2 * 1024 * 1024, $response->json('data.max_bytes'));

        $this->assertDatabaseHas('activity_logs', [
            'user_id' => $admin->id,
            'type' => 'upload_settings_change',
        ]);
    }

    public function test_update_rejects_unsupported_extension_and_out_of_range_size(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)
            ->patchJson('/api/admin/upload-settings/profile_photo', [
                // 'pdf' bukan format yang bisa diverifikasi PhotoUpload
                // (hanya jpg/jpeg/png/webp) - harus ditolak di sini, bukan
                // diam-diam diterima lalu gagal aneh saat divalidasi nanti.
                'allowed_extensions' => ['pdf'],
                'max_bytes' => 1024 * 1024,
                'is_active' => true,
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['allowed_extensions.0']);

        $this->actingAs($admin)
            ->patchJson('/api/admin/upload-settings/profile_photo', [
                'allowed_extensions' => ['png'],
                'max_bytes' => UploadEndpointSetting::GLOBAL_MAX_BYTES + 1,
                'is_active' => true,
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['max_bytes']);

        $this->actingAs($admin)
            ->patchJson('/api/admin/upload-settings/profile_photo', [
                'allowed_extensions' => ['png'],
                'max_bytes' => UploadEndpointSetting::GLOBAL_MIN_BYTES - 1,
                'is_active' => true,
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['max_bytes']);
    }

    public function test_update_on_missing_endpoint_returns_404(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)
            ->patchJson('/api/admin/upload-settings/not-a-real-key', [
                'allowed_extensions' => ['png'],
                'max_bytes' => 1024 * 1024,
                'is_active' => true,
            ])
            ->assertNotFound();
    }

    public function test_narrowed_extensions_are_actually_enforced_on_the_real_endpoint(): void
    {
        $admin = User::factory()->admin()->create();
        $this->actingAs($admin)->patchJson('/api/admin/upload-settings/profile_photo', [
            'allowed_extensions' => ['webp'],
            'max_bytes' => 1024 * 1024,
            'is_active' => true,
        ])->assertOk();

        $user = User::factory()->create();
        $png = UploadedFile::fake()->image('photo.png', 10, 10);

        // PNG sekarang di luar daftar yang diizinkan (cuma webp) - harus
        // ditolak walau PNG itu sendiri gambar yang sah.
        $this->actingAs($user)
            ->postJson('/api/user', ['name' => $user->name, 'photo' => $png])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('photo');
    }

    public function test_lowered_max_size_is_actually_enforced_on_the_real_endpoint(): void
    {
        $admin = User::factory()->admin()->create();
        $this->actingAs($admin)->patchJson('/api/admin/upload-settings/bug_report_screenshot', [
            'allowed_extensions' => ['jpg', 'jpeg', 'png', 'webp'],
            'max_bytes' => UploadEndpointSetting::GLOBAL_MIN_BYTES,
            'is_active' => true,
        ])->assertOk();

        $user = User::factory()->create();
        // UploadedFile::fake()->image() menghasilkan file PNG asli yang
        // sangat kecil (puluhan byte) - beri padding null byte setelahnya
        // (diabaikan parser PNG) supaya ukurannya sungguhan melebihi batas
        // minimum global (10KB) yang baru saja disetel sebagai batas
        // endpoint ini.
        $rawImage = UploadedFile::fake()->image('screenshot.png', 20, 20);
        $contents = file_get_contents($rawImage->getRealPath());
        $padded = $contents.str_repeat("\0", UploadEndpointSetting::GLOBAL_MIN_BYTES - strlen($contents) + 1);
        $image = UploadedFile::fake()->createWithContent('screenshot.png', $padded);

        $this->actingAs($user)
            ->post('/api/bug-reports', [
                'type' => 'bug',
                'category' => 'display',
                'page' => 'home',
                'title' => 'Judul',
                'description' => 'Deskripsi laporan.',
                'allow_contact' => 'true',
                'screenshot' => $image,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('screenshot');
    }

    public function test_disabling_an_endpoint_blocks_file_but_not_the_rest_of_the_request(): void
    {
        $admin = User::factory()->admin()->create();
        $this->actingAs($admin)->patchJson('/api/admin/upload-settings/vehicle_photo_user', [
            'allowed_extensions' => ['jpg', 'jpeg', 'png'],
            'max_bytes' => 1024 * 1024,
            'is_active' => false,
        ])->assertOk();

        $user = User::factory()->create();
        $fields = [
            'vehicle_name' => 'Avanza', 'fuel_type' => 'Bensin', 'year' => 2025,
            'engine_capacity' => 1500, 'status' => 'aktif', 'plate_number' => 'B1234XYZ',
        ];

        // Dengan foto - ditolak karena endpoint dinonaktifkan.
        $withPhoto = $this->actingAs($user)->post('/api/vehicles', $fields + [
            'photo' => UploadedFile::fake()->image('photo.png', 10, 10),
        ]);
        $withPhoto->assertUnprocessable()->assertJsonValidationErrors('photo');
        $this->assertStringContainsString('dinonaktifkan', $withPhoto->json('errors.photo.0'));

        // Tanpa foto - field ini nullable, jadi permintaan TETAP berhasil;
        // menonaktifkan endpoint tidak boleh mematikan seluruh fitur
        // tambah kendaraan, cuma bagian unggah fotonya.
        $this->actingAs($user)->postJson('/api/vehicles', $fields)->assertCreated();
    }

    public function test_admin_vehicle_photo_endpoint_is_governed_by_its_own_setting(): void
    {
        $admin = User::factory()->admin()->create();
        $owner = User::factory()->create();
        $vehicle = Vehicle::factory()->for($owner)->create();

        $this->actingAs($admin)->patchJson('/api/admin/upload-settings/vehicle_photo_admin', [
            'allowed_extensions' => ['webp'],
            'max_bytes' => 1024 * 1024,
            'is_active' => true,
        ])->assertOk();

        // vehicle_photo_user TETAP jpg/jpeg/png (tidak ikut berubah) -
        // membuktikan tiap endpoint punya pengaturan sendiri-sendiri.
        $this->assertSame(
            ['jpg', 'jpeg', 'png'],
            UploadEndpointSetting::where('key', 'vehicle_photo_user')->first()->allowed_extensions,
        );

        $png = UploadedFile::fake()->image('photo.png', 10, 10);
        $this->actingAs($admin)
            ->post("/api/admin/vehicles/{$vehicle->id}", [
                'vehicle_name' => $vehicle->vehicle_name,
                'fuel_type' => $vehicle->fuel_type,
                'year' => $vehicle->year,
                'engine_capacity' => $vehicle->engine_capacity,
                'status' => $vehicle->status,
                'plate_number' => $vehicle->plate_number,
                'photo' => $png,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('photo');
    }
}
