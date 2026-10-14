<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\LoginLog;
use App\Services\ActivityLogService;
use App\Services\LoginActivityLocationService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * Peringatan "login tidak lazim" milik akun yang sedang login sendiri -
 * beda dari AdminSecurityController (yang menampilkan sesi/percobaan login
 * SEMUA pengguna untuk admin). Dipakai dialog yang muncul tepat setelah
 * login berhasil kalau login itu ditandai LoginAnomalyService (lihat
 * AuthController::completeLogin()).
 */
class SecurityAlertController extends Controller
{
    public function __construct(
        private readonly LoginActivityLocationService $locations,
        private readonly ActivityLogService $activityLogs,
    ) {}

    /** Baris login TERBARU milik user ini kalau ditandai tidak lazim dan belum direspons, atau null. */
    public function pending(Request $request)
    {
        $log = LoginLog::where('user_id', $request->user()->id)
            ->where('is_unusual', true)
            ->whereNull('reviewed_at')
            ->orderByDesc('logged_in_at')
            ->first();

        if (! $log) {
            return response()->json(['data' => null]);
        }

        return response()->json(['data' => $this->payload($log)]);
    }

    /**
     * 'confirm' = pengguna mengakui ini dirinya sendiri, tidak ada tindakan
     * lanjut selain menandai sudah direspons.
     * 'secure' = pengguna TIDAK mengenali login ini: seluruh sesi LAIN
     * (token Sanctum selain punya request saat ini) langsung dicabut.
     */
    public function acknowledge(Request $request, LoginLog $loginLog)
    {
        abort_unless($loginLog->user_id === $request->user()->id, 404);

        $validator = Validator::make($request->all(), [
            'action' => 'required|string|in:confirm,secure',
        ]);
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        if ($loginLog->reviewed_at !== null) {
            return response()->json(['data' => $this->payload($loginLog)]);
        }

        $action = $request->string('action')->toString();
        $user = $request->user();

        $loginLog->forceFill([
            'reviewed_at' => now(),
            'reviewed_action' => $action,
        ])->save();

        if ($action === 'secure') {
            $currentToken = $user->currentAccessToken();
            $user->tokens()
                ->when($currentToken, fn ($q) => $q->where('id', '!=', $currentToken->id))
                ->delete();
        }

        $this->activityLogs->record(
            $user,
            ActivityLog::TYPE_SECURITY_ALERT,
            $action === 'secure'
                ? 'Menandai login tidak dikenal dan mengamankan akun (sesi lain dicabut)'
                : 'Mengonfirmasi login tidak lazim sebagai dirinya sendiri',
            $request,
            metadata: ['login_log_id' => $loginLog->id, 'action' => $action],
        );

        return response()->json(['data' => $this->payload($loginLog)]);
    }

    /** @return array<string, mixed> */
    private function payload(LoginLog $log): array
    {
        return [
            'id' => $log->id,
            'logged_in_at' => optional($log->logged_in_at)->toIso8601String(),
            'ip_address' => $log->ip_address,
            'location' => $this->locations->resolve($log->ip_address),
            'user_agent' => $log->user_agent,
            'risk_level' => $log->risk_level,
            'reviewed_at' => optional($log->reviewed_at)->toIso8601String(),
            'reviewed_action' => $log->reviewed_action,
        ];
    }
}
