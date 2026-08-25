<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Vehicle extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'vehicle_name',
        'photo',
        'fuel_type',
        'year',
        'engine_capacity',
        'fuel_consumption',
        'fuel_variant',
        'status',
        'plate_number',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function chemTrackings()
    {
        return $this->hasMany(ChemTracking::class);
    }
}
