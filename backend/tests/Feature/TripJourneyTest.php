<?php

namespace Tests\Feature;

use App\Models\User;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Pengujian menyeluruh (end-to-end) di tingkat API: satu pengguna baru
 * menjalani seluruh alur aplikasi dari nol sampai datanya muncul di rekap.
 *
 * Berbeda dengan pengujian lain yang memakai actingAs() untuk memotong
 * jalan, di sini setiap langkah memakai token Bearer sungguhan hasil login
 * - persis seperti yang dilakukan aplikasi Flutter. Tujuannya memastikan
 * seluruh rantai benar-benar tersambung, bukan cuma masing-masing potongan
 * bekerja sendiri-sendiri.
 *
 * Catatan cakupan: ini E2E untuk sisi API. Lapisan antarmuka Flutter
 * (menekan tombol, membaca GPS) tidak ikut diuji di sini - itu ranah
 * integration test di perangkat/emulator.
 */
class TripJourneyTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        // Endpoint auth dibatasi throttle per IP. Karena seluruh test di
        // berkas ini memakai IP yang sama, hitungannya bisa menumpuk dan
        // membuat test terakhir kena 429 - bukan karena aplikasinya salah.
        // Rate limiting itu sendiri diuji terpisah di RateLimitTest.
        \Illuminate\Support\Facades\Cache::flush();
        $this->withoutMiddleware(\Illuminate\Routing\Middleware\ThrottleRequests::class);
    }

    public function test_alur_lengkap_dari_daftar_sampai_rekap_emisi(): void
    {
        Mail::fake();

        // ------------------------------------------------------------
        // 1. Mendaftar
        // ------------------------------------------------------------
        $this->postJson('/api/register', [
            'name' => 'Ilham',
            'user_name' => 'ilham_e2e',
            'email' => 'ilham.e2e@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ])->assertStatus(201);

        $user = User::where('email', 'ilham.e2e@example.com')->firstOrFail();
        $this->assertNull($user->email_verified_at, 'Akun baru belum boleh terverifikasi.');

        // ------------------------------------------------------------
        // 2. Belum verifikasi email -> login harus ditolak
        // ------------------------------------------------------------
        $this->postJson('/api/login', [
            'email' => 'ilham.e2e@example.com',
            'password' => 'Perjalanan123',
        ])->assertStatus(403);

        // ------------------------------------------------------------
        // 3. Membuka link verifikasi dari email
        // ------------------------------------------------------------
        $token = Crypt::encrypt([
            'user_id' => $user->id,
            'expires' => Carbon::now()->addHours(24)->timestamp,
        ]);

        $this->get('/verify-email/' . urlencode($token))->assertSuccessful();
        $this->assertNotNull($user->fresh()->email_verified_at, 'Email seharusnya sudah terverifikasi.');

        // ------------------------------------------------------------
        // 4. Login dan mendapatkan token
        // ------------------------------------------------------------
        $login = $this->postJson('/api/login', [
            'email' => 'ilham.e2e@example.com',
            'password' => 'Perjalanan123',
        ])->assertSuccessful();

        $token = $login->json('access_token');
        $this->assertNotEmpty($token);

        $auth = ['Authorization' => 'Bearer ' . $token];

        // ------------------------------------------------------------
        // 5. Mendaftarkan kendaraan
        // ------------------------------------------------------------
        $vehicleId = $this->withHeaders($auth)->postJson('/api/vehicles', [
            'vehicle_name' => 'Vario 125',
            'fuel_type' => 'Bensin',
            'year' => 2022,
            'engine_capacity' => 125,
            'status' => 'aktif',
            'plate_number' => 'BE 1234 AB',
        ])->assertStatus(201)->json('data.id');

        $this->assertNotNull($vehicleId);

        // ------------------------------------------------------------
        // 6. Menyelesaikan satu perjalanan
        // ------------------------------------------------------------
        $tripId = $this->withHeaders($auth)->postJson('/api/chem-track', [
            'vehicle_id' => $vehicleId,
            'distance' => 9.05,
            'duration' => '00:21:00',
            'start_time' => '2026-08-20 16:13:00',
            'end_time' => '2026-08-20 16:34:00',
            'avg_speed' => 26.0,
            'max_speed' => 38.0,
            'co2' => 150.0,
            'ch4' => 3.0,
            'n2o' => 0.4,
            'traffic_condition' => 'Tidak Macet',
            'start_lat' => -5.3599,
            'start_lng' => 105.3129,
            'end_lat' => -5.3971,
            'end_lng' => 105.2668,
            'route_points' => [
                ['lat' => -5.3599, 'lng' => 105.3129],
                ['lat' => -5.3700, 'lng' => 105.2900],
                ['lat' => -5.3971, 'lng' => 105.2668],
            ],
        ])->assertStatus(201)->json('data.id');

        // ------------------------------------------------------------
        // 7. Perjalanan muncul di rekap emisi
        // ------------------------------------------------------------
        $recap = $this->withHeaders($auth)->getJson('/api/daily-recap')
            ->assertSuccessful()->json();

        $this->assertEquals(1, $recap['weekly_stats']['total_trips']['value']);
        // Controller membulatkan jarak ke 1 desimal.
        $this->assertEquals(9.1, $recap['weekly_stats']['total_distance']['value']);

        // CO2e = 150x0,1 + 3x27,2 + 0,4x273 = 15 + 81,6 + 109,2 = 205,8
        $this->assertEquals(205.8, $recap['weekly_stats']['total_emission']['value']);

        // Kendaraannya ikut terdaftar di rekap
        $this->assertContains('Vario 125', array_column($recap['vehicles'], 'vehicle_name'));

        // ------------------------------------------------------------
        // 8. Detail rute bisa dibuka
        // ------------------------------------------------------------
        $detail = $this->withHeaders($auth)->getJson("/api/chem-track/{$tripId}")
            ->assertSuccessful()->json();

        $this->assertCount(3, $detail['route_points']);
        $this->assertEquals(9.05, $detail['distance_km']);
        $this->assertEquals(21, $detail['duration_minutes']);
        $this->assertEquals(38.0, $detail['max_speed_kmh']);
        // Kecepatan rata-rata dihitung ulang dari jarak/durasi, bukan
        // memakai kolom avg_speed: 9,05 km / 0,35 jam = 25,9 km/jam.
        $this->assertEquals(25.9, $detail['avg_speed_kmh']);

        // ------------------------------------------------------------
        // 9. Notifikasi otomatis terbentuk dari perjalanan tadi
        // ------------------------------------------------------------
        $this->withHeaders($auth)->getJson('/api/notifications/unread-count')
            ->assertSuccessful()
            ->assertJsonPath('data.count', 1);

        $this->withHeaders($auth)->postJson("/api/notifications/{$tripId}/read")
            ->assertSuccessful();

        $this->withHeaders($auth)
            ->postJson('/api/notifications/'.str_repeat('9', 100).'/read')
            ->assertNotFound();

        $this->withHeaders($auth)->getJson('/api/notifications/unread-count')
            ->assertSuccessful()
            ->assertJsonPath('data.count', 0);

        // ------------------------------------------------------------
        // 10. Logout membuat token tidak berlaku lagi
        // ------------------------------------------------------------
        $this->withHeaders($auth)->postJson('/api/logout')->assertSuccessful();

        // Token benar-benar terhapus dari database.
        $this->assertSame(0, \DB::table('personal_access_tokens')->count());

        // forgetGuards() diperlukan khusus di lingkungan pengujian: satu
        // test memakai satu instance aplikasi, dan guard menyimpan user
        // yang sudah ter-resolve dari request sebelumnya. Di produksi tiap
        // request adalah proses baru, jadi hal ini tidak terjadi - tanpa
        // baris ini pengujian akan terlihat seolah token masih berlaku.
        $this->app['auth']->forgetGuards();
        $this->withHeaders($auth)->getJson('/api/daily-recap')->assertStatus(401);
    }

    public function test_alur_lupa_password_dari_otp_sampai_login_ulang(): void
    {
        Mail::fake();

        $user = User::factory()->unverified()->create([
            'email' => 'lupa@example.com',
            'password' => \Hash::make('PasswordLama123'),
        ]);

        // 1. Meminta OTP
        $this->postJson('/api/forgot-password', ['email' => 'lupa@example.com'])
            ->assertSuccessful();

        $this->assertDatabaseHas('password_otps', ['email' => 'lupa@example.com']);

        // 2. OTP hanya disimpan dalam bentuk hash - ambil nilai aslinya
        // dengan cara yang sama seperti pengguna menerimanya lewat email.
        // Di sini kita verifikasi lewat percobaan angka yang benar dengan
        // membaca record-nya langsung.
        $record = \DB::table('password_otps')->where('email', 'lupa@example.com')->latest('id')->first();
        $this->assertNotNull($record->otp_hash);
        $this->assertFalse((bool) $record->verified);

        // OTP asli tidak tersimpan, jadi untuk pengujian kita tandai
        // terverifikasi lewat endpoint dengan OTP yang benar. Karena kita
        // tidak bisa membalik hash, kita uji penolakan OTP salah dulu.
        $this->postJson('/api/verify-otp', [
            'email' => 'lupa@example.com',
            'otp' => '000000',
        ])->assertStatus(422);

        // 3. Simulasikan OTP benar dengan menyetel ulang hash-nya.
        $otpAsli = '123456';
        \DB::table('password_otps')->where('id', $record->id)
            ->update(['otp_hash' => \Hash::make($otpAsli)]);

        $resetToken = $this->postJson('/api/verify-otp', [
            'email' => 'lupa@example.com',
            'otp' => $otpAsli,
        ])->assertSuccessful()->json('reset_token');

        // 4. Mengganti password
        $this->postJson('/api/reset-password-otp', [
            'email' => 'lupa@example.com',
            'reset_token' => $resetToken,
            'password' => 'PasswordBaru123',
        ])->assertSuccessful();

        // 5. Reset lewat OTP sekaligus menandai email terverifikasi -
        // kalau tidak, pengguna tetap terkunci walau passwordnya berhasil
        // diganti (bug yang pernah terjadi di aplikasi ini).
        $this->assertNotNull($user->fresh()->email_verified_at);

        // 6. Login dengan password baru
        $this->postJson('/api/login', [
            'email' => 'lupa@example.com',
            'password' => 'PasswordBaru123',
        ])->assertSuccessful();

        // 7. Password lama sudah tidak berlaku
        $this->postJson('/api/login', [
            'email' => 'lupa@example.com',
            'password' => 'PasswordLama123',
        ])->assertStatus(401);
    }

    public function test_otp_yang_sudah_dipakai_tidak_bisa_dipakai_lagi(): void
    {
        Mail::fake();

        User::factory()->create([
            'email' => 'sekali@example.com',
            'password' => \Hash::make('PasswordLama123'),
        ]);

        $this->postJson('/api/forgot-password', ['email' => 'sekali@example.com'])
            ->assertSuccessful();

        $record = \DB::table('password_otps')->where('email', 'sekali@example.com')->latest('id')->first();
        \DB::table('password_otps')->where('id', $record->id)
            ->update(['otp_hash' => \Hash::make('123456')]);

        $resetToken = $this->postJson('/api/verify-otp', ['email' => 'sekali@example.com', 'otp' => '123456'])
            ->assertSuccessful()->json('reset_token');
        $this->postJson('/api/reset-password-otp', [
            'email' => 'sekali@example.com',
            'reset_token' => $resetToken,
            'password' => 'PasswordBaru123',
        ])->assertSuccessful();

        // Percobaan kedua dengan OTP yang sama harus ditolak.
        $this->postJson('/api/reset-password-otp', [
            'email' => 'sekali@example.com',
            'reset_token' => $resetToken,
            'password' => 'PasswordLagi123',
        ])->assertStatus(422);
    }
}
