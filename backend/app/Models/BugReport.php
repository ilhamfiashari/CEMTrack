<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BugReport extends Model
{
    use HasFactory;

    public const TYPE_BUG = 'bug';
    public const TYPE_FEATURE = 'feature';

    protected $fillable = [
        'user_id',
        'type',
        'category',
        'page',
        'title',
        'description',
        'screenshot',
        'allow_contact',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'allow_contact' => 'boolean',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
