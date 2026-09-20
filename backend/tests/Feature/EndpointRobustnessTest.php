<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

/**
 * Setiap endpoint dipukul dengan ID yang tidak wajar, payload kosong, tipe
 * data salah, dan string raksasa (CWE-20 Improper Input Validation, CWE-476
 * NULL Pointer Dereference, CWE-89 payload injeksi). Respons boleh 2xx/3xx/4xx,
 * TIDAK boleh 5xx - error 500 berarti ada input yang belum ditangani.
 */
class EndpointRobustnessTest extends TestCase
{
    use RefreshDatabase;

    /** @return array<int, mixed> */
    private function payloads(): array
    {
        $huge = str_repeat('A', 20000);

        return [
            [],
            ['x' => null],
            ['email' => ['a' => 'b'], 'password' => ['x'], 'name' => ['y'], 'id' => ['z'], 'token' => ['t'], 'code' => ['1']],
            ['email' => "' OR '1'='1", 'password' => "'; DROP TABLE users; --", 'name' => '<script>alert(1)</script>', 'search' => "%' OR 1=1 --", 'query' => "\" OR \"\"=\"", 'sort' => 'id; DROP TABLE users', 'period' => '../../etc/passwd'],
            ['name' => $huge, 'email' => $huge.'@x.com', 'description' => $huge, 'vehicle_name' => $huge, 'plate_number' => $huge, 'question' => $huge, 'answer' => $huge, 'title' => $huge, 'content' => $huge, 'appName' => $huge, 'version' => $huge, 'tip' => $huge, 'text' => $huge, 'insight' => $huge, 'body' => $huge, 'address' => $huge, 'phone' => $huge, 'user_name' => $huge, 'duration' => $huge, 'traffic_condition' => $huge, 'start_location_name' => $huge, 'end_location_name' => $huge, 'otp' => $huge, 'token' => $huge, 'current_password' => $huge, 'new_password' => $huge],
            ['per_page' => -1, 'page' => 'abc', 'vehicle_id' => 'x', 'start_date' => 'not-a-date', 'end_date' => [], 'year' => 'NaN', 'engine_capacity' => -5, 'distance' => 'abc', 'route_points' => 'nope', 'status' => ['x']],
            ['ids' => 'x', 'user_ids' => ['a', null], 'role' => ['admin'], 'is_active' => 'maybe', 'position' => 'first', 'items' => [['id' => 'a']], 'data' => 'x'],
        ];
    }

    /** @return array<int, string> */
    private function idCandidates(): array
    {
        return ['1', '999999', '0', '-1', 'abc', "1' OR '1'='1", '..%2F..%2Fetc%2Fpasswd', '9223372036854775808', '1.5'];
    }

    public function test_tidak_ada_endpoint_yang_menjawab_5xx_untuk_input_tidak_wajar(): void
    {
        Http::fake();          // tidak ada panggilan jaringan sungguhan (AI service, geocoding, ipapi)
        Mail::fake();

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

        foreach (Route::getRoutes() as $route) {
            $uri = ltrim($route->uri(), '/');
            // Route bawaan framework / file statis, bukan logika aplikasi.
            if (in_array($uri, ['up', 'sanctum/csrf-cookie', 'storage/{path}'], true) || $uri === '') {
                continue;
            }

            foreach ($route->methods() as $method) {
                if (in_array($method, ['HEAD', 'OPTIONS'], true)) {
                    continue;
                }

                $idSets = preg_match('/\{[^}]+\}/', $uri) ? $this->idCandidates() : [null];
                foreach ([$user, $superadmin] as $actor) {
                    foreach ($idSets as $id) {
                        $path = '/'.($id === null ? $uri : preg_replace('/\{[^}]+\}/', $id, $uri));
                        $payloads = $method === 'GET' ? [[]] : $this->payloads();

                        foreach ($payloads as $payload) {
                            $requests++;
                            $this->actingAs($actor, 'sanctum');
                            try {
                                $response = $method === 'GET'
                                    ? $this->getJson($path.'?'.http_build_query(['per_page' => 'x', 'page' => -1, 'search' => "' OR 1=1 --", 'sort' => 'id;--', 'period' => '../x', 'start_date' => 'zzz']))
                                    : $this->json($method, $path, $payload);
                                $status = $response->status();
                            } catch (\Throwable $e) {
                                $failures[] = "$method $path ({$actor->role}) -> EXCEPTION ".get_class($e).': '.substr($e->getMessage(), 0, 120);

                                continue;
                            }

                            if ($status >= 500) {
                                $detail = substr((string) ($response->json('message') ?? ''), 0, 110);
                                $failures[] = "$method $path ({$actor->role}) -> $status $detail";
                            }
                        }
                    }
                }
            }
        }

        $failures = array_values(array_unique($failures));
        $this->assertGreaterThan(500, $requests);
        $this->assertSame([], array_slice($failures, 0, 60), count($failures)." kombinasi berakhir 5xx dari $requests permintaan:\n".implode("\n", array_slice($failures, 0, 60)));
    }
}
