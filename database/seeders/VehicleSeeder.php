<?php

namespace Database\Seeders;

use App\Models\Vehicle;
use Illuminate\Database\Seeder;

class VehicleSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $vehicles = [
            ['vehicle_name' => 'Motor'],
            ['vehicle_name' => 'Mobil'],
            ['vehicle_name' => 'Bus'],
            ['vehicle_name' => 'Truk'],
        ];

        foreach ($vehicles as $vehicle) {
            Vehicle::updateOrCreate($vehicle);
        }
    }
}
