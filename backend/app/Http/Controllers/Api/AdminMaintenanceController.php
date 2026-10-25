<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\MaintenanceSetting;
use App\Services\ActivityLogService;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * Kontrol mode maintenance di panel admin. Membaca boleh untuk admin;
 * mengubah dibatasi superadmin (lihat routes/api.php) karena dampaknya
 * menutup aplikasi bagi seluruh pengguna.
 */
class AdminMaintenanceController extends Controller
{
    public function __construct(
        private readonly ActivityLogService $activityLogs,
    ) {}

    private function serialize(MaintenanceSetting $setting): array
    {
        return [
            'is_enabled' => (bool) $setting->is_enabled,
            'starts_at' => $setting->starts_at?->toIso8601String(),
            'ends_at' => $setting->ends_at?->toIso8601String(),
            'message' => $setting->message,
            'active' => MaintenanceSetting::isActive(),
            'server_time' => CarbonImmutable::now()->toIso8601String(),
            'updated_at' => $setting->updated_at?->toIso8601String(),
            'updated_by' => $setting->updated_by
                ? \App\Models\User::query()->whereKey($setting->updated_by)->value('name')
                : null,
            'constraints' => [
                'message_max_length' => MaintenanceSetting::MESSAGE_MAX_LENGTH,
                'max_duration_days' => MaintenanceSetting::MAX_DURATION_DAYS,
            ],
        ];
    }

    public function show(): JsonResponse
    {
        return response()->json(['data' => $this->serialize(MaintenanceSetting::current())]);
    }

    public function update(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'is_enabled' => ['required', 'boolean'],
            'starts_at' => ['nullable', 'date'],
            'ends_at' => ['nullable', 'date', 'required_if:is_enabled,true,1'],
            'message' => ['nullable', 'string', 'max:'.MaintenanceSetting::MESSAGE_MAX_LENGTH],
        ]);

        $validator->after(function ($v) use ($request): void {
            if (! filter_var($request->input('is_enabled'), FILTER_VALIDATE_BOOLEAN)) {
                return;
            }
            if ($v->errors()->hasAny(['starts_at', 'ends_at'])) {
                return;
            }

            $now = CarbonImmutable::now();
            $starts = $request->filled('starts_at') ? CarbonImmutable::parse($request->input('starts_at')) : $now;
            $ends = CarbonImmutable::parse($request->input('ends_at'));

            if ($ends->lte($now)) {
                $v->errors()->add('ends_at', 'Waktu selesai harus di masa depan.');
            } elseif ($ends->lte($starts)) {
                $v->errors()->add('ends_at', 'Waktu selesai harus setelah waktu mulai.');
            } elseif ($ends->gt($now->addDays(MaintenanceSetting::MAX_DURATION_DAYS))) {
                $v->errors()->add('ends_at', 'Maintenance maksimal '.MaintenanceSetting::MAX_DURATION_DAYS.' hari dari sekarang.');
            }
        });

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $enabled = filter_var($request->input('is_enabled'), FILTER_VALIDATE_BOOLEAN);
        // Teks polos: tag dibuang dan spasi dirapikan. Aplikasi menampilkannya
        // sebagai Text biasa (bukan HTML), ini lapis kedua.
        $message = $request->filled('message')
            ? trim(preg_replace('/\s+/u', ' ', strip_tags((string) $request->input('message'))))
            : null;

        $setting = MaintenanceSetting::current();
        $setting->fill([
            'is_enabled' => $enabled,
            // Disimpan dalam zona waktu aplikasi (kolom timestamp tidak
            // menyimpan offset; dibaca kembali dalam zona yang sama).
            'starts_at' => $enabled && $request->filled('starts_at')
                ? CarbonImmutable::parse($request->input('starts_at'))->setTimezone(config('app.timezone'))
                : null,
            'ends_at' => $enabled
                ? CarbonImmutable::parse($request->input('ends_at'))->setTimezone(config('app.timezone'))
                : null,
            'message' => $message === '' ? null : $message,
            'updated_by' => $request->user()->id,
        ])->save();
        MaintenanceSetting::forgetCache();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_MAINTENANCE_CHANGE,
            $enabled
                ? 'Mengaktifkan mode maintenance sampai '.$setting->ends_at->toIso8601String()
                : 'Menonaktifkan mode maintenance',
            $request,
        );

        return response()->json([
            'message' => $enabled ? 'Mode maintenance dijadwalkan.' : 'Mode maintenance dinonaktifkan.',
            'data' => $this->serialize($setting->fresh()),
        ]);
    }

    /** Akhiri sekarang juga (tombol "Akhiri Maintenance"). */
    public function end(Request $request): JsonResponse
    {
        $setting = MaintenanceSetting::current();
        $setting->fill(['is_enabled' => false, 'updated_by' => $request->user()->id])->save();
        MaintenanceSetting::forgetCache();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_MAINTENANCE_CHANGE,
            'Mengakhiri mode maintenance',
            $request,
        );

        return response()->json([
            'message' => 'Mode maintenance diakhiri.',
            'data' => $this->serialize($setting->fresh()),
        ]);
    }
}
