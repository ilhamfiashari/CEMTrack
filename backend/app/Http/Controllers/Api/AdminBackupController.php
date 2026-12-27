<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\DataBackup;
use App\Models\User;
use App\Services\ActivityLogService;
use App\Services\BackupService;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

/**
 * "Backup Data" (Pengaturan > Data Aplikasi > App Data). Seluruh endpoint di
 * sini dibatasi superadmin lewat middleware route (lihat routes/api.php) -
 * bukan admin biasa - karena isi backup mencakup SELURUH data pengguna
 * (termasuk hash password & secret TOTP terenkripsi).
 *
 * restore() dua langkah (prepare -> restore dengan kode konfirmasi) supaya
 * tidak ada satu klik yang langsung menimpa database produksi - lihat
 * App\Services\BackupService untuk penjelasan kenapa upload file bebas untuk
 * restore TIDAK diimplementasikan.
 */
class AdminBackupController extends Controller
{
    public function __construct(
        private readonly BackupService $backups,
        private readonly ActivityLogService $activityLogs,
    ) {}

    private function serialize(DataBackup $backup): array
    {
        return [
            'id' => $backup->id,
            'filename' => $backup->filename,
            'size_bytes' => $backup->size_bytes,
            'includes' => $backup->includes,
            'type' => $backup->type,
            'status' => $backup->status,
            'failure_reason' => $backup->failure_reason,
            'created_by' => $backup->creator?->name,
            'created_at' => $backup->created_at->toIso8601String(),
        ];
    }

    public function index(Request $request)
    {
        $perPage = Pagination::perPage($request);
        $backups = DataBackup::with('creator')->orderByDesc('created_at')->paginate($perPage);

        $latestSuccess = DataBackup::where('status', DataBackup::STATUS_SUCCESS)
            ->orderByDesc('created_at')->first();

        return response()->json([
            'data' => collect($backups->items())->map(fn (DataBackup $b) => $this->serialize($b))->values(),
            'meta' => [
                'current_page' => $backups->currentPage(),
                'last_page' => $backups->lastPage(),
                'total' => $backups->total(),
            ],
            'summary' => [
                'total' => DataBackup::count(),
                'last_backup_at' => $latestSuccess?->created_at->toIso8601String(),
                'last_backup_size_bytes' => $latestSuccess?->size_bytes,
            ],
        ]);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'includes' => ['required', 'array', 'min:1'],
            'includes.*' => ['string', 'in:'.implode(',', DataBackup::SUPPORTED_INCLUDES)],
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        try {
            $backup = $this->backups->create($request->input('includes'), $request->user());
        } catch (\Throwable $e) {
            // Pesan aslinya memuat perintah, path, dan host database (CWE-209):
            // masuk log server, bukan ke layar.
            report($e);

            return response()->json(['message' => 'Gagal membuat backup. Rinciannya ada di log server.'], 500);
        }

        return response()->json([
            'message' => 'Backup berhasil dibuat.',
            'data' => $this->serialize($backup),
        ], 201);
    }

    public function download(Request $request, string $id)
    {
        // Cast manual (bukan type-hint `int $id`) - ID yang melebihi rentang
        // PHP_INT_MAX dari URL (mis. hasil fuzzing) membuat Laravel melempar
        // TypeError 500 saat binding ke parameter int asli. (int) cast di
        // sini jinak: nilai kelewat besar cuma membulat ke PHP_INT_MAX, yang
        // dijamin tidak cocok baris mana pun sehingga tetap 404 yang bersih.
        $id = (int) $id;
        $backup = DataBackup::find($id);
        if (! $backup || $backup->status !== DataBackup::STATUS_SUCCESS) {
            return response()->json(['message' => 'Backup tidak ditemukan.'], 404);
        }

        $path = storage_path('app/private/'.$backup->diskPath());
        if (! is_file($path)) {
            return response()->json(['message' => 'File backup tidak ditemukan di server.'], 404);
        }

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_BACKUP_DOWNLOAD,
            "Mengunduh backup {$backup->filename}",
        );

