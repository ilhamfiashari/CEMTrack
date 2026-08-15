<?php
require __DIR__.'/../vendor/autoload.php';
$app = require_once __DIR__.'/../bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

$request = Illuminate\Http\Request::create('/api/admin/dashboard', 'GET', ['period' => '7days']);
$controller = new App\Http\Controllers\Api\AdminController();
$response = $controller->dashboard($request);

echo $response->getContent();
