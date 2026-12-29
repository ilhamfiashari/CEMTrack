<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityLog extends Model
{
    /** Jenis aktivitas yang dicatat lewat jalur server (hook langsung di controller terkait). */
    public const TYPE_LOGIN = 'login';
    public const TYPE_LOGOUT = 'logout';
    public const TYPE_REGISTER = 'register';
    public const TYPE_PASSWORD_CHANGE = 'password_change';
    public const TYPE_MFA_CHANGE = 'mfa_change';
    public const TYPE_PROFILE_UPDATE = 'profile_update';
    public const TYPE_VEHICLE_CREATE = 'vehicle_create';
    public const TYPE_VEHICLE_UPDATE = 'vehicle_update';
    public const TYPE_VEHICLE_DELETE = 'vehicle_delete';
    public const TYPE_USER_UPDATE = 'user_update';
    public const TYPE_USER_DELETE = 'user_delete';
    public const TYPE_SECURITY_ALERT = 'security_alert';
    public const TYPE_BUG_REPORT = 'bug_report';
    public const TYPE_UPLOAD_SETTINGS_CHANGE = 'upload_settings_change';
    public const TYPE_BACKUP_CREATE = 'backup_create';
    public const TYPE_BACKUP_DOWNLOAD = 'backup_download';
    public const TYPE_BACKUP_DELETE = 'backup_delete';
    public const TYPE_BACKUP_RESTORE = 'backup_restore';
    public const TYPE_MAINTENANCE_CHANGE = 'maintenance_change';

    /** Jenis aktivitas yang boleh dilaporkan klien sendiri lewat POST /activity-logs (lihat ActivityLogController). */
    public const TYPE_SETTINGS_CHANGE = 'settings_change';
    public const TYPE_EXPORT_REPORT = 'export_report';
    public const TYPE_CACHE_CLEAR = 'cache_clear';
    public const TYPE_FAKE_GPS = 'fake_gps';

    public const CLIENT_REPORTABLE_TYPES = [
        self::TYPE_SETTINGS_CHANGE,
        self::TYPE_EXPORT_REPORT,
        self::TYPE_CACHE_CLEAR,
        self::TYPE_FAKE_GPS,
    ];

    protected $fillable = [
        'user_id',
        'type',
        'description',
        'status',
        'ip_address',
        'user_agent',
        'location',
        'metadata',
    ];

    protected $casts = [
        'metadata' => 'array',
        'created_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
