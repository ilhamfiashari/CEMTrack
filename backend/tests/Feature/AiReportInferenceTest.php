<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Factory;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AiReportInferenceTest extends TestCase
{
    use RefreshDatabase;

    public function test_guest_without_accept_header_receives_json_unauthorized(): void
    {
        $this->get('/api/admin/ai-report?period=weekly&model_type=LSTM')
            ->assertUnauthorized()
            ->assertHeader('Content-Type', 'application/json')
            ->assertJsonPath('message', 'Unauthenticated.');
    }

    public function test_admin_can_request_server_side_ai_report(): void
    {
        config([
            'services.ai_inference.url' => 'http://127.0.0.1:8100',
            'services.ai_inference.token' => 'test-internal-token',
        ]);
        Http::swap(new Factory);
        Http::preventStrayRequests();
        Http::fake([
            '127.0.0.1:8100/predict' => Http::response($this->inferenceResponse(), 200),
        ]);

        $admin = User::factory()->admin()->create();
        $response = $this->actingAs($admin)->getJson(
            '/api/admin/ai-report?period=weekly&model_type=LSTM'
        );

        $response->assertSuccessful()
            ->assertJsonPath('co2_prediction', 30)
            ->assertJsonPath('bensin_co2_prediction', 10)
            ->assertJsonPath('diesel_co2_prediction', 20)
            ->assertJsonCount(48, 'bensin_daily')
            ->assertJsonCount(4, 'co2_daily')
            ->assertJsonCount(1, 'actual_co2_daily');

        Http::assertSent(fn ($request) => $request->url() === 'http://127.0.0.1:8100/predict'
            && $request->header('X-Internal-Token')[0] === 'test-internal-token'
            && $request['model_type'] === 'LSTM'
            && count($request['data_bensin']) === 24
            && count($request['data_bensin'][0]) === 23
        );
    }

    public function test_regular_user_cannot_request_ai_report(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)
            ->getJson('/api/admin/ai-report?period=weekly&model_type=LSTM')
            ->assertForbidden();
    }

    public function test_ai_service_failure_returns_service_unavailable(): void
    {
        config(['services.ai_inference.url' => 'http://127.0.0.1:8100']);
        Http::swap(new Factory);
        Http::preventStrayRequests();
        Http::fake([
            '127.0.0.1:8100/predict' => Http::response(['detail' => 'failed'], 500),
        ]);

        $admin = User::factory()->admin()->create();
        $this->actingAs($admin)
            ->getJson('/api/admin/ai-report?period=weekly&model_type=N-BEATS')
            ->assertStatus(503)
            ->assertJsonStructure(['message']);
    }

    private function inferenceResponse(): array
    {
        $fuel = fn (float $factor) => [
            'co2' => 10 * $factor,
            'ch4' => 2 * $factor,
            'n2o' => 1 * $factor,
            'daily_totals' => array_fill(0, 48, 13 * $factor),
            'co2_daily' => array_fill(0, 48, 10 * $factor),
            'ch4_daily' => array_fill(0, 48, 2 * $factor),
            'n2o_daily' => array_fill(0, 48, 1 * $factor),
            'actual_co2_daily' => array_fill(0, 24, 5 * $factor),
            'actual_ch4_daily' => array_fill(0, 24, 1 * $factor),
            'actual_n2o_daily' => array_fill(0, 24, 0.5 * $factor),
        ];

        return [
            'model_type' => 'LSTM',
            'bensin' => $fuel(1),
            'diesel' => $fuel(2),
        ];
    }
}