        return response()->download($path, $backup->filename);
    }

    /**
     * File backup diunduh lewat tab/jendela browser baru (sama seperti pola
     * download APK di halaman login) - itu TIDAK membawa header Authorization
     * Sanctum. Endpoint ini (dipanggil lewat API biasa, bearer token normal)
     * menghasilkan token sekali-pakai berumur pendek yang disisipkan ke URL
     * publik `GET /api/backups/{id}/download` (lihat routes/api.php) - bukan
     * token sesi yang sesungguhnya, jadi aman dipakai di URL/riwayat browser.
     */
    public function downloadToken(Request $request, string $id)
    {
        $id = (int) $id;
        $backup = DataBackup::find($id);
        if (! $backup || $backup->status !== DataBackup::STATUS_SUCCESS) {
            return response()->json(['message' => 'Backup tidak ditemukan.'], 404);
        }

        $token = Str::random(48);
        Cache::put("backup_download_token:{$token}", [
            'backup_id' => $backup->id,
            'user_id' => $request->user()->id,
        ], now()->addMinutes(2));

        return response()->json([
            'download_url' => url("/api/backups/{$backup->id}/download?token={$token}"),
        ]);
    }

    /**
     * Route PUBLIK (lihat routes/api.php) yang hanya menerima token sekali-
     * pakai dari downloadToken() di atas - BUKAN tanpa pengaman, token-nya
     * yang menggantikan peran Authorization header di sini.
     */
    public function downloadWithToken(Request $request, string $id)
    {
        $id = (int) $id;
        $token = (string) $request->query('token', '');
        // pull() = ambil sekaligus hanguskan, jadi dua unduhan bersamaan tidak
        // bisa memakai token yang sama.
        $payload = $token !== '' ? Cache::pull("backup_download_token:{$token}") : null;

        // Hak akses diperiksa lagi saat dipakai: superadmin yang baru saja
        // dinonaktifkan atau diturunkan perannya tidak boleh tetap mengunduh.
        $admin = is_array($payload) ? User::find($payload['user_id']) : null;

        if (! $admin || ! $admin->is_active || $admin->role !== 'superadmin'
            || (int) $payload['backup_id'] !== $id) {
            abort(403, 'Token unduhan tidak valid atau sudah kedaluwarsa.');
        }

        $backup = DataBackup::find($id);
        if (! $backup || $backup->status !== DataBackup::STATUS_SUCCESS) {
            abort(404, 'Backup tidak ditemukan.');
        }

        $path = storage_path('app/private/'.$backup->diskPath());
        if (! is_file($path)) {
            abort(404, 'File backup tidak ditemukan di server.');
        }

        $this->activityLogs->record(
            $admin,
            ActivityLog::TYPE_BACKUP_DOWNLOAD,
            "Mengunduh backup {$backup->filename}",
            $request,
        );

        return response()->download($path, $backup->filename);
    }

    public function destroy(Request $request, string $id)
    {
        $id = (int) $id;
        $backup = DataBackup::find($id);
        if (! $backup) {
            return response()->json(['message' => 'Backup tidak ditemukan.'], 404);
        }

        $path = storage_path('app/private/'.$backup->diskPath());
        if (is_file($path)) {
            unlink($path);
        }

        $filename = $backup->filename;
        $backup->delete();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_BACKUP_DELETE,
            "Menghapus backup {$filename}",
        );

        return response()->json(['message' => 'Backup berhasil dihapus.']);
    }

    /** Langkah 1 restore: hasilkan kode konfirmasi sekali-pakai, berlaku 2 menit. */
    public function prepareRestore(Request $request, string $id)
    {
        $id = (int) $id;
        $backup = DataBackup::find($id);
        if (! $backup || $backup->status !== DataBackup::STATUS_SUCCESS) {
            return response()->json(['message' => 'Backup tidak ditemukan.'], 404);
        }

        $code = (string) random_int(100000, 999999);
        Cache::put($this->confirmCacheKey($backup->id, $request->user()->id), $code, now()->addMinutes(2));

        return response()->json([
            'confirmation_code' => $code,
            'expires_in_seconds' => 120,
        ]);
    }

    /** Langkah 2 restore: eksekusi hanya kalau kode konfirmasi cocok & belum kedaluwarsa. */
    public function restore(Request $request, string $id)
    {
        $id = (int) $id;
        $backup = DataBackup::find($id);
        if (! $backup || $backup->status !== DataBackup::STATUS_SUCCESS) {
            return response()->json(['message' => 'Backup tidak ditemukan.'], 404);
        }

        $validator = Validator::make($request->all(), [
            'confirmation_code' => ['required', 'string'],
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $cacheKey = $this->confirmCacheKey($backup->id, $request->user()->id);
        // Sekali tebak: kode salah pun menghanguskan kode yang sedang berlaku.
        $expected = Cache::pull($cacheKey);

        if ($expected === null || ! hash_equals((string) $expected, (string) $request->input('confirmation_code'))) {
            return response()->json(['message' => 'Kode konfirmasi salah atau sudah kedaluwarsa.'], 422);
        }

        try {
            $this->backups->restore($backup, $request->user());
        } catch (\Throwable $e) {
            report($e);

            return response()->json(['message' => 'Gagal memulihkan data. Rinciannya ada di log server.'], 500);
        }

        return response()->json(['message' => 'Data berhasil dipulihkan.']);
    }

    private function confirmCacheKey(int $backupId, int $userId): string
    {
        return "backup_restore_confirm:{$backupId}:{$userId}";
    }
}
