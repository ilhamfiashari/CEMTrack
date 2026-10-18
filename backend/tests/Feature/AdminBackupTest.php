<?php

namespace Tests\Feature;

use App\Models\DataBackup;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Tests\TestCase;

class AdminBackupTest extends TestCase
{
    use RefreshDatabase;

    /** BackupService menulis file zip SUNGGUHAN ke disk - itu tidak ikut rollback transaksi RefreshDatabase, jadi harus dibersihkan manual. */
    protected function tearDown(): void
    {
        File::deleteDirectory(storage_path('app/private/backups'));
        parent::tearDown();
    }

    public function test_regular_admin_cannot_access_backups(): void
    {
        $admin = User::factory()->admin()->create();

        $this->actingAs($admin)->getJson('/api/admin/backups')->assertForbidden();
        $this->actingAs($admin)
            ->postJson('/api/admin/backups', ['includes' => ['database']])
            ->assertForbidden();
    }

    public function test_regular_user_cannot_access_backups(): void
    {
        $user = User::factory()->create();

        $this->actingAs($user)->getJson('/api/admin/backups')->assertForbidden();
    }

    public function test_superadmin_can_create_and_list_a_backup(): void
    {
        $superadmin = User::factory()->superadmin()->create();

        $response = $this->actingAs($superadmin)->postJson('/api/admin/backups', [
            'includes' => ['database'],
        ]);

        $response->assertCreated();
        $this->assertSame('success', $response->json('data.status'));
        $this->assertDatabaseHas('data_backups', ['status' => 'success', 'type' => 'manual']);
        $this->assertDatabaseHas('activity_logs', [
            'user_id' => $superadmin->id,
            'type' => 'backup_create',
        ]);

        $backupId = $response->json('data.id');
        $backup = DataBackup::find($backupId);
        $this->assertFileExists(storage_path('app/private/'.$backup->diskPath()));

        $list = $this->actingAs($superadmin)->getJson('/api/admin/backups');
        $list->assertOk();
        $this->assertSame(1, $list->json('summary.total'));
    }

    public function test_create_rejects_unknown_include(): void
    {
        $superadmin = User::factory()->superadmin()->create();

        $this->actingAs($superadmin)
            ->postJson('/api/admin/backups', ['includes' => ['everything']])
            ->assertStatus(422);
    }

    public function test_superadmin_can_download_and_delete_a_backup(): void
    {
        $superadmin = User::factory()->superadmin()->create();
        $create = $this->actingAs($superadmin)->postJson('/api/admin/backups', ['includes' => ['database']]);
        $id = $create->json('data.id');

        $this->actingAs($superadmin)->get("/api/admin/backups/{$id}/download")->assertOk();

        // Alur unduh lewat browser: token sekali-pakai, lalu URL publik yang
        // memakainya - lihat AdminBackupController::downloadToken()/
        // downloadWithToken().
        $tokenResponse = $this->actingAs($superadmin)
            ->postJson("/api/admin/backups/{$id}/download/token");
        $tokenResponse->assertOk();
        $downloadUrl = $tokenResponse->json('download_url');
        $token = [];
        parse_str(parse_url($downloadUrl, PHP_URL_QUERY), $token);

        $this->get("/api/backups/{$id}/download?token={$token['token']}")->assertOk();

        // Token sekali-pakai - percobaan kedua ditolak.
        $this->get("/api/backups/{$id}/download?token={$token['token']}")->assertForbidden();

        // Token acak/sembarangan tanpa pernah di-generate juga ditolak.
        $this->get("/api/backups/{$id}/download?token=not-a-real-token")->assertForbidden();

        $this->actingAs($superadmin)->deleteJson("/api/admin/backups/{$id}")->assertOk();
        $this->assertDatabaseMissing('data_backups', ['id' => $id]);
    }

    public function test_restore_requires_a_matching_confirmation_code(): void
    {
        // RefreshDatabase membungkus test ini dalam satu transaksi yang
        // belum di-commit. mysqldump/mysql yang dipanggil BackupService lewat
        // proses TERPISAH punya koneksi MySQL sendiri - dengan isolasi
        // REPEATABLE READ bawaan, proses itu tidak akan melihat baris yang
        // masih uncommitted di transaksi test ini (dump-nya jadi kosong),
        // dan DROP/CREATE TABLE-nya akan diam menunggu metadata lock yang
        // dipegang transaksi ini sampai timeout (bukan perilaku di
        // production - request normal tidak menahan transaksi sepanjang
        // ini). Commit dulu di awal supaya seluruh data test ini nyata
        // terlihat & tidak ada lock yang menghalangi proses eksternal.
        DB::commit();

        $superadmin = User::factory()->superadmin()->create();
        $create = $this->actingAs($superadmin)->postJson('/api/admin/backups', ['includes' => ['database']]);
        $id = $create->json('data.id');

        // Tanpa kode yang benar - harus ditolak, bukan langsung restore.
        $this->actingAs($superadmin)
            ->postJson("/api/admin/backups/{$id}/restore", ['confirmation_code' => '000000'])
            ->assertStatus(422);

        $prepare = $this->actingAs($superadmin)->postJson("/api/admin/backups/{$id}/restore/prepare");
        $prepare->assertOk();
        $code = $prepare->json('confirmation_code');
        $this->assertNotEmpty($code);

        $restore = $this->actingAs($superadmin)
            ->postJson("/api/admin/backups/{$id}/restore", ['confirmation_code' => $code]);

        $restore->assertOk();

        $this->assertDatabaseHas('activity_logs', [
            'user_id' => $superadmin->id,
            'type' => 'backup_restore',
        ]);

        // Backup otomatis "sebelum restore" harus ikut tercatat di riwayat.
        $this->assertDatabaseHas('data_backups', ['type' => 'auto_before_restore']);

        // Kode sekali-pakai - percobaan kedua dengan kode yang sama ditolak.
        $this->actingAs($superadmin)
            ->postJson("/api/admin/backups/{$id}/restore", ['confirmation_code' => $code])
            ->assertStatus(422);

        // DB::commit() di atas membuat seluruh baris test ini NYATA tersimpan
        // di cemtrack_test (di luar jangkauan rollback transaksi
        // RefreshDatabase) - bersihkan manual supaya tidak bocor ke test
        // file lain yang berjalan sesudahnya di proses yang sama.
        DB::table('activity_logs')->where('user_id', $superadmin->id)->delete();
        DB::table('data_backups')->delete();
        $superadmin->delete();
    }
}
