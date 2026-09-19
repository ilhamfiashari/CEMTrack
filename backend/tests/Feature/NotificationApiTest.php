<?php

namespace Tests\Feature;

use App\Models\ChemTracking;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class NotificationApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_view_all_notifications_memuat_semua_riwayat_user_bukan_hanya_50_terbaru(): void
    {
        $user = User::factory()->create();
        ChemTracking::factory()->count(51)->create(['user_id' => $user->id]);

        $this->actingAs($user, 'sanctum')
            ->getJson('/api/notifications')
            ->assertSuccessful()
            ->assertJsonCount(51, 'data');
    }
}
