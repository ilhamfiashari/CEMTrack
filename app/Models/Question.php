<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Question extends Model
{
    protected $guarded = [];

    protected static function booted()
    {
        static::creating(function ($item) {
            if (is_null($item->position)) {
                $maxPosition = static::max('position');
                $item->position = $maxPosition ? $maxPosition + 1 : 1;
            }
        });
    }
}
