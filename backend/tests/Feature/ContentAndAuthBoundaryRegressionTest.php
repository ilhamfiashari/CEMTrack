<?php

namespace Tests\Feature;

use App\Models\EcoTip;
use App\Models\EmissionInsight;
use App\Models\PrivacyPolicy;
use App\Models\User;
use App\Support\PasswordHasher;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ContentAndAuthBoundaryRegressionTest extends TestCase
{
    use RefreshDatabase;

    public function test_legacy_bcrypt_user_can_still_verify_password_while_argon2id_is_default_driver(): void
    {
        $this->assertSame('argon2id', config('hashing.driver'));

        $bcryptHash = Hash::driver('bcrypt')->make('MigratedPass!2026');
        $this->assertStringStartsWith('$2y$', $bcryptHash);
        $this->assertTrue(PasswordHasher::check('MigratedPass!2026', $bcryptHash));
        $this->assertFalse(PasswordHasher::check('WrongPass!2026', $bcryptHash));
    }

    public function test_inactive_content_items_never_leak_to_public_endpoints_and_latest_policy_wins(): void
    {
        EcoTip::query()->delete();
        EmissionInsight::query()->delete();
        PrivacyPolicy::query()->delete();

        $user = User::factory()->create(['role' => 'user', 'is_active' => true]);
        $admin = User::factory()->create(['role' => 'admin', 'is_active' => true]);

        EcoTip::create(['title' => 'Active Tip', 'description' => 'Shown', 'sort_order' => 2, 'is_active' => true]);
        EcoTip::create(['title' => 'Hidden Tip', 'description' => 'Secret draft', 'sort_order' => 1, 'is_active' => false]);

        EmissionInsight::create(['title' => 'Active Insight', 'description' => 'Shown', 'sort_order' => 2, 'is_active' => true]);
        EmissionInsight::create(['title' => 'Hidden Insight', 'description' => 'Secret draft', 'sort_order' => 1, 'is_active' => false]);

        $older = PrivacyPolicy::create(['content' => 'Old Policy']);
        $older->forceFill(['created_at' => now()->subHours(2)])->save();
        $newer = PrivacyPolicy::create(['content' => 'Latest Policy']);
        $newer->forceFill(['created_at' => now()])->save();

        Sanctum::actingAs($user);
        $tips = $this->getJson('/api/eco-tips')->assertOk()->json('data');
        $this->assertCount(1, $tips);
        $this->assertSame('Active Tip', $tips[0]['title']);

        $insights = $this->getJson('/api/emission-insight')->assertOk()->json('data');
        $this->assertCount(1, $insights);
        $this->assertSame('Active Insight', $insights[0]['title']);

        $this->getJson('/api/privacy-policy')
            ->assertOk()
            ->assertJsonPath('data.id', $newer->id)
            ->assertJsonPath('data.content', 'Latest Policy');

        Sanctum::actingAs($admin);
        $this->getJson('/api/admin/eco-tips')->assertOk()->assertJsonCount(2, 'data');
        $this->getJson('/api/admin/emission-insight')->assertOk()->assertJsonCount(2, 'data');
    }
}
