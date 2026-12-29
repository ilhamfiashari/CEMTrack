<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\LoginAttempt;
use App\Models\LoginLog;
use App\Models\SecurityPolicy;
use App\Models\User;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Backend untuk halaman "Keamanan & Akses" (Admin Console). Visibilitas
 * peran di SETIAP method di sini mengikuti aturan yang sama persis dengan
 * AdminController::users()/delete(): superadmin melihat/mengelola user DAN
 * admin, admin biasa hanya user; akun superadmin tidak pernah tampil ke
 * admin biasa di jalur manapun di sini.
 */
class AdminSecurityController extends Controller
{
    private function visibleRoles(Request $request): array
    {
        return $request->user()->role === 'superadmin' ? ['user', 'admin'] : ['user'];
    }

    /** 4 kartu ringkasan di puncak halaman (Total/Superadmin/Admin/User). */
    public function stats(Request $request)
    {
        $isSuperadmin = $request->user()->role === 'superadmin';
        $since = now()->subDays(30);

        $counts = User::selectRaw('role, count(*) as total')->groupBy('role')->pluck('total', 'role');
        $newCounts = User::where('created_at', '>=', $since)
            ->selectRaw('role, count(*) as total')->groupBy('role')->pluck('total', 'role');

        $roleStat = fn (string $role) => [
            'total' => (int) ($counts[$role] ?? 0),
            'new_last_30_days' => (int) ($newCounts[$role] ?? 0),
        ];

        $data = [
            'admin' => $roleStat('admin'),
            'user' => $roleStat('user'),
            // Jumlah superadmin TETAP disembunyikan dari admin biasa - sama
            // seperti akun superadmin yang tidak pernah muncul di list mana
            // pun (lihat AdminController::users()).
            'superadmin' => $isSuperadmin ? $roleStat('superadmin') : null,
        ];

        $totals = collect($data)->filter()->values();
        $data['total'] = [
            'total' => (int) $totals->sum('total'),
            'new_last_30_days' => (int) $totals->sum('new_last_30_days'),
        ];

        return response()->json(['data' => $data]);
    }

    /**
     * Sesi login yang MASIH aktif (token Sanctum-nya belum dicabut/
     * kedaluwarsa) - baris login_logs yang token_id-nya masih ada di
     * personal_access_tokens, lihat AuthController::completeLogin().
     */
    public function sessions(Request $request)
    {
        $visibleRoles = $this->visibleRoles($request);
        $perPage = Pagination::perPage($request);

        $query = LoginLog::query()
            ->whereNotNull('token_id')
            ->whereHas('user', fn ($q) => $q->whereIn('role', $visibleRoles))
            // Sesi "aktif" = token_id-nya MASIH ada di personal_access_tokens
            // (belum dicabut lewat logout/revokeSession, belum kedaluwarsa
            // lewat idle timeout - lihat AppServiceProvider).
            ->whereExists(function ($sub) {
                $sub->selectRaw('1')
                    ->from('personal_access_tokens')
                    ->whereColumn('personal_access_tokens.id', 'login_logs.token_id');
            })
            ->with('user:id,name,email,role')
            ->orderByDesc('logged_in_at');

        if ($userId = $request->query('user_id')) {
            $query->where('user_id', $userId);
        }

        $paginated = $query->paginate($perPage);

        $tokensById = PersonalAccessToken::whereIn(
            'id',
            $paginated->getCollection()->pluck('token_id')
        )->get(['id', 'last_used_at'])->keyBy('id');

        $data = $paginated->getCollection()->map(function (LoginLog $log) use ($tokensById) {
            $token = $tokensById->get($log->token_id);

            return [
                'id' => $log->id,
                'user' => $log->user ? [
                    'id' => $log->user->id,
                    'name' => $log->user->name,
                    'email' => $log->user->email,
                    'role' => $log->user->role,
                ] : null,
                'ip_address' => $log->ip_address,
                'user_agent' => $log->user_agent,
                'location' => $log->location,
                'logged_in_at' => optional($log->logged_in_at)->toIso8601String(),
                'last_used_at' => $token?->last_used_at?->toIso8601String(),
            ];
        });

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }

