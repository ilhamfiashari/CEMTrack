<?php

namespace Tests\Fuzz;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

/**
 * Fuzz testing API: setiap route dipukul dengan badan JSON, query, dan segmen
 * path acak/termutasi (seed tetap -> deterministik, lihat FuzzGenerator).
 * EndpointRobustnessTest memakai daftar payload tetap; di sini inputnya
 * dibangkitkan, jadi mencakup kombinasi yang tidak terpikir saat menulis tes.
 *
 * Sifat yang dijaga, apa pun inputnya:
 *  1. tidak pernah 5xx / exception (CWE-20, CWE-476, CWE-755);
 *  2. respons tidak membocorkan stack trace, path server, atau pesan SQL (CWE-209);
 *  3. tamu (tanpa token) tidak pernah mendapat data pada route terproteksi;
 *  4. pengguna biasa tidak pernah menembus route admin (CWE-285).
 */
class ApiFuzzTest extends TestCase
{
    use RefreshDatabase;

    private const LEAK_PATTERNS = [
        '/Stack trace/i', '/#\d+ \/[^\s]*vendor\//', '/\/var\/www\//', '/\/Users\/[^\s"]+/', '/SQLSTATE\[/',
        '/Illuminate\\\\/', '/Doctrine\\\\/', '/You have an error in your SQL syntax/i',
    ];

    public function test_route_tidak_pernah_5xx_atau_membocorkan_internal_untuk_input_acak(): void
    {
        Http::fake();
        Mail::fake();
        // Produksi berjalan dengan APP_DEBUG=false; halaman debug sengaja memuat path & trace.
        config(['app.debug' => false]);

        $seed = FuzzGenerator::seedFromEnv();
        $iterations = FuzzGenerator::iterationsFromEnv();
        $fuzz = new FuzzGenerator($seed);

        $superadmin = User::factory()->create(['role' => 'superadmin']);
        $user = User::factory()->create(['role' => 'user']);
        $vehicle = Vehicle::create([
            'user_id' => $user->id, 'vehicle_name' => 'Uji', 'fuel_type' => 'Bensin', 'year' => 2016,
            'engine_capacity' => 1500, 'status' => 'aktif', 'plate_number' => 'B1234XYZ',
        ]);
        ChemTracking::create([
            'user_id' => $user->id, 'vehicle_id' => $vehicle->id, 'distance' => 5, 'duration' => '00:10:00',
            'co2' => 100, 'ch4' => 1, 'n2o' => 1, 'start_time' => now()->subHour(), 'end_time' => now(),
        ]);

        $failures = [];
        $requests = 0;
        $skip = ['up', 'sanctum/csrf-cookie', 'storage/{path}', ''];

        foreach (Route::getRoutes() as $route) {
            $uri = ltrim($route->uri(), '/');
            if (in_array($uri, $skip, true)) {
                continue;
            }

            foreach ($route->methods() as $method) {
                if (in_array($method, ['HEAD', 'OPTIONS'], true)) {
                    continue;
                }

                foreach ([null, $user, $superadmin] as $actor) {
                    for ($i = 0; $i < $iterations; $i++) {
                        $path = '/'.preg_replace_callback('/\{[^}]+\}/', function () use ($fuzz, $vehicle) {
                            return mt_rand(0, 2) === 0 ? (string) $vehicle->id : $fuzz->pathSegment();
                        }, $uri);
                        $query = $fuzz->query();
                        $url = $path.($query ? '?'.http_build_query($query) : '');
                        $body = $fuzz->body();
                        $label = "$method $path (".($actor?->role ?? 'tamu').')';

                        $actor ? $this->actingAs($actor, 'sanctum') : $this->app['auth']->forgetGuards();
                        $requests++;

                        try {
                            $response = $method === 'GET' ? $this->getJson($url) : $this->json($method, $url, $body);
                        } catch (\Throwable $e) {
                            $failures[] = "$label EXCEPTION ".get_class($e).': '.substr($e->getMessage(), 0, 100);

                            continue;
                        }

                        $status = $response->status();
                        $content = (string) $response->getContent();

                        if ($status >= 500) {
                            $failures[] = "$label -> $status ".substr((string) ($response->json('message') ?? ''), 0, 90);
                        }
                        foreach (self::LEAK_PATTERNS as $pattern) {
                            if (preg_match($pattern, $content)) {
                                preg_match($pattern, $content, $hit);
                                $failures[] = "$label -> kebocoran internal ($pattern) ".substr($hit[0] ?? '', 0, 80);
                                break;
                            }
                        }
                        if ($actor === null && $status < 300 && ! $this->isPublicRoute($route)) {
                            $failures[] = "$label -> tamu mendapat $status pada route terproteksi";
                        }
                        if ($actor?->role === 'user' && $status < 300 && str_starts_with($uri, 'api/admin') && ! str_contains($uri, 'admin/login')) {
                            $failures[] = "$label -> pengguna biasa mendapat $status pada route admin";
                        }
                    }
                }
            }
        }

        $failures = array_values(array_unique($failures));
        $this->assertGreaterThan(300, $requests);
        $this->assertSame(
            [],
            array_slice($failures, 0, 60),
            "FUZZ_SEED=$seed: ".count($failures)." pelanggaran dari $requests permintaan:\n".implode("\n", array_slice($failures, 0, 60)),
        );
    }

    private function isPublicRoute(\Illuminate\Routing\Route $route): bool
    {
        foreach ($route->gatherMiddleware() as $middleware) {
            if (is_string($middleware) && (str_starts_with($middleware, 'auth') || str_contains($middleware, 'admin') || str_contains($middleware, 'role'))) {
                return false;
            }
        }

        return true;
    }
}
