<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Satu baris per endpoint upload nyata di aplikasi (lihat migration
 * create_upload_endpoint_settings_table untuk daftar lengkap & alasannya).
 * Dibaca oleh App\Support\PhotoUpload::rulesForEndpoint() supaya
 * tipe file/ukuran maksimum/status aktif yang diubah admin di "Pengaturan
 * Upload File" langsung berlaku ke validasi - BUKAN sekadar tampilan.
 */
class UploadEndpointSetting extends Model
{
    public const KEY_PROFILE_PHOTO = 'profile_photo';

    public const KEY_VEHICLE_PHOTO_USER = 'vehicle_photo_user';

    public const KEY_VEHICLE_PHOTO_ADMIN = 'vehicle_photo_admin';

    public const KEY_BUG_REPORT_SCREENSHOT = 'bug_report_screenshot';

    public const ROLE_ACCESS_VALUES = ['admin', 'user', 'admin_user'];

    /** Format yang didukung App\Support\PhotoUpload - bukan daftar bebas (lihat PhotoUpload::detectSignature()). */
    public const SUPPORTED_EXTENSIONS = ['jpg', 'jpeg', 'png', 'webp'];

    /** Batas atas mutlak - mencegah admin menyetel endpoint mana pun menerima file raksasa (CWE-770). */
    public const GLOBAL_MAX_BYTES = 10 * 1024 * 1024;

    public const GLOBAL_MIN_BYTES = 10 * 1024;

    protected $fillable = [
        'key',
        'label',
        'description',
        'role_access',
        'allowed_extensions',
        'max_bytes',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'allowed_extensions' => 'array',
            'max_bytes' => 'integer',
            'is_active' => 'boolean',
        ];
    }
}
