<?php

namespace Tests\Feature;

use App\Models\About;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AboutVersionMigrationTest extends TestCase
{
    use RefreshDatabase;

    private function runMigration(): void
    {
        $migration = require database_path('migrations/2026_09_20_130000_set_about_version_to_1_3_0.php');
        $migration->up();
    }

    public function test_menambah_baris_about_terbaru_dengan_versi_1_3_0_dan_menyalin_isinya(): void
    {
        About::create(['app_name' => 'CEMTrack', 'version' => '1.2.0', 'description' => 'Deskripsi lama']);
        About::create(['app_name' => 'CEMTrack App', 'version' => '1.2.0', 'description' => 'Deskripsi terbaru']);

        $this->runMigration();

        $latest = About::latest('id')->first();
        $this->assertSame('1.3.0', $latest->version);
        $this->assertSame('CEMTrack App', $latest->app_name);
        $this->assertSame('Deskripsi terbaru', $latest->description);
        $this->assertSame(3, About::count());
    }

    public function test_aman_diulang_dan_tidak_menduplikasi(): void
    {
        About::create(['app_name' => 'CEMTrack', 'version' => '1.2.0', 'description' => 'x']);

        $this->runMigration();
        $this->runMigration();

        $this->assertSame(2, About::count());
    }

    public function test_tabel_kosong_tidak_melakukan_apa_apa(): void
    {
        $this->runMigration();

        $this->assertSame(0, DB::table('abouts')->count());
    }

    public function test_endpoint_about_menyajikan_versi_terbaru(): void
    {
        // Baris lama berumur berhari-hari (seperti di produksi); endpoint memakai
        // About::latest() yang mengurutkan berdasarkan created_at.
        DB::table('abouts')->insert([
            'app_name' => 'CEMTrack',
            'version' => '1.2.0',
            'description' => 'x',
            'created_at' => now()->subDays(5),
            'updated_at' => now()->subDays(5),
        ]);
        $this->runMigration();

        $user = \App\Models\User::factory()->create();
        $this->actingAs($user, 'sanctum')
            ->getJson('/api/about')
            ->assertOk()
            ->assertJsonPath('data.version', '1.3.0');
    }
}
