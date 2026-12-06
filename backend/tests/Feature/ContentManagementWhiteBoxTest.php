<?php

namespace Tests\Feature;

use App\Models\EcoTip;
use App\Models\EmissionInsight;
use App\Models\PrivacyPolicy;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ContentManagementWhiteBoxTest extends TestCase
{
    use RefreshDatabase;

    private function createUser(string $role = 'user'): User
    {
        return User::factory()->create([
            'role' => $role,
            'is_active' => true,
        ]);
    }

    public function test_eco_tips_crud_sorting_visibility_and_authorization(): void
    {
        EcoTip::query()->delete();
        $admin = $this->createUser('admin');
        $user = $this->createUser('user');

        // Seed tips with mixed sort_order and active flags
        $inactive = EcoTip::create([
            'title' => 'Tip Nonaktif',
            'description' => 'Tidak boleh muncul di endpoint publik.',
            'sort_order' => 1,
            'is_active' => false,
        ]);
        $second = EcoTip::create([
            'title' => 'Tip Urutan Dua',
            'description' => 'Periksa tekanan ban secara berkala.',
            'sort_order' => 20,
            'is_active' => true,
        ]);
        $first = EcoTip::create([
            'title' => 'Tip Urutan Satu',
            'description' => 'Jaga kecepatan stabil di 40-60 km/jam.',
            'sort_order' => 10,
            'is_active' => true,
        ]);

        // Public index returns only active tips ordered by sort_order
        Sanctum::actingAs($user);
        $this->getJson('/api/eco-tips')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $first->id)
            ->assertJsonPath('data.1.id', $second->id);

        // Non-admin is forbidden from admin eco-tips endpoints
        $this->getJson('/api/admin/eco-tips')->assertForbidden();
        $this->postJson('/api/admin/eco-tips', [
            'title' => 'Unauthorized',
            'description' => 'Should fail',
        ])->assertForbidden();

        // Admin index sees all tips including inactive
        Sanctum::actingAs($admin);
        $this->getJson('/api/admin/eco-tips')
            ->assertOk()
            ->assertJsonCount(3, 'data')
            ->assertJsonPath('data.0.id', $inactive->id);

        // Validation boundaries on store
        $this->postJson('/api/admin/eco-tips', [
            'title' => str_repeat('A', 101),
            'description' => '',
            'sort_order' => -1,
        ])->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'description', 'sort_order']);

        // Store with defaults
        $created = $this->postJson('/api/admin/eco-tips', [
            'title' => 'Tip Baru QA',
            'description' => 'Matikan mesin saat berhenti lebih dari 1 menit.',
        ])->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.sort_order', 0)
            ->assertJsonPath('data.is_active', true);

        $createdId = $created->json('data.id');

        // Update existing tip
        $this->putJson("/api/admin/eco-tips/{$createdId}", [
            'title' => 'Tip Diperbarui QA',
            'description' => 'Gunakan bahan bakar sesuai oktan mesin.',
            'sort_order' => 5,
            'is_active' => false,
        ])->assertOk()
            ->assertJsonPath('data.title', 'Tip Diperbarui QA')
            ->assertJsonPath('data.sort_order', 5)
            ->assertJsonPath('data.is_active', false);

        // Update missing returns 404
        $this->putJson('/api/admin/eco-tips/999999', [
            'title' => 'Missing',
            'description' => 'Missing',
        ])->assertNotFound();

        // Delete existing tip and verify 404 on second delete
        $this->deleteJson("/api/admin/eco-tips/{$createdId}")
            ->assertOk()
            ->assertJsonPath('success', true);
        $this->deleteJson("/api/admin/eco-tips/{$createdId}")
            ->assertNotFound();
    }

    public function test_emission_insights_crud_sorting_visibility_and_authorization(): void
    {
        EmissionInsight::query()->delete();
        $admin = $this->createUser('admin');
        $user = $this->createUser('user');

        $hidden = EmissionInsight::create([
            'title' => 'Draft Insight',
            'description' => 'Belum dipublikasikan.',
            'sort_order' => 0,
            'is_active' => false,
        ]);
        $activeLate = EmissionInsight::create([
            'title' => 'Insight B',
            'description' => 'Deskripsi B.',
            'sort_order' => 15,
            'is_active' => true,
        ]);
        $activeEarly = EmissionInsight::create([
            'title' => 'Insight A',
            'description' => 'Deskripsi A.',
            'sort_order' => 5,
            'is_active' => true,
        ]);

        Sanctum::actingAs($user);
        $this->getJson('/api/emission-insight')
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $activeEarly->id)
            ->assertJsonPath('data.1.id', $activeLate->id);

        $this->postJson('/api/admin/emission-insight', [
            'title' => 'Blocked',
            'description' => 'Blocked',
        ])->assertForbidden();

        Sanctum::actingAs($admin);
        $this->getJson('/api/admin/emission-insight')
            ->assertOk()
            ->assertJsonCount(3, 'data')
            ->assertJsonPath('data.0.id', $hidden->id);

        $this->postJson('/api/admin/emission-insight', [
            'title' => '',
            'description' => str_repeat('X', 501),
        ])->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'description']);

        $created = $this->postJson('/api/admin/emission-insight', [
            'title' => 'Fakta Emisi QA',
            'description' => 'Servis rutin membantu menurunkan emisi gas buang.',
            'sort_order' => 2,
            'is_active' => true,
        ])->assertOk()
            ->assertJsonPath('data.title', 'Fakta Emisi QA');

        $id = $created->json('data.id');

        $this->putJson("/api/admin/emission-insight/{$id}", [
            'title' => 'Fakta Emisi Revisi',
            'description' => 'Filter udara bersih menjaga pembakaran optimal.',
        ])->assertOk()
            ->assertJsonPath('data.title', 'Fakta Emisi Revisi')
            ->assertJsonPath('data.sort_order', 2);

        $this->deleteJson("/api/admin/emission-insight/{$id}")
            ->assertOk()
            ->assertJsonPath('success', true);
        $this->deleteJson("/api/admin/emission-insight/{$id}")
            ->assertNotFound();
    }

    public function test_privacy_policy_read_update_validation_and_authorization(): void
    {
        PrivacyPolicy::query()->delete();
        $admin = $this->createUser('admin');
        $user = $this->createUser('user');

        $v1 = PrivacyPolicy::create(['content' => 'Kebijakan Privasi Versi 1']);
        $v1->forceFill(['created_at' => now()->subDay()])->save();

        Sanctum::actingAs($user);
        $this->getJson('/api/privacy-policy')
            ->assertOk()
            ->assertJsonPath('data.content', 'Kebijakan Privasi Versi 1');

        $this->postJson('/api/admin/privacy-policy', [
            'content' => 'Upaya user biasa',
        ])->assertForbidden();

        Sanctum::actingAs($admin);
        $this->postJson('/api/admin/privacy-policy', [
            'content' => '',
        ])->assertStatus(422)
            ->assertJsonValidationErrors(['content']);

        $this->postJson('/api/admin/privacy-policy', [
            'content' => str_repeat('P', 20001),
        ])->assertStatus(422)
            ->assertJsonValidationErrors(['content']);

        $this->postJson('/api/admin/privacy-policy', [
            'content' => 'Kebijakan Privasi Versi 2 QA',
        ])->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.content', 'Kebijakan Privasi Versi 2 QA');

        // Latest policy is served to users
        Sanctum::actingAs($user);
        $this->getJson('/api/privacy-policy')
            ->assertOk()
            ->assertJsonPath('data.content', 'Kebijakan Privasi Versi 2 QA');
    }
}
