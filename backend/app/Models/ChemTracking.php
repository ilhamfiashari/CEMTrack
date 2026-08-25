<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ChemTracking extends Model
{
    use HasFactory;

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
        'start_lat',
        'start_lng',
        'end_lat',
        'end_lng',
        'start_location_name',
        'end_location_name',
        'read_at',
        'route_points',
        'max_speed',
    ];

    protected $casts = [
        'start_time' => 'datetime',
        'end_time' => 'datetime',
        'read_at' => 'datetime',
        'route_points' => 'array',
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
