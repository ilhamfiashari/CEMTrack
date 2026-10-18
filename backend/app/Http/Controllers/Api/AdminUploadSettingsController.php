<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\UploadEndpointSetting;
use App\Services\ActivityLogService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * "Pengaturan Upload File" (Pengaturan > Data Aplikasi) - daftar SEMUA
 * endpoint upload nyata di aplikasi (lihat migration
 * create_upload_endpoint_settings_table) dan tempat admin mengubah tipe
 * file/ukuran maksimum/status aktifnya. Perubahan di sini LANGSUNG berlaku
 * ke validasi lewat App\Support\PhotoUpload::rulesForEndpoint() - bukan
 * cuma tampilan.
 */
class AdminUploadSettingsController extends Controller
{
    public function __construct(
        private readonly ActivityLogService $activityLogs,
    ) {}

    private function serialize(UploadEndpointSetting $setting): array
    {
        return [
            'key' => $setting->key,
            'label' => $setting->label,
            'description' => $setting->description,
            'role_access' => $setting->role_access,
            'allowed_extensions' => $setting->allowed_extensions,
            'max_bytes' => $setting->max_bytes,
            'is_active' => (bool) $setting->is_active,
            'updated_at' => $setting->updated_at->toIso8601String(),
        ];
    }

    public function index()
    {
        $settings = UploadEndpointSetting::orderBy('label')->get();

        $hasRole = fn (string $role) => $settings
            ->filter(fn (UploadEndpointSetting $s) => in_array($s->role_access, [$role, 'admin_user'], true))
            ->count();

        return response()->json([
            'data' => $settings->map(fn (UploadEndpointSetting $s) => $this->serialize($s))->values(),
            'summary' => [
                'total' => $settings->count(),
                'admin' => $hasRole('admin'),
                'user' => $hasRole('user'),
                'active_rules' => $settings->where('is_active', true)->count(),
            ],
            // Batasan yang SUNGGUH dipaksakan oleh PhotoUpload (lihat
            // SUPPORTED_EXTENSIONS/GLOBAL_MAX_BYTES) - dikirim supaya form
            // edit di frontend tidak menawarkan pilihan yang pasti ditolak.
            'constraints' => [
                'supported_extensions' => UploadEndpointSetting::SUPPORTED_EXTENSIONS,
                'global_max_bytes' => UploadEndpointSetting::GLOBAL_MAX_BYTES,
                'global_min_bytes' => UploadEndpointSetting::GLOBAL_MIN_BYTES,
            ],
        ]);
    }

    public function update(Request $request, string $key)
    {
        $setting = UploadEndpointSetting::where('key', $key)->first();
        if (! $setting) {
            return response()->json(['message' => 'Endpoint tidak ditemukan.'], 404);
        }

        $validator = Validator::make($request->all(), [
            'allowed_extensions' => ['required', 'array', 'min:1'],
            'allowed_extensions.*' => ['string', 'in:'.implode(',', UploadEndpointSetting::SUPPORTED_EXTENSIONS)],
            'max_bytes' => [
                'required',
                'integer',
                'min:'.UploadEndpointSetting::GLOBAL_MIN_BYTES,
                'max:'.UploadEndpointSetting::GLOBAL_MAX_BYTES,
            ],
            'is_active' => ['required', 'boolean'],
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Ekstensi disimpan tanpa duplikat & terurut supaya tampilannya
        // konsisten terlepas dari urutan yang dikirim klien.
        $extensions = collect($request->input('allowed_extensions'))
            ->unique()->sort()->values()->all();

        $setting->allowed_extensions = $extensions;
        $setting->max_bytes = (int) $request->input('max_bytes');
        $setting->is_active = filter_var($request->input('is_active'), FILTER_VALIDATE_BOOLEAN);
        $setting->save();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_UPLOAD_SETTINGS_CHANGE,
            "Mengubah pengaturan upload: {$setting->label}",
            $request,
        );

        return response()->json([
            'message' => 'Pengaturan endpoint berhasil disimpan.',
            'data' => $this->serialize($setting),
        ]);
    }
}
