<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Vehicle extends Model
{
    protected $fillable = [
        'vehicle_name',
    ];

    public function chemTrackings()
    {
        return $this->hasMany(ChemTracking::class);
    }
}
