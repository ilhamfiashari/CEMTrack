<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Crypt;
use Tests\TestCase;

/** CWE-502/CWE-20: token email/reset yang dirusak atau bukan buatan endpoint ini tidak boleh menyebabkan 500. */
class SignedTokenHardeningTest extends TestCase
{
    use RefreshDatabase;

    private function token(User $user, int $expires): string
    {
        return Crypt::encrypt(['user_id' => $user->id, 'expires' => $expires]);
    }

    public function test_token_verifikasi_yang_sah_masih_berfungsi(): void
    {
        $user = User::factory()->unverified()->create();

        $this->get('/verify-email/'.rawurlencode($this->token($user, now()->addHour()->timestamp)))
            ->assertOk()->assertSee('berhasil diverifikasi');

        $this->assertNotNull($user->fresh()->email_verified_at);
    }

    public function test_token_kadaluarsa_ditolak(): void
    {
        $user = User::factory()->unverified()->create();

        $this->get('/verify-email/'.rawurlencode($this->token($user, now()->subMinute()->timestamp)))
            ->assertOk()->assertSee('kadaluarsa');
        $this->assertNull($user->fresh()->email_verified_at);
    }

    public function test_nilai_terenkripsi_lain_atau_sampah_tidak_menyebabkan_500(): void
    {
        $user = User::factory()->unverified()->create();
        $foreign = [
            Crypt::encrypt('bukan-array'),                          // string biasa (mis. cookie)
            Crypt::encrypt(['user_id' => 'abc']),                    // kunci hilang
            Crypt::encrypt(['user_id' => [1], 'expires' => [2]]),    // tipe salah
            Crypt::encrypt(new \ArrayObject(['x' => 1])),            // objek
            Crypt::encryptString('teks'),
            'sampah-bukan-base64',
            str_repeat('A', 3000),
        ];

        foreach ($foreign as $token) {
            $status = $this->get('/verify-email/'.rawurlencode($token))->status();
            $this->assertLessThan(500, $status, 'token -> '.$status);
        }
        $this->assertNull($user->fresh()->email_verified_at);
    }

    public function test_form_reset_password_dengan_token_asing_tidak_500(): void
    {
        foreach ([Crypt::encrypt('x'), Crypt::encrypt(['a' => 1]), 'sampah'] as $token) {
            $status = $this->post('/password/update', [
                'token' => $token,
                'password' => 'Password123!',
                'password_confirmation' => 'Password123!',
            ])->status();
            $this->assertLessThan(500, $status);
        }
    }
}
