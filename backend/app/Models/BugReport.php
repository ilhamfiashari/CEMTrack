<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BugReport extends Model
{
    use HasFactory;

    public const TYPE_BUG = 'bug';
    public const TYPE_FEATURE = 'feature';

    public const STATUSES = ['new', 'in_review', 'in_progress', 'done', 'backlog'];
    public const PRIORITIES = ['low', 'medium', 'high'];

    protected $fillable = [
        'user_id',
        'report_code',
        'type',
        'category',
        'page',
        'title',
        'description',
        'screenshot',
        'allow_contact',
        'status',
        'priority',
        'admin_note',
        'admin_note_at',
    ];

    protected function casts(): array
    {
        return [
            'allow_contact' => 'boolean',
            'admin_note_at' => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * ID singkat yang ditampilkan ke pengguna di tab "Tracking Laporan" -
     * BUG-YYMMDD-NN / FIT-YYMMDD-NN, NN urutan per jenis per hari. Dipanggil
     * SEKALI saat laporan baru dibuat (lihat BugReportController::store()) -
     * bukan dihitung ulang setiap saat, supaya kode yang sudah diberikan ke
     * pengguna tidak pernah berubah.
     */
    public static function generateReportCode(string $type): string
    {
        $prefix = $type === self::TYPE_FEATURE ? 'FIT' : 'BUG';
        $date = now()->format('ymd');
        $sequence = self::where('type', $type)->whereDate('created_at', now())->count() + 1;

        return sprintf('%s-%s-%02d', $prefix, $date, $sequence);
    }
}
