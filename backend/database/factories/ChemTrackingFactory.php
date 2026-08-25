<?php

namespace Database\Factories;

use App\Models\ChemTracking;
use App\Models\User;
use App\Models\Vehicle;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<ChemTracking>
 */
class ChemTrackingFactory extends Factory
{
    protected $model = ChemTracking::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'vehicle_id' => Vehicle::factory(),
            'distance' => 10.0,
            'duration' => '00:30:00',
            'co2' => 100.0,
            'ch4' => 2.0,
            'n2o' => 0.5,
            'traffic_condition' => 'Tidak Macet',
            'avg_speed' => 20.0,
            'max_speed' => 45.0,
        ];
    }

    /**
     * Nilai emisi & jarak yang pasti, supaya assertion di test bisa
     * memakai angka eksak alih-alih rentang.
     */
    public function withEmission(float $distance, float $co2, float $ch4, float $n2o): static
    {
        return $this->state(fn () => [
            'distance' => $distance,
            'co2' => $co2,
            'ch4' => $ch4,
            'n2o' => $n2o,
        ]);
    }

    public function onDate(\DateTimeInterface|string $date): static
    {
        $date = $date instanceof \DateTimeInterface ? $date : new \DateTimeImmutable($date);

        return $this->state(fn () => [
            'created_at' => $date,
            'updated_at' => $date,
        ]);
    }

    public function withRoute(): static
    {
        return $this->state(fn () => [
            'start_lat' => -5.3599,
            'start_lng' => 105.3129,
            'end_lat' => -5.3971,
            'end_lng' => 105.2668,
            'start_location_name' => 'Institut Teknologi Sumatera',
            'end_location_name' => 'Pasar Bambu Kuning',
            'route_points' => [
                ['lat' => -5.3599, 'lng' => 105.3129],
                ['lat' => -5.3700, 'lng' => 105.2900],
                ['lat' => -5.3971, 'lng' => 105.2668],
            ],
        ]);
    }
}
