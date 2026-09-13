<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\EcoTip;
use Illuminate\Http\Request;

class EcoTipController extends Controller
{
    /**
     * Daftar tips ramah lingkungan yang aktif, diurutkan sesuai sort_order,
     * dipakai carousel "Tips Ramah Lingkungan" di beranda & halaman
     * Pengukuran Emisi sisi pengguna.
     */
    public function index()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get eco tips data',
            'data' => EcoTip::where('is_active', true)
                ->orderBy('sort_order')
                ->orderBy('id')
                ->get(),
        ]);
    }

    /**
     * Seluruh tips (termasuk yang nonaktif) untuk layar admin Kelola Tips
     * Ramah Lingkungan.
     */
    public function adminIndex()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get all eco tips data',
            'data' => EcoTip::orderBy('sort_order')->orderBy('id')->get(),
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:100',
            'description' => 'required|string|max:500',
            'sort_order' => 'nullable|integer|min:0',
            'is_active' => 'nullable|boolean',
        ]);

        $tip = EcoTip::create([
            'title' => $request->title,
            'description' => $request->description,
            'sort_order' => $request->input('sort_order', 0),
            'is_active' => $request->input('is_active', true),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Eco tip created',
            'data' => $tip,
        ]);
    }

    public function update(Request $request, int $id)
    {
        $tip = EcoTip::findOrFail($id);

        $request->validate([
            'title' => 'required|string|max:100',
            'description' => 'required|string|max:500',
            'sort_order' => 'nullable|integer|min:0',
            'is_active' => 'nullable|boolean',
        ]);

        $tip->update([
            'title' => $request->title,
            'description' => $request->description,
            'sort_order' => $request->input('sort_order', $tip->sort_order),
            'is_active' => $request->input('is_active', $tip->is_active),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Eco tip updated',
            'data' => $tip,
        ]);
    }

    public function destroy(int $id)
    {
        $tip = EcoTip::findOrFail($id);
        $tip->delete();

        return response()->json([
            'success' => true,
            'message' => 'Eco tip deleted',
        ]);
    }
}
