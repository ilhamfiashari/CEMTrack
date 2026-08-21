<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // User::factory(10)->create();

        // 'role' bukan fillable (lihat komentar di User.php) - di-set lewat
        // assignment atribut langsung setelah create.
        $admin = User::factory()->create([
            'name' => 'Admin',
            'user_name' => 'admin',
            'email' => 'edi.mulyadi3432@gmail.com',
            'password' => 'admin101',
        ]);
        $admin->role = 'admin';
        $admin->save();
    }
}
