<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DataBackup extends Model
{
    public const TYPE_MANUAL = 'manual';

    public const TYPE_AUTO_BEFORE_RESTORE = 'auto_before_restore';

    public const STATUS_SUCCESS = 'success';

    public const STATUS_FAILED = 'failed';

    public const INCLUDE_DATABASE = 'database';

    public const INCLUDE_UPLOADS = 'uploads';

    public const SUPPORTED_INCLUDES = [self::INCLUDE_DATABASE, self::INCLUDE_UPLOADS];

    protected $fillable = [
        'filename',
        'size_bytes',
        'includes',
        'type',
        'status',
        'failure_reason',
        'created_by',
    ];

    protected $casts = [
        'includes' => 'array',
        'size_bytes' => 'integer',
    ];

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    /** Path absolut file zip-nya di disk privat 'local' (storage/app/private). */
    public function diskPath(): string
    {
        return "backups/{$this->filename}";
    }
}
