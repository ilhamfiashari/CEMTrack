<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ChemTracking extends Model
{
    protected $fillable = [
        'user_id',
        'vehicle_id',
        'fuel_type',
        'year',
        'engine_capacity',
        'fuel_consumption',
        'distance',
        'duration',
        'co2',
        'ch4',
        'n2o',
        'traffic_condition',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function vehicle()
    {
        return $this->belongsTo(Vehicle::class);
    }
}
