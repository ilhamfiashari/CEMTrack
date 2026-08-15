<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class AdminSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        User::factory()->create([
            'name' => 'Firman Ashari',
            'user_name' => 'firman_ashari',
            'email' => 'firman.ashari@if.itera.ac.id',
            'password' => 'admin101',
            'role' => 'admin',
        ]);

        User::factory()->create([
            'name' => 'Ilham Firman',
            'user_name' => 'ilham_firman',
            'email' => 'ilhamfirman39@gmail.com',
            'password' => 'admin101',
            'role' => 'admin',
        ]);
    }
}
