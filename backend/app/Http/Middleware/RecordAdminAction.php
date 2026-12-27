<?php

namespace App\Http\Middleware;

use App\Models\ActivityLog;
use App\Services\ActivityLogService;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Jejak audit untuk perubahan admin yang controllernya tidak mencatat sendiri
 * (konten aplikasi, kebijakan keamanan, triase laporan) - OWASP A09:2025.
 *
 * Pemakaian: ->middleware('audit:Memperbarui kebijakan privasi'). Hanya
 * permintaan yang berhasil yang dicatat, dan isi kiriman tidak ikut disimpan.
 */
class RecordAdminAction
{
    public function __construct(private readonly ActivityLogService $activityLogs) {}

    public function handle(Request $request, Closure $next, string $description): Response
    {
        $response = $next($request);

        if ($response->isSuccessful() && $user = $request->user()) {
            $target = $request->route('id') ?? $request->input('id');

            $this->activityLogs->record(
                $user,
                ActivityLog::TYPE_SETTINGS_CHANGE,
                $description.(is_scalar($target) ? ' (#'.mb_substr((string) $target, 0, 20).')' : ''),
                $request,
            );
        }

        return $response;
    }
}
