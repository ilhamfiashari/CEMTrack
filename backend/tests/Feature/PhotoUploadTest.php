<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\Vehicle;
use App\Support\PhotoUpload;
use Illuminate\Filesystem\FilesystemAdapter;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Mockery;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class PhotoUploadTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    public static function photoTypes(): array
    {
        return [['jpg', 'image/jpeg'], ['png', 'image/png']];
    }

    private function photo(string $extension, int $bytes = PhotoUpload::MAX_BYTES - 1): UploadedFile
    {
        $image = UploadedFile::fake()->image('photo.'.$extension, 10, 10);
        $contents = file_get_contents($image->getRealPath());

        // Gunakan ukuran byte sebenarnya, bukan hanya sizeToReport milik
        // fake upload. JPEG/PNG mengabaikan padding setelah akhir gambar.
        return UploadedFile::fake()->createWithContent(
            'photo.'.$extension,
            $contents.str_repeat("\0", max(0, $bytes - strlen($contents))),
        );
    }

    private function assertPhotoReadable(string $photo, string $mime): void
    {
        Storage::disk('public')->assertExists(substr($photo, strlen('/storage/')));
        $response = $this->withHeader('Origin', 'http://localhost:5001')
            ->get(str_replace('/storage/', '/api/media/', $photo));

        $response->assertOk()
            ->assertHeader('Content-Type', $mime)
            ->assertHeader('Access-Control-Allow-Origin', '*')
            ->assertHeader('X-Content-Type-Options', 'nosniff');
        // Padding setelah akhir gambar dibuang saat disimpan (ImageMetadata).
        $stored = (string) file_get_contents($response->baseResponse->getFile()->getPathname());
        $this->assertLessThan(PhotoUpload::MAX_BYTES - 1, strlen($stored));
        $this->assertSame([10, 10], array_slice((array) getimagesizefromstring($stored), 0, 2));
    }

    #[DataProvider('photoTypes')]
    public function test_profile_upload_is_readable_and_replacement_is_immediately_returned(string $extension, string $mime): void
    {
        $user = User::factory()->create();
        $this->actingAs($user);
        $first = $this->post('/api/user', ['name' => $user->name, 'photo' => $this->photo($extension)])
            ->assertOk()->json('data.photo');
        $this->assertPhotoReadable($first, $mime);

        $second = $this->post('/api/user', ['name' => $user->name, 'photo' => $this->photo($extension)])
            ->assertOk()->json('data.photo');

        $this->assertNotSame($first, $second);
        $this->assertSame($second, $user->fresh()->photo);
        $this->getJson('/api/user')->assertOk()->assertJsonPath('photo', $second);
        $this->assertPhotoReadable($second, $mime);
    }

    #[DataProvider('photoTypes')]
    public function test_vehicle_upload_is_readable_and_list_and_detail_show_replacement(string $extension, string $mime): void
    {
        $user = User::factory()->create();
        $this->actingAs($user);
        $fields = [
            'vehicle_name' => 'Avanza', 'fuel_type' => 'Bensin', 'year' => 2025,
            'engine_capacity' => 1500, 'fuel_consumption' => 14,
            'status' => 'aktif', 'plate_number' => 'B1521XYZ',
        ];
        $created = $this->post('/api/vehicles', $fields + ['photo' => $this->photo($extension)])
            ->assertCreated()->json('data');
        $this->assertPhotoReadable($created['photo'], $mime);

        $second = $this->post('/api/vehicles/'.$created['id'], $fields + ['photo' => $this->photo($extension)])
            ->assertOk()->json('data.photo');

        $this->assertNotSame($created['photo'], $second);
        $this->getJson('/api/vehicles/'.$created['id'])->assertOk()->assertJsonPath('data.photo', $second);
        $this->getJson('/api/vehicles')->assertOk()->assertJsonPath('data.0.photo', $second);
        $this->assertPhotoReadable($second, $mime);
    }

    #[DataProvider('photoTypes')]
    public function test_images_at_or_above_one_mb_are_rejected_without_changing_saved_photos(string $extension, string $mime): void
    {
        $user = User::factory()->create(['photo' => '/storage/users/old.png']);
        $vehicle = Vehicle::factory()->for($user)->create(['photo' => '/storage/vehicles/old.png']);
        $this->actingAs($user);
        $fields = $vehicle->only(['vehicle_name', 'fuel_type', 'year', 'engine_capacity', 'status', 'plate_number']);

        foreach ([PhotoUpload::MAX_BYTES, PhotoUpload::MAX_BYTES + 1] as $size) {
            $this->postJson('/api/user', ['name' => $user->name, 'photo' => $this->photo($extension, $size)])
                ->assertUnprocessable()->assertJsonValidationErrors('photo');
            $this->postJson('/api/vehicles/'.$vehicle->id, $fields + ['photo' => $this->photo($extension, $size)])
                ->assertUnprocessable()->assertJsonValidationErrors('photo');
        }

        $this->assertSame('/storage/users/old.png', $user->fresh()->photo);
        $this->assertSame('/storage/vehicles/old.png', $vehicle->fresh()->photo);
        $this->assertSame([], Storage::disk('public')->allFiles());
    }

    public function test_failed_storage_cannot_return_upload_success(): void
    {
        $user = User::factory()->create(['photo' => '/storage/users/old.png']);
        $photo = $this->photo('png');
        $disk = Mockery::mock(FilesystemAdapter::class);
        $disk->shouldReceive('put')->once()->with(Mockery::pattern('#^users/#'), Mockery::type('string'))->andReturn(false);
        Storage::shouldReceive('disk')->with('public')->andReturn($disk);

        $this->actingAs($user)->postJson('/api/user', ['name' => $user->name, 'photo' => $photo])
            ->assertStatus(500);
        $this->assertSame('/storage/users/old.png', $user->fresh()->photo);
    }

    public function test_file_with_image_extension_but_invalid_content_is_rejected(): void
    {
        $user = User::factory()->create(['photo' => '/storage/users/old.png']);
        $vehicle = Vehicle::factory()->for($user)->create(['photo' => '/storage/vehicles/old.png']);
        $this->actingAs($user);
        $fields = $vehicle->only(['vehicle_name', 'fuel_type', 'year', 'engine_capacity', 'status', 'plate_number']);
        foreach (['jpg', 'png'] as $extension) {
            $photo = UploadedFile::fake()->createWithContent('fake.'.$extension, 'not an image');
            $this->postJson('/api/user', ['name' => $user->name, 'photo' => $photo])
                ->assertUnprocessable()->assertJsonValidationErrors('photo');
            $this->postJson('/api/vehicles/'.$vehicle->id, $fields + ['photo' => $photo])
                ->assertUnprocessable()->assertJsonValidationErrors('photo');
        }
        $this->assertSame('/storage/users/old.png', $user->fresh()->photo);
        $this->assertSame('/storage/vehicles/old.png', $vehicle->fresh()->photo);
    }

    public function test_acceptance_is_governed_by_real_file_content_not_the_claimed_filename(): void
    {
        // Mengunci model keamanannya secara eksplisit: file JPEG ASLI yang
        // diberi nama "spoof.png" tetap DITERIMA - karena isinya memang
        // gambar JPEG sungguhan (JPEG ada di daftar format yang diizinkan),
        // dan sistem ini sama sekali tidak percaya nama file klien untuk
        // keputusan apa pun (disimpan dengan nama acak via putFile(), dan
        // disajikan kembali dengan Content-Type hasil deteksi isi file
        // sungguhan lewat MediaController - bukan dari ekstensi/nama file).
        // Kebalikannya (file BUKAN gambar/format tidak didukung, apa pun
        // nama filenya) sudah dikunci oleh test di atas.
        $user = User::factory()->create();
        $this->actingAs($user);

        $realJpeg = UploadedFile::fake()->image('real.jpg', 10, 10);
        $jpegBytes = file_get_contents($realJpeg->getRealPath());
        $spoofed = UploadedFile::fake()->createWithContent('spoof.png', $jpegBytes);

        $photo = $this->postJson('/api/user', ['name' => $user->name, 'photo' => $spoofed])
            ->assertOk()->json('data.photo');

        Storage::disk('public')->assertExists(substr($photo, strlen('/storage/')));
        $this->withHeader('Origin', 'http://localhost:5001')
            ->get(str_replace('/storage/', '/api/media/', $photo))
            ->assertOk()->assertHeader('Content-Type', 'image/jpeg');
    }

    public function test_file_with_unsupported_image_format_is_rejected_regardless_of_extension(): void
    {
        // GIF adalah gambar sungguhan yang valid (getimagesize() TETAP
        // mengenalinya) tapi bukan format yang didukung aplikasi ini (hanya
        // JPG/PNG/WEBP) - memastikan signature mentahnya ikut diperiksa,
        // bukan cuma "apakah ini gambar APA SAJA".
        $user = User::factory()->create(['photo' => '/storage/users/old.png']);
        $this->actingAs($user);

        // GIF89a minimal 1x1 piksel, valid secara struktur untuk getimagesize().
        $gifBytes = base64_decode('R0lGODlhAQABAIAAAAAAAP///ywAAAAAAQABAAACAUwAOw==');
        $disguised = UploadedFile::fake()->createWithContent('photo.png', $gifBytes);

        $this->postJson('/api/user', ['name' => $user->name, 'photo' => $disguised])
            ->assertUnprocessable()->assertJsonValidationErrors('photo');
        $this->assertSame('/storage/users/old.png', $user->fresh()->photo);
    }

    public function test_media_route_does_not_serve_private_files_or_non_images(): void
    {
        Storage::disk('public')->put('users/payload.png', 'not an image');
        $this->get('/api/media/users/payload.png')->assertNotFound();
        $this->get('/api/media/users/config.php')->assertNotFound();
        $this->get('/api/media/private/secret.png')->assertNotFound();
        $this->get('/api/media/users/missing.png')->assertNotFound();
    }
}
