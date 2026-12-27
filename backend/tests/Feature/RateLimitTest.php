<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Pembatasan laju permintaan (rate limiting) di endpoint autentikasi.
 *
 * Tanpa ini, endpoint login terbuka untuk percobaan password otomatis
 * tanpa batas. Angka batasnya sengaja longgar supaya pengguna asli yang
 * salah ketik beberapa kali tidak ikut terkunci - yang dicegah adalah
 * percobaan bertubi-tubi oleh skrip.
 */
class RateLimitTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        Mail::fake();
        // Jangan pernah menghubungi Nominatim/OSM sungguhan dari pengujian:
        // layanannya gratis dengan batas 1 permintaan/detik, dan pengujian
        // tidak boleh bergantung pada jaringan.
        Http::preventStrayRequests();
        Http::fake(['*' => Http::response(['display_name' => 'Lokasi Uji'], 200)]);
    }

    public function test_login_diblokir_setelah_lima_percobaan_gagal(): void
    {
        User::factory()->create([
            'email' => 'korban@example.com',
            'password' => Hash::make('PasswordAsli123'),
        ]);

        // Lima percobaan pertama masih dilayani (walau passwordnya salah).
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/login', [
                'email' => 'korban@example.com',
                'password' => 'tebakan-' . $i,
            ])->assertStatus(401);
        }

        // Percobaan keenam sudah ditolak oleh pembatas laju.
        $this->postJson('/api/login', [
            'email' => 'korban@example.com',
            'password' => 'tebakan-6',
        ])->assertStatus(429);
    }

    public function test_pembatas_login_tetap_berlaku_walau_password_benar(): void
    {
        User::factory()->create([
            'email' => 'korban2@example.com',
            'password' => Hash::make('PasswordAsli123'),
        ]);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/login', [
                'email' => 'korban2@example.com',
                'password' => 'salah',
            ])->assertStatus(401);
        }

        // Penyerang yang akhirnya menebak benar tetap terhalang.
        $this->postJson('/api/login', [
            'email' => 'korban2@example.com',
            'password' => 'PasswordAsli123',
        ])->assertStatus(429);
    }

    public function test_pendaftaran_dibatasi_lima_kali_per_menit(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/register', [
                'name' => 'Spam ' . $i,
                'user_name' => 'spam' . $i,
                'email' => "spam{$i}@example.com",
                'password' => 'Perjalanan123',
                'password_confirmation' => 'Perjalanan123',
            ])->assertStatus(201);
        }

        $this->postJson('/api/register', [
            'name' => 'Spam 6',
            'user_name' => 'spam6',
            'email' => 'spam6@example.com',
            'password' => 'Perjalanan123',
            'password_confirmation' => 'Perjalanan123',
        ])->assertStatus(429);
    }

    public function test_lupa_password_dibatasi_tiga_kali_per_jam(): void
    {
        User::factory()->create(['email' => 'lupa.rate@example.com']);

        for ($i = 0; $i < 3; $i++) {
            $this->postJson('/api/forgot-password', ['email' => 'lupa.rate@example.com'])
                ->assertSuccessful();
        }

        $this->postJson('/api/forgot-password', ['email' => 'lupa.rate@example.com'])
            ->assertStatus(429);
    }

    public function test_kuota_tiap_endpoint_publik_dihitung_terpisah(): void
    {
        // Regresi: sebelumnya seluruh route publik memakai pembatas inline
        // tanpa prefiks, dan untuk pengguna tanpa login Laravel menyusun
        // kunci throttle dari sha1(domain|IP) saja - tanpa komponen route.
        // Akibatnya keenam route berbagi satu penghitung: 3x salah password
        // sudah menghabiskan jatah /forgot-password yang cuma 3 per menit,
        // sehingga pengguna yang benar-benar lupa password malah terkunci.
        User::factory()->create([
            'email' => 'lupa.terpisah@example.com',
            'password' => Hash::make('PasswordAsli123'),
        ]);

        for ($i = 0; $i < 3; $i++) {
            $this->postJson('/api/login', [
                'email' => 'lupa.terpisah@example.com',
                'password' => 'salah-' . $i,
            ])->assertStatus(401);
        }

        // Kuota lupa password sama sekali belum tersentuh, jadi permintaan
        // pertama harus tetap dilayani.
        $this->postJson('/api/forgot-password', ['email' => 'lupa.terpisah@example.com'])
            ->assertSuccessful();

        // Sebaliknya juga: memakai jatah lupa password sampai habis tidak
        // boleh ikut mengunci endpoint login.
        for ($i = 0; $i < 2; $i++) {
            $this->postJson('/api/forgot-password', ['email' => 'lupa.terpisah@example.com'])
                ->assertSuccessful();
        }
        $this->postJson('/api/forgot-password', ['email' => 'lupa.terpisah@example.com'])
            ->assertStatus(429);

        $this->postJson('/api/login', [
            'email' => 'lupa.terpisah@example.com',
            'password' => 'PasswordAsli123',
        ])->assertStatus(200);
    }

    public function test_reverse_geocode_dibatasi_dua_puluh_kali_per_menit(): void
    {
        // Layanan Nominatim/OSM gratis membatasi 1 permintaan per detik
        // untuk seluruh aplikasi - satu pengguna yang menghujani endpoint
        // ini bisa membuat IP server diblokir.
        $user = User::factory()->create();

        for ($i = 0; $i < 20; $i++) {
            $this->actingAs($user)->getJson('/api/geocode/reverse?lat=-5.35&lng=105.31')
                ->assertStatus(200);
        }

        $this->actingAs($user)->getJson('/api/geocode/reverse?lat=-5.35&lng=105.31')
            ->assertStatus(429);
    }
}
