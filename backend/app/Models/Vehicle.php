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

    /**
     * Aplikasi mengirim tahun dan kapasitas mesin sebagai form multipart
     * (teks). Tanpa cast ini, respons setelah menyimpan menggemakan "2016"
     * apa adanya sementara daftar kendaraan (dibaca dari DB) berupa angka,
     * dan klien gagal mem-parse-nya sebagai num.
     */
    protected function casts(): array
    {
        return [
            'year' => 'integer',
            'engine_capacity' => 'integer',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function chemTrackings()
    {
        return $this->hasMany(ChemTracking::class);
    }
}
