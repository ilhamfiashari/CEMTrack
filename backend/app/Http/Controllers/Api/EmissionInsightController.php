<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\EmissionInsight;
use Illuminate\Http\Request;

class EmissionInsightController extends Controller
{
    /**
     * Teks insight yang ditampilkan di kartu "Tahukah Anda?" pada halaman
     * Pengukuran Emisi (Home) sisi pengguna.
     */
    public function index()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get emission insight data',
            'data' => EmissionInsight::latest()->first(),
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:100',
            'description' => 'required|string|max:500',
        ]);

        $insight = EmissionInsight::create([
            'title' => $request->title,
            'description' => $request->description,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Emission insight updated',
            'data' => $insight,
        ]);
    }
}
