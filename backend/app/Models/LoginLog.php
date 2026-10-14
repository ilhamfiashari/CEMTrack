<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class LoginLog extends Model
{
    protected $fillable = [
        'user_id',
        'ip_address',
        'location',
        'user_agent',
        'token_id',
        'logged_in_at',
        'is_unusual',
        'risk_level',
        'reviewed_at',
        'reviewed_action',
    ];

    protected $casts = [
        'logged_in_at' => 'datetime',
        'is_unusual' => 'boolean',
        'reviewed_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
