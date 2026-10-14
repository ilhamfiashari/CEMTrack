<?php

namespace Tests\Feature;

use App\Models\LoginLog;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Factory;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

/**
 * Deteksi "login tidak lazim" (LoginAnomalyService) dan endpoint
 * self-service untuk meresponsnya (SecurityAlertController).
 */
class LoginAnomalyTest extends TestCase
{
    use RefreshDatabase;

    private function userWithPassword(array $attributes = []): User
    {
        return User::factory()->create($attributes + [
            'email' => 'anomaly@example.com',
            'password' => Hash::make('Password123'),
        ]);
    }

    private function loginFrom(User $user, string $ip)
    {
        return $this->withServerVariables(['REMOTE_ADDR' => $ip])
            ->postJson('/api/login', ['email' => $user->email, 'password' => 'Password123']);
    }

    /**
     * TestCase::setUp() sudah memasang Http::fake(['*' => ...]) global untuk
     * seluruh test (lihat komentarnya - buat Nominatim/reverse-geocode).
     * Pola wildcard itu didaftarkan LEBIH DULU, dan resolusi fake Laravel
     * mengambil kecocokan PERTAMA pada urutan pendaftaran (map()->filter()
     * ->first() di PendingRequest::buildStubHandler()) - jadi pola spesifik
     * apa pun yang didaftarkan BELAKANGAN via Http::fake() tidak pernah
     * tercapai selama wildcard itu masih ada. Http::swap(new Factory)
     * mengganti seluruh instans client (termasuk stub lama) dengan yang
     * benar-benar baru, sama seperti pola di AiReportInferenceTest.
     *
     * @param  array<string, array{city: string, country: string}>  $byIp
     */
    private function fakeGeolocations(array $byIp): void
    {
        Http::swap(new Factory);
        Http::preventStrayRequests();

        $stubs = [];
        foreach ($byIp as $ip => $place) {
            $stubs["*ipapi.co/{$ip}/*"] = Http::response([
                'city' => $place['city'],
                'region' => $place['city'],
                'country_name' => $place['country'],
            ], 200);
        }
        Http::fake($stubs);
    }

    /**
     * Antar permintaan Bearer-token berbeda di satu metode tes, guard
     * Sanctum yang dipakai `auth:sanctum` meng-cache user yang berhasil
     * diautentikasi pada instans guard itu sendiri - bertahan antar
     * panggilan $this->getJson()/postJson() karena container aplikasi
     * dipakai bersama sepanjang satu metode tes (beda dari request
     * sungguhan, yang selalu proses PHP baru). Tanpa ini, permintaan
     * TANPA token sama sekali pun bisa tampak "berhasil" memakai sesi
     * token sebelumnya yang sudah dicabut - bukan kerentanan asli
     * (tidak ada cookie yang diset, tidak ada Auth::login() di manapun),
     * murni gara-gara guard di-reuse antar panggilan dalam satu tes.
     */
    private function forgetCachedGuard(): void
    {
        Auth::forgetGuards();
    }

