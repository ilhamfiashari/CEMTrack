<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\About;
use Illuminate\Http\Request;

class AboutController extends Controller
{
    function index()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get about data',
            'data' => About::latest()->first()
        ]);
    }

    function store(Request $request)
    {
        $request->validate([
            'appName' => 'required|string|max:255',
            'version' => 'required|string|max:50',
            'description' => 'required|string|max:5000',
        ]);

        $about = About::create([
            'app_name' => $request->appName,
            'version' => $request->version,
            'description' => $request->description
        ]);

        return response()->json([
            'success' => true,
            'message' => 'About application updated',
            'data' => $about
        ]);
    }
}