    /** Mencabut satu sesi (menghapus token Sanctum-nya) - lihat guard yang sama dengan AdminController::delete(). */
    public function revokeSession(Request $request, $loginLogId)
    {
        $caller = $request->user();
        $log = LoginLog::with('user')->find($loginLogId);

        if (! $log || ! $log->token_id || ! $log->user) {
            return response()->json([
                'success' => false,
                'message' => 'Sesi tidak ditemukan.',
            ], 404);
        }

        $target = $log->user;

        if ($target->role === 'superadmin') {
            return response()->json([
                'success' => false,
                'message' => 'Tidak dapat mencabut sesi superadmin.',
            ], 403);
        }

        if ($target->id === $caller->id) {
            return response()->json([
                'success' => false,
                'message' => 'Gunakan tombol keluar untuk mengakhiri sesi Anda sendiri.',
            ], 403);
        }

        if ($caller->role === 'admin' && $target->role !== 'user') {
            return response()->json([
                'success' => false,
                'message' => 'Admin hanya dapat mencabut sesi user.',
            ], 403);
        }

        PersonalAccessToken::where('id', $log->token_id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Sesi berhasil dicabut.',
        ]);
    }

    /** Riwayat SEMUA percobaan login (berhasil & gagal) - pemantauan brute force. */
    public function loginAttempts(Request $request)
    {
        $visibleRoles = $this->visibleRoles($request);
        $perPage = Pagination::perPage($request);

        $query = LoginAttempt::query()
            ->where(function ($q) use ($visibleRoles) {
                // Percobaan ke email yang tidak dikenal tetap relevan untuk
                // pemantauan keamanan, jadi tetap ditampilkan ke admin mana
                // pun - yang disaring hanya percobaan yang BERHASIL
                // mengenai akun nyata di luar jangkauan visibilitas caller.
                $q->whereNull('user_id')
                    ->orWhereHas('user', fn ($uq) => $uq->whereIn('role', $visibleRoles));
            })
            ->with('user:id,name,email,role')
            ->orderByDesc('created_at');

        if ($request->filled('successful')) {
            $query->where('successful', filter_var($request->query('successful'), FILTER_VALIDATE_BOOLEAN));
        }

        if ($days = $request->query('days')) {
            $query->where('created_at', '>=', now()->subDays((int) $days));
        }

        $paginated = $query->paginate($perPage);

        $data = $paginated->getCollection()->map(fn (LoginAttempt $attempt) => [
            'id' => $attempt->id,
            'email' => $attempt->email,
            'user' => $attempt->user ? [
                'id' => $attempt->user->id,
                'name' => $attempt->user->name,
                'role' => $attempt->user->role,
            ] : null,
            'ip_address' => $attempt->ip_address,
            'user_agent' => $attempt->user_agent,
            'successful' => (bool) $attempt->successful,
            'reason' => $attempt->reason,
            'created_at' => $attempt->created_at->toIso8601String(),
        ]);

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }

    public function policy(Request $request)
    {
        return response()->json(['data' => $this->policyPayload(SecurityPolicy::current())]);
    }

    /** Superadmin-only (lihat routes/api.php) - menambah baris kebijakan baru (pola append, sama seperti About/PrivacyPolicy). */
    public function updatePolicy(Request $request)
    {
        $validated = $request->validate([
            'min_password_length' => 'required|integer|min:8|max:64',
            'max_login_attempts' => 'required|integer|min:3|max:50',
            'login_lockout_minutes' => 'required|integer|min:1|max:1440',
            'session_idle_timeout_minutes' => 'nullable|integer|min:5|max:10080',
            'require_2fa_for_admin' => 'required|boolean',
        ]);

        $policy = SecurityPolicy::create($validated + ['created_by' => $request->user()->id]);

        return response()->json([
            'message' => 'Kebijakan keamanan berhasil diperbarui.',
            'data' => $this->policyPayload($policy),
        ]);
    }

    private function policyPayload(SecurityPolicy $policy): array
    {
        return [
            'min_password_length' => $policy->min_password_length,
            'max_login_attempts' => $policy->max_login_attempts,
            'login_lockout_minutes' => $policy->login_lockout_minutes,
            'session_idle_timeout_minutes' => $policy->session_idle_timeout_minutes,
            'require_2fa_for_admin' => (bool) $policy->require_2fa_for_admin,
            'updated_at' => $policy->created_at?->toIso8601String(),
        ];
    }

    /**
     * Umpan "Aktivitas Keamanan Terbaru" - ActivityLog lintas pengguna
     * (beda dari /activity-logs/me yang cuma milik diri sendiri), dibatasi
     * ke jenis yang relevan untuk keamanan.
     */
    public function activity(Request $request)
    {
        $visibleRoles = $this->visibleRoles($request);
        $perPage = Pagination::perPage($request, default: 8);

        $securityTypes = [
            ActivityLog::TYPE_LOGIN,
            ActivityLog::TYPE_LOGOUT,
            ActivityLog::TYPE_PASSWORD_CHANGE,
            ActivityLog::TYPE_MFA_CHANGE,
            ActivityLog::TYPE_USER_UPDATE,
            ActivityLog::TYPE_USER_DELETE,
            ActivityLog::TYPE_SECURITY_ALERT,
            ActivityLog::TYPE_FAKE_GPS,
        ];

        $paginated = ActivityLog::query()
            ->whereIn('type', $securityTypes)
            ->whereHas('user', fn ($q) => $q->whereIn('role', $visibleRoles))
            ->with('user:id,name,email')
            ->orderByDesc('created_at')
            ->paginate($perPage);

        $data = $paginated->getCollection()->map(fn (ActivityLog $log) => [
            'id' => $log->id,
            'type' => $log->type,
            'description' => $log->description,
            'status' => $log->status,
            'user_name' => $log->user?->name,
            'user_email' => $log->user?->email,
            'created_at' => optional($log->created_at)->toIso8601String(),
        ]);

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }
}