    public function test_login_pertama_akun_tidak_pernah_ditandai(): void
    {
        $user = $this->userWithPassword();

        $this->fakeGeolocations(['8.8.8.8' => ['city' => 'Mountain View', 'country' => 'United States']]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();

        $this->assertFalse(LoginLog::where('user_id', $user->id)->first()->is_unusual);
    }

    public function test_login_dari_ip_yang_sudah_dikenal_tidak_ditandai(): void
    {
        $user = $this->userWithPassword();

        $this->fakeGeolocations(['8.8.8.8' => ['city' => 'Mountain View', 'country' => 'United States']]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();
        $this->loginFrom($user, '8.8.8.8')->assertOk();

        $this->assertSame(2, LoginLog::where('user_id', $user->id)->count());
        $this->assertFalse(LoginLog::where('user_id', $user->id)->latest('id')->first()->is_unusual);
    }

    public function test_ip_baru_di_negara_sama_ditandai_risiko_sedang(): void
    {
        $user = $this->userWithPassword();

        $this->fakeGeolocations([
            '8.8.8.8' => ['city' => 'Mountain View', 'country' => 'United States'],
            '1.1.1.1' => ['city' => 'Los Angeles', 'country' => 'United States'],
        ]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();
        $this->loginFrom($user, '1.1.1.1')->assertOk();

        $latest = LoginLog::where('user_id', $user->id)->latest('id')->first();
        $this->assertTrue($latest->is_unusual);
        $this->assertSame('medium', $latest->risk_level);
    }

    public function test_ip_baru_di_negara_berbeda_ditandai_risiko_tinggi(): void
    {
        $user = $this->userWithPassword();

        $this->fakeGeolocations([
            '8.8.8.8' => ['city' => 'Jakarta', 'country' => 'Indonesia'],
            '1.1.1.1' => ['city' => 'Moscow', 'country' => 'Russia'],
        ]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();
        $this->loginFrom($user, '1.1.1.1')->assertOk();

        $latest = LoginLog::where('user_id', $user->id)->latest('id')->first();
        $this->assertTrue($latest->is_unusual);
        $this->assertSame('high', $latest->risk_level);
    }

    public function test_endpoint_pending_mengembalikan_login_yang_belum_direspons(): void
    {
        $user = $this->userWithPassword();
        $this->fakeGeolocations([
            '8.8.8.8' => ['city' => 'Jakarta', 'country' => 'Indonesia'],
            '1.1.1.1' => ['city' => 'Moscow', 'country' => 'Russia'],
        ]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();
        $this->loginFrom($user, '1.1.1.1')->assertOk();

        $this->actingAs($user, 'sanctum')
            ->getJson('/api/security/login-alert')
            ->assertOk()
            ->assertJsonPath('data.risk_level', 'high')
            ->assertJsonPath('data.ip_address', '1.1.1.1');
    }

    public function test_endpoint_pending_null_kalau_tidak_ada_yang_ditandai(): void
    {
        $user = $this->userWithPassword();
        $this->fakeGeolocations(['8.8.8.8' => ['city' => 'Jakarta', 'country' => 'Indonesia']]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();

        $this->actingAs($user, 'sanctum')
            ->getJson('/api/security/login-alert')
            ->assertOk()
            ->assertJsonPath('data', null);
    }

    public function test_konfirmasi_ini_saya_menandai_sudah_direspons_tanpa_mencabut_sesi(): void
    {
        $user = $this->userWithPassword();
        $this->fakeGeolocations([
            '8.8.8.8' => ['city' => 'Jakarta', 'country' => 'Indonesia'],
            '1.1.1.1' => ['city' => 'Moscow', 'country' => 'Russia'],
        ]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();
        $token = $this->loginFrom($user, '1.1.1.1')->assertOk()->json('access_token');
        $flagged = LoginLog::where('user_id', $user->id)->latest('id')->first();

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/security/login-alert/{$flagged->id}/acknowledge", ['action' => 'confirm'])
            ->assertOk();

        $flagged->refresh();
        $this->assertSame('confirm', $flagged->reviewed_action);
        $this->assertNotNull($flagged->reviewed_at);
        $this->assertSame(2, $user->tokens()->count());

        // Sudah direspons - tidak lagi muncul sebagai pending.
        $this->forgetCachedGuard();
        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/security/login-alert')
            ->assertOk()
            ->assertJsonPath('data', null);
    }

    public function test_amankan_akun_mencabut_seluruh_sesi_lain(): void
    {
        $user = $this->userWithPassword();
        $this->fakeGeolocations([
            '8.8.8.8' => ['city' => 'Jakarta', 'country' => 'Indonesia'],
            '1.1.1.1' => ['city' => 'Moscow', 'country' => 'Russia'],
        ]);
        $oldToken = $this->loginFrom($user, '8.8.8.8')->assertOk()->json('access_token');
        $newToken = $this->loginFrom($user, '1.1.1.1')->assertOk()->json('access_token');
        $flagged = LoginLog::where('user_id', $user->id)->latest('id')->first();

        $this->assertSame(2, $user->tokens()->count());

        $this->withHeader('Authorization', "Bearer {$newToken}")
            ->postJson("/api/security/login-alert/{$flagged->id}/acknowledge", ['action' => 'secure'])
            ->assertOk();

        // Token lama (sesi yang dicurigai) dicabut, token yang dipakai
        // untuk mengamankan akun tetap hidup.
        $this->assertSame(1, $user->fresh()->tokens()->count());
        $this->forgetCachedGuard();
        $this->withHeader('Authorization', "Bearer {$oldToken}")
            ->getJson('/api/user')
            ->assertUnauthorized();
        $this->forgetCachedGuard();
        $this->withHeader('Authorization', "Bearer {$newToken}")
            ->getJson('/api/user')
            ->assertOk();
    }

    public function test_tidak_bisa_merespons_milik_akun_lain(): void
    {
        $user = $this->userWithPassword();
        $this->fakeGeolocations([
            '8.8.8.8' => ['city' => 'Jakarta', 'country' => 'Indonesia'],
            '1.1.1.1' => ['city' => 'Moscow', 'country' => 'Russia'],
        ]);
        $this->loginFrom($user, '8.8.8.8')->assertOk();
        $this->loginFrom($user, '1.1.1.1')->assertOk();
        $flagged = LoginLog::where('user_id', $user->id)->latest('id')->first();

        $other = User::factory()->create();

        $this->actingAs($other, 'sanctum')
            ->postJson("/api/security/login-alert/{$flagged->id}/acknowledge", ['action' => 'confirm'])
            ->assertNotFound();
    }
}
