<?php

namespace Database\Factories;

use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Vehicle>
 */
class VehicleFactory extends Factory
{
    protected $model = Vehicle::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'vehicle_name' => fake()->randomElement(['Avanza', 'Vario 125', 'Pajero Sport', 'Beat', 'Xenia']),
            'photo' => null,
            'fuel_type' => 'Bensin',
            'year' => fake()->numberBetween(2010, 2025),
            'engine_capacity' => fake()->randomElement([125, 1300, 1500, 2400]),
            // NOT NULL di migration create - wajib diisi walau
            // VehicleController tidak lagi memvalidasinya.
            'fuel_consumption' => fake()->numberBetween(10, 20),
            'fuel_variant' => null,
            'status' => 'aktif',
            'plate_number' => 'B ' . fake()->unique()->numberBetween(1000, 9999) . ' XYZ',
        ];
    }

    public function diesel(): static
    {
        return $this->state(fn () => ['fuel_type' => 'Solar']);
    }

    public function nonaktif(): static
    {
        return $this->state(fn () => ['status' => 'nonaktif']);
    }
}
