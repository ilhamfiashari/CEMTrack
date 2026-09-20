<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SecurityHeadersTest extends TestCase
{
    use RefreshDatabase;

    public function test_respons_api_membawa_header_keamanan_dan_tidak_di_cache(): void
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user, 'sanctum')->getJson('/api/user')->assertOk();

        $response->assertHeader('X-Content-Type-Options', 'nosniff');
        $response->assertHeader('Content-Security-Policy', "default-src 'none'; frame-ancestors 'none'");
        $response->assertHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
        $this->assertStringContainsString('no-store', (string) $response->headers->get('Cache-Control'));
        $this->assertFalse($response->headers->has('X-Powered-By'));
    }

    public function test_respons_error_dan_penolakan_juga_membawa_header_keamanan(): void
    {
        foreach ([
            $this->getJson('/api/user'),                 // 401
            $this->postJson('/api/login', []),           // 422
            $this->getJson('/api/route-tidak-ada'),      // 404
        ] as $response) {
            $response->assertHeader('X-Content-Type-Options', 'nosniff');
            $this->assertNotEmpty($response->headers->get('Content-Security-Policy'));
        }
    }

    public function test_halaman_html_memakai_csp_berbasis_nonce(): void
    {
        $response = $this->get('/verify-email/token-tidak-valid');

        $csp = (string) $response->headers->get('Content-Security-Policy');
        $this->assertMatchesRegularExpression("/script-src 'nonce-[A-Za-z0-9+\\/=]+'/", $csp);
        $this->assertStringContainsString("frame-ancestors 'none'", $csp);
        $this->assertStringNotContainsString("script-src 'unsafe-inline'", $csp);
        $this->assertStringNotContainsString("'unsafe-eval'", $csp);
        $response->assertHeader('X-Frame-Options', 'DENY');
    }

    public function test_media_publik_boleh_di_cache_tetapi_tetap_nosniff(): void
    {
        $response = $this->get('/api/media/users/tidak-ada.png');

        $response->assertNotFound();
        $response->assertHeader('X-Content-Type-Options', 'nosniff');
    }

    public function test_media_menolak_path_traversal_dan_nama_file_berbahaya(): void
    {
        foreach ([
            '/api/media/users/..%2F..%2F.env',
            '/api/media/users/../../.env',
            '/api/media/..%2Fusers/x.png',
            '/api/media/users/shell.php',
            '/api/media/users/x.png.php',
            '/api/media/users/x.png%00.php',
            '/api/media/private/x.png',
            '/api/media/users/.env',
        ] as $url) {
            $status = $this->get($url)->status();
            $this->assertContains($status, [400, 404], "$url -> $status");
        }
    }

    public function test_disk_privat_laravel_tidak_dapat_dibaca_tanpa_url_bertanda_tangan(): void
    {
        \Illuminate\Support\Facades\Storage::disk('local')->put('rahasia.txt', 'sangat rahasia');

        $get = $this->get('/storage/rahasia.txt');
        $this->assertContains($get->status(), [403, 404]);
        $this->assertStringNotContainsString('sangat rahasia', (string) $get->getContent());
        $this->assertContains($this->put('/storage/baru.txt', ['x' => 'y'])->status(), [403, 404]);

        \Illuminate\Support\Facades\Storage::disk('local')->delete('rahasia.txt');
    }
}
