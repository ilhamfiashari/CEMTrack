<?php
require __DIR__.'/../vendor/autoload.php';
$app = require_once __DIR__.'/../bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use App\Models\User;
use Illuminate\Support\Facades\Hash;

$user = User::updateOrCreate(
    ['email' => 'admin@test.com'],
    [
        'name' => 'Admin Test',
        'user_name' => 'admintest',
        'password' => Hash::make('password'),
        'role' => 'admin'
    ]
);

$token = $user->createToken('test_token')->plainTextToken;
echo "TOKEN: " . $token;
