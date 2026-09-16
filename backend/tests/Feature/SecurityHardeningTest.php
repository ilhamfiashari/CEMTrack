<?php

namespace Tests\Feature;

use App\Http\Controllers\Api\AuthController;
use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\PersonalAccessToken;
use Tests\TestCase;

/**
 * Kontrol keamanan yang ditambahkan pada audit menyeluruh: pembatasan
 * percobaan OTP, penutupan kebocoran "email ini terdaftar atau tidak",
 * pencabutan sesi lain saat ganti password, dan penjagaan role pada
 * manajemen kendaraan admin.
 */
class SecurityHardeningTest extends TestCase
{
    use RefreshDatabase;

    // ================================================================
    // OTP: batas salah-tebak menempel pada OTP-nya, bukan pada IP
    // ================================================================

    private function seedOtpFor(string $email, string $otp = '123456'): void
    {
        DB::table('password_otps')->insert([
            'email' => $email,
            'otp_hash' => Hash::make($otp),
            'attempts' => 0,
            'expires_at' => now()->addMinutes(15),
            'verified' => false,
            'used' => false,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    public function test_otp_hangus_setelah_beberapa_kali_salah_tebak(): void
    {
        $user = User::factory()->create();
        $this->seedOtpFor($user->email);

        for ($i = 0; $i < AuthController::MAX_OTP_VERIFY_ATTEMPTS; $i++) {
            $this->postJson('/api/verify-otp', [
                'email' => $user->email,
                'otp' => '000000',
            ])->assertStatus(422);
        }

        // Percobaan berikutnya ditolak tanpa mengecek isi OTP sama sekali.
        $this->postJson('/api/verify-otp', [
            'email' => $user->email,
            'otp' => '000000',
        ])->assertStatus(429);
    }

    public function test_otp_yang_sudah_hangus_tidak_bisa_dipakai_walau_tebakannya_benar(): void
    {
        $user = User::factory()->create();
        $this->seedOtpFor($user->email, '654321');

        for ($i = 0; $i < AuthController::MAX_OTP_VERIFY_ATTEMPTS; $i++) {
            $this->postJson('/api/verify-otp', [
                'email' => $user->email,
                'otp' => '000000',
            ]);
        }

        // Inti pertahanannya: penyerang yang akhirnya menemukan angka yang
        // benar pun sudah terlambat.
        $this->postJson('/api/verify-otp', [
            'email' => $user->email,
            'otp' => '654321',
        ])->assertStatus(429);
    }

    public function test_tebakan_yang_benar_tetap_diterima_selama_belum_melewati_batas(): void
    {
        $user = User::factory()->create();
        $this->seedOtpFor($user->email, '654321');

        $this->postJson('/api/verify-otp', [
            'email' => $user->email,
            'otp' => '000000',
        ])->assertStatus(422);

        $this->postJson('/api/verify-otp', [
            'email' => $user->email,
            'otp' => '654321',
        ])->assertSuccessful();
    }

    // ================================================================
    // Email enumeration: jawaban tidak boleh membedakan email terdaftar
    // ================================================================

    public function test_lupa_password_menjawab_sama_untuk_email_terdaftar_dan_tidak(): void
    {
        Mail::fake();

        $user = User::factory()->create();

        $terdaftar = $this->postJson('/api/forgot-password', ['email' => $user->email]);
        $tidakTerdaftar = $this->postJson('/api/forgot-password', ['email' => 'bukan-siapa-siapa@example.com']);

        $this->assertSame($terdaftar->status(), $tidakTerdaftar->status());
        $this->assertSame($terdaftar->json('message'), $tidakTerdaftar->json('message'));
        $terdaftar->assertJsonPath('otp_expires_in_seconds', 60);
    }

    public function test_email_tidak_terdaftar_tidak_membuat_baris_otp(): void
    {
        Mail::fake();

        $this->postJson('/api/forgot-password', ['email' => 'bukan-siapa-siapa@example.com'])
            ->assertSuccessful();

        $this->assertDatabaseCount('password_otps', 0);
        Mail::assertNothingSent();
    }

    public function test_permintaan_otp_untuk_satu_email_dibatasi(): void
    {
        Mail::fake();

        // Throttle per-IP di route sengaja dimatikan di sini: yang sedang
        // diuji adalah batas per-EMAIL, yaitu lapisan yang tetap bekerja
        // ketika penyerang berganti-ganti IP sehingga throttle route tidak
        // pernah kena. Dengan throttle route aktif, request ke-4 sudah
        // ditolak 429 sebelum logika per-email sempat dijalankan.
        $this->withoutMiddleware(\Illuminate\Routing\Middleware\ThrottleRequests::class);

        $user = User::factory()->create();

        for ($i = 0; $i < AuthController::MAX_OTP_REQUESTS_PER_EMAIL; $i++) {
            $this->postJson('/api/forgot-password', ['email' => $user->email])
                ->assertSuccessful();
        }

        // Permintaan ke-4 memberi waktu tunggu yang dapat dipakai UI untuk
        // countdown, dan tidak lagi mengirim email/membuat OTP.
        $this->postJson('/api/forgot-password', ['email' => $user->email])
            ->assertStatus(429)
            ->assertJsonPath('code', 'otp_request_limit_reached')
            ->assertJsonStructure(['retry_at', 'retry_after_seconds']);

        $this->assertDatabaseCount('password_otps', AuthController::MAX_OTP_REQUESTS_PER_EMAIL);
        Mail::assertSentTimes(\App\Mail\PasswordOtpMail::class, AuthController::MAX_OTP_REQUESTS_PER_EMAIL);
    }

    // ================================================================
    // Ganti password mencabut sesi di perangkat lain
    // ================================================================

    public function test_ganti_password_mencabut_token_perangkat_lain(): void
    {
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);

        $tokenPerangkatLain = $user->createToken('perangkat_lain')->plainTextToken;
        $tokenSaatIni = $user->createToken('perangkat_ini')->plainTextToken;

        $this->withHeader('Authorization', "Bearer {$tokenSaatIni}")
            ->postJson('/api/update-password', [
                'current_password' => 'PasswordLama123',
                'new_password' => 'PasswordBaru123',
                'new_password_confirmation' => 'PasswordBaru123',
            ])->assertSuccessful();

        // Perangkat lain kehilangan akses...
        $this->assertNull(PersonalAccessToken::findToken($tokenPerangkatLain));

        // ...tapi perangkat yang dipakai mengganti password tidak ikut logout.
        $this->withHeader('Authorization', "Bearer {$tokenSaatIni}")
            ->getJson('/api/user')
            ->assertSuccessful();
    }

    // ================================================================
    // Manajemen kendaraan admin: batas role pemilik
    // ================================================================

    private function vehicleOwnedBy(User $owner): Vehicle
    {
        return Vehicle::factory()->for($owner)->create();
    }

    public function test_admin_tidak_bisa_melihat_kendaraan_milik_superadmin(): void
    {
        $admin = User::factory()->admin()->create();
        $vehicle = $this->vehicleOwnedBy(User::factory()->superadmin()->create());

        $this->actingAs($admin)
            ->getJson("/api/admin/vehicles/{$vehicle->id}")
            ->assertStatus(403);
    }

    public function test_admin_tidak_bisa_menghapus_kendaraan_milik_superadmin(): void
    {
        $admin = User::factory()->admin()->create();
        $vehicle = $this->vehicleOwnedBy(User::factory()->superadmin()->create());

        $this->actingAs($admin)
            ->deleteJson("/api/admin/vehicles/{$vehicle->id}")
            ->assertStatus(403);

        $this->assertDatabaseHas('vehicles', ['id' => $vehicle->id]);
    }

    public function test_admin_tidak_bisa_menonaktifkan_kendaraan_milik_superadmin(): void
    {
        $admin = User::factory()->admin()->create();
        $vehicle = $this->vehicleOwnedBy(User::factory()->superadmin()->create());

        $this->actingAs($admin)
            ->patchJson("/api/admin/vehicles/{$vehicle->id}/status", ['is_active' => false])
            ->assertStatus(403);
    }

    public function test_admin_tidak_bisa_membaca_riwayat_gps_kendaraan_superadmin(): void
    {
        $admin = User::factory()->admin()->create();
        $superadmin = User::factory()->superadmin()->create();
        $vehicle = $this->vehicleOwnedBy($superadmin);
        ChemTracking::factory()->for($superadmin)->for($vehicle)->create();

        $this->actingAs($admin)
            ->getJson("/api/admin/vehicles/{$vehicle->id}/trips")
            ->assertStatus(403);
    }

    public function test_admin_tidak_melihat_kendaraan_superadmin_di_daftar(): void
    {
        $admin = User::factory()->admin()->create();
        $kendaraanUser = $this->vehicleOwnedBy(User::factory()->create());
        $kendaraanSuperadmin = $this->vehicleOwnedBy(User::factory()->superadmin()->create());

        $json = $this->actingAs($admin)
            ->getJson('/api/admin/vehicles')
            ->assertSuccessful()
            ->json();

        $ids = collect($json['data'])->pluck('id');

        $this->assertContains($kendaraanUser->id, $ids);
        $this->assertNotContains($kendaraanSuperadmin->id, $ids);

        // Angka ringkasan ikut dibatasi, supaya tidak terjadi "total 2 tapi
        // yang tampil cuma 1" yang justru membocorkan keberadaan data lain.
        $this->assertSame(1, $json['summary']['total_vehicles']);
    }

    public function test_admin_tetap_bisa_mengelola_kendaraan_milik_user_biasa(): void
    {
        $admin = User::factory()->admin()->create();
        $vehicle = $this->vehicleOwnedBy(User::factory()->create());

        $this->actingAs($admin)
            ->getJson("/api/admin/vehicles/{$vehicle->id}")
            ->assertSuccessful();
    }

    public function test_superadmin_bisa_mengelola_kendaraan_milik_admin(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $vehicle = $this->vehicleOwnedBy(User::factory()->admin()->create());

        $this->actingAs($superadmin)
            ->getJson("/api/admin/vehicles/{$vehicle->id}")
            ->assertSuccessful();
    }
}
