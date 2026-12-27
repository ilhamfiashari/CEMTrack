<?php

namespace Tests\Feature;

use App\Models\ActivityLog;
use App\Models\BugReport;
use App\Models\ChemTracking;
use App\Models\DataBackup;
use App\Models\LoginAttempt;
use App\Models\User;
use App\Models\Vehicle;
use App\Support\PasswordRules;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use OTPHP\TOTP;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Regresi untuk temuan audit terhadap OWASP Top 10:2025 dan 2026 CWE Top 25.
 * Tiap tes menyebut kelemahan yang dijaganya; lihat SECURITY.md.
 */
class Owasp2025RegressionTest extends TestCase
{
    use RefreshDatabase;

    private function issueOtp(User $user, string $otp = '123456'): void
    {
        DB::table('password_otps')->insert([
            'email' => $user->email,
            'otp_hash' => Hash::make($otp),
            'attempts' => 0,
            'expires_at' => now()->addMinute(),
            'verified' => false,
            'used' => false,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /** CWE-288/CWE-640: tahu alamat email korban tidak cukup untuk menyimpan password baru. */
    public function test_orang_lain_tidak_bisa_menumpang_otp_yang_sudah_diverifikasi_pemiliknya(): void
    {
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);
        $this->issueOtp($user);

        $token = $this->postJson('/api/verify-otp', ['email' => $user->email, 'otp' => '123456'])
            ->assertOk()->json('reset_token');
        $this->assertSame(64, strlen($token));
        $this->assertDatabaseMissing('password_otps', ['reset_token_hash' => $token]);

        $this->postJson('/api/reset-password-otp', [
            'email' => $user->email,
            'password' => 'MilikPenyerang1', // gitleaks:allow (kata sandi contoh)
        ])->assertStatus(422);
        $this->postJson('/api/reset-password-otp', [
            'email' => $user->email,
            'reset_token' => str_repeat('a', 64),
            'password' => 'MilikPenyerang1', // gitleaks:allow (kata sandi contoh)
        ])->assertStatus(422);
        $this->assertTrue(Hash::check('PasswordLama123', $user->fresh()->password));

        $this->postJson('/api/reset-password-otp', [
            'email' => $user->email,
            'reset_token' => $token,
            'password' => 'MilikPemilik1',
        ])->assertOk();
        $this->assertTrue(Hash::check('MilikPemilik1', $user->fresh()->password));
        $this->assertDatabaseHas('activity_logs', [
            'user_id' => $user->id,
            'type' => ActivityLog::TYPE_PASSWORD_CHANGE,
        ]);
    }

    /** CWE-613: akun yang dinonaktifkan kehilangan sesi yang sedang berjalan. */
    public function test_menonaktifkan_akun_langsung_mematikan_sesinya(): void
    {
        $admin = User::factory()->superadmin()->create();
        $user = User::factory()->create();
        $token = $user->createToken('hp')->plainTextToken;

        $this->withToken($token)->getJson('/api/user')->assertOk();
        $this->app['auth']->forgetGuards();

        $this->actingAs($admin)->patchJson("/api/admin/users/{$user->id}/status", ['is_active' => false])
            ->assertOk();
        $this->assertSame(0, $user->tokens()->count());
    }

    /** Lapis kedua: token yang tersisa (mis. status diubah lewat database) tetap ditolak. */
    public function test_token_milik_akun_nonaktif_ditolak(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('hp')->plainTextToken;
        DB::table('users')->where('id', $user->id)->update(['is_active' => false]);

        $this->withToken($token)->getJson('/api/user')->assertUnauthorized();
        $this->assertSame(0, $user->tokens()->count());
    }

    private function totpUser(): array
    {
        $totp = TOTP::generate();
        $user = User::factory()->create(['password' => Hash::make('PasswordLama123')]);
        $user->forceFill(['totp_secret' => $totp->getSecret(), 'mfa_method' => 'totp'])->save();

        return [$user, $totp];
    }

    private function mfaToken(User $user): string
    {
        return $this->withServerVariables(['REMOTE_ADDR' => '10.0.'.random_int(0, 255).'.'.random_int(1, 254)])
            ->postJson('/api/login', ['email' => $user->email, 'password' => 'PasswordLama123'])
            ->assertStatus(202)->json('mfa_token');
    }

    /** CWE-294: satu kode autentikator hanya diterima sekali, walau masih berlaku. */
    public function test_kode_totp_tidak_bisa_dipakai_ulang(): void
    {
        [$user, $totp] = $this->totpUser();
        $code = $totp->now();

        $this->postJson('/api/mfa/totp/verify', ['mfa_token' => $this->mfaToken($user), 'code' => $code])
            ->assertOk();
        $this->postJson('/api/mfa/totp/verify', ['mfa_token' => $this->mfaToken($user), 'code' => $code])
            ->assertStatus(422);
    }

    /** CWE-307: berganti IP dan sesi login tidak memberi tebakan tanpa batas. */
    public function test_tebakan_kode_mfa_dibatasi_per_akun(): void
    {
        [$user, $totp] = $this->totpUser();
        $wrong = $totp->now() === '000000' ? '111111' : '000000';

        for ($round = 0; $round < 3; $round++) {
            $token = $this->mfaToken($user);
            for ($i = 0; $i < 4; $i++) {
                $this->withServerVariables(['REMOTE_ADDR' => "10.9.$round.$i"])
                    ->postJson('/api/mfa/totp/verify', ['mfa_token' => $token, 'code' => $wrong])
                    ->assertStatus(422);
            }
        }

        // Kode yang BENAR pun ditolak selama akun terkunci.
        $this->postJson('/api/mfa/totp/verify', ['mfa_token' => $this->mfaToken($user), 'code' => $totp->now()])
            ->assertStatus(422);
        $this->assertDatabaseHas('login_attempts', ['user_id' => $user->id, 'reason' => 'wrong_mfa_code']);
        $this->assertDatabaseHas('login_attempts', ['user_id' => $user->id, 'reason' => 'mfa_locked']);
    }

    /** CWE-204: jawaban tidak membedakan email terdaftar dari yang tidak. */
    public function test_lupa_password_dan_kirim_ulang_verifikasi_tidak_membocorkan_email_terdaftar(): void
    {
        Mail::fake();
        $known = User::factory()->create()->email;

        $statuses = [];
        foreach ([$known, 'tidak-ada@example.com'] as $email) {
            for ($i = 0; $i < 4; $i++) {
                $response = $this->postJson('/api/forgot-password', ['email' => $email]);
                $statuses[$email][] = [$response->status(), array_keys($response->json()), $response->json('remaining_requests')];
            }
        }
        $this->assertSame($statuses[$known], $statuses['tidak-ada@example.com']);
        $this->assertSame(429, $statuses[$known][3][0]);

        $answers = array_map(
            fn (string $email) => $this->postJson('/api/resend-verification', ['email' => $email])->assertOk()->json(),
            [$known, 'tidak-ada@example.com'],
        );
        $this->assertSame($answers[0], $answers[1]);
    }

    public static function weakPasswords(): array
    {
        return [
            'tanpa huruf besar' => ['perjalanan123'],
            'tanpa angka/simbol' => ['PerjalananJauh'],
            'terlalu umum' => ['Password123'],
            'umum dengan simbol di ujung' => ['Password123!!'],
            'terlalu panjang' => ['Aa1'.str_repeat('x', 300)],
        ];
    }

    /** CWE-521: pendaftaran memakai aturan yang sama dengan reset password. */
    #[DataProvider('weakPasswords')]
    public function test_pendaftaran_menolak_password_lemah(string $password): void
    {
        $this->postJson('/api/register', [
            'name' => 'Uji',
            'user_name' => 'uji',
            'email' => 'uji@example.com',
            'password' => $password,
            'password_confirmation' => $password,
        ])->assertStatus(422);
        $this->assertDatabaseMissing('users', ['email' => 'uji@example.com']);
    }

    public function test_password_yang_wajar_tidak_dianggap_umum(): void
    {
        $this->assertFalse(PasswordRules::isCommon('Perjalanan123'));
        $this->assertTrue(PasswordRules::isCommon('P@ssw0rd'));
    }

    /** CWE-294: link reset password hanya berlaku satu kali. */
    public function test_link_reset_password_sekali_pakai(): void
    {
        $user = User::factory()->create();
        $token = Crypt::encrypt(['user_id' => $user->id, 'expires' => now()->addHour()->timestamp]);
        $send = fn (string $password) => $this->post('/password/update', [
            'token' => $token,
            'password' => $password,
            'password_confirmation' => $password,
        ]);

        $send('PertamaKali1')->assertSessionHasNoErrors();
        $send('KeduaKali123')->assertSessionHasErrors('token');
        $this->assertTrue(Hash::check('PertamaKali1', $user->fresh()->password));
    }

    /** CWE-915: klien tidak bisa menitipkan kolom yang bukan miliknya. */
    public function test_simpan_perjalanan_mengabaikan_kolom_di_luar_validasi(): void
    {
        $user = User::factory()->create();
        $other = User::factory()->create();
        $vehicle = Vehicle::factory()->create(['user_id' => $user->id]);

        $this->actingAs($user)->postJson('/api/chem-track', [
            'vehicle_id' => $vehicle->id,
            'distance' => 1.2, 'duration' => '00:05:00',
            'co2' => 1, 'ch4' => 1, 'n2o' => 1, 'traffic_condition' => 'Lancar',
            'read_at' => '2020-01-01 00:00:00',
            'user_id' => $other->id,
        ])->assertSuccessful();

        $trip = ChemTracking::latest('id')->first();
        $this->assertNull($trip->read_at);
        $this->assertSame($user->id, $trip->user_id);
    }

    /** CWE-1236: judul laporan tidak boleh berjalan sebagai rumus di Excel. */
    public function test_ekspor_laporan_menetralkan_rumus_spreadsheet(): void
    {
        $admin = User::factory()->admin()->create();
        BugReport::create([
            'user_id' => User::factory()->create()->id,
            'report_code' => 'BUG-1',
            'type' => 'bug',
            'category' => 'Lainnya',
            'page' => 'Beranda',
            'title' => '=HYPERLINK("http://jahat.example","klik")',
            'description' => 'x',
        ]);

        $csv = $this->actingAs($admin)->get('/api/admin/bug-reports/export')->assertOk()->streamedContent();
        $this->assertStringContainsString("'=HYPERLINK", $csv);
        $this->assertStringNotContainsString(',"=HYPERLINK', $csv);
    }

    /** CWE-863: hak akses diperiksa lagi saat token unduhan backup dipakai. */
    public function test_token_unduhan_backup_mati_bila_pemintanya_bukan_superadmin_aktif_lagi(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $backup = DataBackup::create([
            'filename' => 'uji.zip', 'size_bytes' => 1, 'includes' => ['database'],
            'type' => 'manual', 'status' => DataBackup::STATUS_SUCCESS, 'created_by' => $superadmin->id,
        ]);

        $url = $this->actingAs($superadmin)->postJson("/api/admin/backups/{$backup->id}/download/token")
            ->assertOk()->json('download_url');
        $this->assertStringContainsString("/api/backups/{$backup->id}/download?token=", $url);

        $superadmin->forceFill(['is_active' => false])->save();
        $this->get($url)->assertForbidden();
    }

    /** A09:2025: perubahan konten dan kebijakan oleh admin meninggalkan jejak. */
    public function test_perubahan_admin_tercatat(): void
    {
        $superadmin = User::factory()->superadmin()->create();

        $this->actingAs($superadmin)->postJson('/api/admin/privacy-policy', ['content' => 'Isi baru'])->assertOk();
        $this->actingAs($superadmin)->postJson('/api/admin/privacy-policy', [])->assertStatus(422);
        $this->actingAs($superadmin)->postJson('/api/admin/security/policy', [
            'min_password_length' => 10,
            'max_login_attempts' => 5,
            'login_lockout_minutes' => 15,
            'require_2fa_for_admin' => true,
        ])->assertOk();

        $this->assertSame(
            ['Memperbarui kebijakan privasi', 'Mengubah kebijakan keamanan'],
            ActivityLog::where('user_id', $superadmin->id)->orderBy('id')->pluck('description')->all(),
        );
    }

    /** Percobaan ke akun terkunci membawa user_id, jadi bisa disaring menurut peran. */
    public function test_percobaan_ke_akun_terkunci_menyimpan_pemiliknya(): void
    {
        $user = User::factory()->create();
        for ($i = 0; $i < 12; $i++) {
            $this->withServerVariables(['REMOTE_ADDR' => "10.1.1.$i"])
                ->postJson('/api/login', ['email' => $user->email, 'password' => 'salah-terus']);
        }

        $locked = LoginAttempt::where('reason', 'account_locked')->first();
        $this->assertNotNull($locked);
        $this->assertSame($user->id, $locked->user_id);
    }
}
