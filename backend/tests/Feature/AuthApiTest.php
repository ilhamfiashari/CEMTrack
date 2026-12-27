<?php

namespace Tests\Feature;

use App\Mail\VerifyEmailMail;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Pengujian endpoint autentikasi lewat request sungguhan - pendaftaran,
 * login, dan ganti password. Yang paling diperhatikan di sini adalah
 * aturan yang menjaga akun: verifikasi email, akun yang dinonaktifkan,
 * dan yang terpenting, role tidak boleh bisa dipalsukan dari body request.
 */
class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        // Endpoint register/forgot-password mengirim email sungguhan;
        // di pengujian cukup dipalsukan supaya tidak ada SMTP yang dihubungi.
        Mail::fake();
    }

    // ================================================================
    // Pendaftaran
    // ================================================================

    public function test_pendaftaran_berhasil_menyimpan_akun_baru(): void
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Budi Santoso',
            'user_name' => 'budi',
            'email' => 'budi@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('users', ['email' => 'budi@example.com']);
    }

    public function test_link_verifikasi_email_selalu_memakai_domain_https_kanonis(): void
    {
        // APP_URL dapat dipakai banyak layanan Laravel dan pada server lama
        // pernah terisi IP VPS. Link verifikasi tidak boleh ikut menjadi URL
        // HTTPS ke IP karena sertifikat hanya berlaku untuk cemtrack.id.
        config()->set('app.email_verification_url', 'https://cemtrack.id');

        $this->postJson('/api/register', [
            'name' => 'Link Aman',
            'user_name' => 'linkaman',
            'email' => 'link.aman@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ])->assertCreated();

        Mail::assertSent(VerifyEmailMail::class, function (VerifyEmailMail $mail): bool {
            return str_starts_with($mail->verifyUrl, 'https://cemtrack.id/verify-email/');
        });
    }

    public function test_otp_yang_baru_diverifikasi_tetap_bisa_menyimpan_password_meski_kode_aslinya_baru_kedaluwarsa(): void
    {
        $user = User::factory()->create(['email' => 'otp.grant@example.com']);
        $sentAt = Carbon::parse('2026-09-16 10:00:00');

        DB::table('password_otps')->insert([
            'email' => $user->email,
            'otp_hash' => Hash::make('123456'),
            'attempts' => 0,
            'expires_at' => $sentAt->copy()->addMinutes(15),
            'verified' => false,
            'verified_at' => null,
            'used' => false,
            'created_at' => $sentAt,
            'updated_at' => $sentAt,
        ]);

        try {
            // OTP dimasukkan sah tepat sebelum masa 15 menitnya habis.
            Carbon::setTestNow($sentAt->copy()->addMinutes(14)->addSeconds(59));
            $resetToken = $this->postJson('/api/verify-otp', [
                'email' => $user->email,
                'otp' => '123456',
            ])->assertSuccessful()
                ->assertJsonPath('reset_grant_expires_in_minutes', 15)
                ->json('reset_token');

            // Saat form password dikirim, masa kode asal sudah habis. Reset
            // tetap sah karena jendela 15 menit dihitung sejak verifikasi.
            Carbon::setTestNow($sentAt->copy()->addMinutes(15)->addSeconds(1));
            $this->postJson('/api/reset-password-otp', [
                'email' => $user->email,
                'reset_token' => $resetToken,
                'password' => 'PasswordBaru123',
            ])->assertSuccessful();
        } finally {
            Carbon::setTestNow();
        }

        $this->assertTrue(Hash::check('PasswordBaru123', $user->fresh()->password));
        $this->assertDatabaseHas('password_otps', [
            'email' => $user->email,
            'used' => true,
        ]);
    }

    public function test_pendaftaran_tidak_langsung_menerbitkan_token(): void
    {
        // Akun baru wajib memverifikasi email dulu - kalau endpoint ini
        // mengembalikan access_token, verifikasi email jadi bisa dilewati
        // sepenuhnya.
        $response = $this->postJson('/api/register', [
            'name' => 'Budi',
            'user_name' => 'budi2',
            'email' => 'budi2@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ]);

        $response->assertStatus(201);
        $response->assertJsonMissing(['access_token']);
    }

    public function test_role_tidak_bisa_dipalsukan_lewat_body_pendaftaran(): void
    {
        // Ini pertahanan utama terhadap privilege escalation: walaupun
        // penyerang menyisipkan "role": "superadmin" di body, akun yang
        // terbentuk harus tetap user biasa.
        $this->postJson('/api/register', [
            'name' => 'Penyusup',
            'user_name' => 'penyusup',
            'email' => 'penyusup@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
            'role' => 'superadmin',
        ])->assertStatus(201);

        $this->assertSame('user', User::where('email', 'penyusup@example.com')->first()->role);
    }

    public function test_pendaftaran_menolak_email_yang_sudah_terpakai(): void
    {
        User::factory()->create(['email' => 'sudahada@example.com']);

        $this->postJson('/api/register', [
            'name' => 'Budi',
            'user_name' => 'budibaru',
            'email' => 'sudahada@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ])->assertStatus(422);
    }

    public function test_pendaftaran_menolak_username_yang_sudah_terpakai(): void
    {
        User::factory()->create(['user_name' => 'kembar']);

        $this->postJson('/api/register', [
            'name' => 'Budi',
            'user_name' => 'kembar',
            'email' => 'lain@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ])->assertStatus(422);
    }

    public function test_pendaftaran_menolak_password_terlalu_pendek(): void
    {
        $this->postJson('/api/register', [
            'name' => 'Budi',
            'user_name' => 'budipendek',
            'email' => 'pendek@example.com',
            'password' => 'Pass1',
            'password_confirmation' => 'Pass1',
        ])->assertStatus(422);
    }

    public function test_pendaftaran_menolak_konfirmasi_password_tidak_cocok(): void
    {
        $this->postJson('/api/register', [
            'name' => 'Budi',
            'user_name' => 'budibeda',
            'email' => 'beda@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Password456',
        ])->assertStatus(422);
    }

    // ================================================================
    // Login
    // ================================================================

    public function test_login_berhasil_mengembalikan_token_dan_role(): void
    {
        User::factory()->create([
            'email' => 'aktif@example.com',
            'password' => Hash::make('Perjalanan123'),
            'email_verified_at' => now(),
        ]);

        $response = $this->postJson('/api/login', [
            'email' => 'aktif@example.com',
            'password' => 'Perjalanan123',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure(['access_token', 'token_type', 'user' => ['id', 'email', 'role']]);
    }

    public function test_password_baru_di_hash_pakai_driver_argon2id_yang_aktif(): void
    {
        $this->postJson('/api/register', [
            'name' => 'Argon User',
            'user_name' => 'argonuser',
            'email' => 'argon@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ])->assertStatus(201);

        $hash = User::where('email', 'argon@example.com')->first()->password;
        $this->assertSame('argon2id', password_get_info($hash)['algoName']);
    }

    public function test_hash_lama_bcrypt_tetap_bisa_login_dan_otomatis_ditulis_ulang_ke_argon2id(): void
    {
        // Mensimulasikan pengguna yang akunnya dibuat SEBELUM HASH_DRIVER
        // diganti ke argon2id - hash tersimpannya masih bcrypt.
        $bcryptHash = password_hash('Perjalanan123', PASSWORD_BCRYPT);
        $this->assertSame('bcrypt', password_get_info($bcryptHash)['algoName']);

        $user = User::factory()->create([
            'email' => 'lama@example.com',
            'email_verified_at' => now(),
        ]);
        // Cast 'hashed' pada User::casts() menolak assignment langsung nilai
        // yang sudah ber-hash kalau tidak cocok format driver AKTIF (argon2id)
        // - sengaja ditulis lewat query builder mentah di sini, melewati
        // Eloquent, supaya betul-betul mensimulasikan baris lama yang SUDAH
        // ada di database sejak sebelum driver diganti (bukan assignment baru).
        DB::table('users')->where('id', $user->id)->update(['password' => $bcryptHash]);
        $this->assertSame('bcrypt', password_get_info($user->fresh()->password)['algoName']);

        $response = $this->postJson('/api/login', [
            'email' => 'lama@example.com',
            'password' => 'Perjalanan123',
        ]);
        $response->assertStatus(200);

        $this->assertSame('argon2id', password_get_info($user->fresh()->password)['algoName']);

        // Hash baru itu harus tetap valid untuk password yang sama di login berikutnya.
        $this->postJson('/api/login', [
            'email' => 'lama@example.com',
            'password' => 'Perjalanan123',
        ])->assertStatus(200);
    }

    public function test_login_ditolak_kalau_password_salah(): void
    {
        User::factory()->create([
            'email' => 'aktif2@example.com',
            'password' => Hash::make('Perjalanan123'),
        ]);

        $this->postJson('/api/login', [
            'email' => 'aktif2@example.com',
            'password' => 'PasswordSalah',
        ])->assertStatus(401);
    }

    public function test_login_ditolak_kalau_email_belum_diverifikasi(): void
    {
        User::factory()->unverified()->create([
            'email' => 'belumverif@example.com',
            'password' => Hash::make('Perjalanan123'),
        ]);

        $this->postJson('/api/login', [
            'email' => 'belumverif@example.com',
            'password' => 'Perjalanan123',
        ])->assertStatus(403)
          ->assertJson(['email_verified' => false]);
    }

    public function test_login_ditolak_kalau_akun_dinonaktifkan(): void
    {
        // Admin menonaktifkan akun -> pemiliknya tidak boleh bisa masuk lagi,
        // walau password-nya benar.
        User::factory()->inactive()->create([
            'email' => 'nonaktif@example.com',
            'password' => Hash::make('Perjalanan123'),
        ]);

        $this->postJson('/api/login', [
            'email' => 'nonaktif@example.com',
            'password' => 'Perjalanan123',
        ])->assertStatus(401);
    }

    public function test_login_mencatat_riwayat_login(): void
    {
        $user = User::factory()->create([
            'email' => 'tercatat@example.com',
            'password' => Hash::make('Perjalanan123'),
        ]);

        $this->postJson('/api/login', [
            'email' => 'tercatat@example.com',
            'password' => 'Perjalanan123',
        ])->assertStatus(200);

        $this->assertDatabaseHas('login_logs', [
            'user_id' => $user->id,
            'ip_address' => '127.0.0.1',
            'location' => 'Jaringan lokal / pengembangan',
        ]);
    }

    /**
     * Regresi: myLoginLogs() sempat melempar "Undefined variable $paginated"
     * di production (closure map() pakai $paginated->currentPage() tanpa
     * meng-capture-nya lewat `use`) - endpoint-nya balas error, dan sisi
     * Flutter menangkap error itu sebagai "Belum ada riwayat" yang identik
     * dengan kondisi kosong asli, jadi bug-nya tidak kelihatan sampai
     * dilaporkan pengguna nyata.
     */
    public function test_login_logs_me_history_mengembalikan_riwayat_yang_dicatat(): void
    {
        $user = User::factory()->create([
            'email' => 'riwayat@example.com',
            'password' => Hash::make('Perjalanan123'),
        ]);

        $this->postJson('/api/login', [
            'email' => 'riwayat@example.com',
            'password' => 'Perjalanan123',
        ])->assertStatus(200);

        $response = $this->actingAs($user, 'sanctum')
            ->getJson('/api/login-logs/me/history');

        $response->assertStatus(200);
        $response->assertJsonCount(1, 'data');
        $response->assertJsonPath('data.0.is_current_session', true);
        $response->assertJsonPath('data.0.ip_address', '127.0.0.1');
        $response->assertJsonPath('data.0.location', 'Jaringan lokal / pengembangan');
        $response->assertJsonPath('pagination.total', 1);
    }

    // ================================================================
    // Endpoint yang butuh login
    // ================================================================

    public function test_endpoint_terlindungi_menolak_permintaan_tanpa_token(): void
    {
        $this->getJson('/api/user')->assertStatus(401);
        $this->getJson('/api/vehicles')->assertStatus(401);
        $this->getJson('/api/daily-recap')->assertStatus(401);
        $this->postJson('/api/logout')->assertStatus(401);
    }

    public function test_ganti_password_butuh_password_lama_yang_benar(): void
    {
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);

        $this->actingAs($user)->postJson('/api/update-password', [
            'current_password' => 'SalahTotal',
            'new_password' => 'PasswordBaru123',
            'new_password_confirmation' => 'PasswordBaru123',
        ])->assertStatus(422);
    }

    public function test_ganti_password_menolak_password_baru_yang_sama_dengan_lama(): void
    {
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);

        $this->actingAs($user)->postJson('/api/update-password', [
            'current_password' => 'PasswordLama123',
            'new_password' => 'PasswordLama123',
            'new_password_confirmation' => 'PasswordLama123',
        ])->assertStatus(422);
    }

    public function test_ganti_password_menolak_password_tanpa_huruf_besar(): void
    {
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);

        $this->actingAs($user)->postJson('/api/update-password', [
            'current_password' => 'PasswordLama123',
            'new_password' => 'semuahurufkecil1',
            'new_password_confirmation' => 'semuahurufkecil1',
        ])->assertStatus(422);
    }

    public function test_ganti_password_berhasil_dengan_data_yang_benar(): void
    {
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);

        $this->actingAs($user)->postJson('/api/update-password', [
            'current_password' => 'PasswordLama123',
            'new_password' => 'PasswordBaru123',
            'new_password_confirmation' => 'PasswordBaru123',
        ])->assertStatus(200);

        $this->assertTrue(Hash::check('PasswordBaru123', $user->fresh()->password));
    }
}
