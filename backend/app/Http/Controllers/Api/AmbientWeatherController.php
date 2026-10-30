<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\AmbientWeatherService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AmbientWeatherController extends Controller
{
    public function show(Request $request, AmbientWeatherService $weather): JsonResponse
    {
        return response()->json($weather->current($request->ip()));
    }
}
