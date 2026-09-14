<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\EmissionInsight;
use Illuminate\Http\Request;

class EmissionInsightController extends Controller
{
    /**
     * Daftar insight aktif, diurutkan sesuai sort_order, dipakai kartu
     * "Tahukah Anda?" (carousel, bisa lebih dari satu) pada halaman
     * Pengukuran Emisi sisi pengguna. Sebelumnya cuma mengembalikan satu
     * objek (EmissionInsight::latest()->first()) - lihat migrasi
     * 2026_09_14_000000_add_sort_order_and_is_active_to_emission_insights_table
     * untuk alasan kenapa ini berubah jadi daftar.
     */
    public function index()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get emission insight data',
            'data' => EmissionInsight::where('is_active', true)
                ->orderBy('sort_order')
                ->orderBy('id')
                ->get(),
        ]);
    }

    /**
     * Seluruh insight (termasuk yang nonaktif) untuk layar admin Kelola
     * Insight Pengukuran Emisi.
     */
    public function adminIndex()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get all emission insight data',
            'data' => EmissionInsight::orderBy('sort_order')->orderBy('id')->get(),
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

        $insight = EmissionInsight::create([
            'title' => $request->title,
            'description' => $request->description,
            'sort_order' => $request->input('sort_order', 0),
            'is_active' => $request->input('is_active', true),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Emission insight created',
            'data' => $insight,
        ]);
    }

    public function update(Request $request, int $id)
    {
        $insight = EmissionInsight::findOrFail($id);

        $request->validate([
            'title' => 'required|string|max:100',
            'description' => 'required|string|max:500',
            'sort_order' => 'nullable|integer|min:0',
            'is_active' => 'nullable|boolean',
        ]);

        $insight->update([
            'title' => $request->title,
            'description' => $request->description,
            'sort_order' => $request->input('sort_order', $insight->sort_order),
            'is_active' => $request->input('is_active', $insight->is_active),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Emission insight updated',
            'data' => $insight,
        ]);
    }

    public function destroy(int $id)
    {
        $insight = EmissionInsight::findOrFail($id);
        $insight->delete();

        return response()->json([
            'success' => true,
            'message' => 'Emission insight deleted',
        ]);
    }
}
