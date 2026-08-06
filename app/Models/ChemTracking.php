<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ChemTracking extends Model
{
    protected $fillable = [
        'user_id',
        'vehicle_id',
        'distance',
        'duration',
        'start_time',
        'end_time',
        'avg_speed',
        'co2',
        'ch4',
        'n2o',
        'traffic_condition',
    ];

    protected $casts = [
        'start_time' => 'datetime',
        'end_time' => 'datetime',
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
