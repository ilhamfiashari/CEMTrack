<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PrivacyPolicy;
use Illuminate\Http\Request;

/**
 * Satu dokumen kebijakan privasi (sama seperti AboutController - "terbaru"
 * yang berlaku, bukan daftar multi-entri seperti eco-tips/emission-insight)
 * yang bisa diedit admin lewat menu Pengaturan > Kelola Konten Aplikasi >
 * Kebijakan Privasi, dan dibaca sisi pengguna lewat PrivacyPolicyDialog.
 * Sebelumnya isinya statis, di-hardcode langsung di widget Flutter.
 */
class PrivacyPolicyController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'message' => 'Success get privacy policy data',
            'data' => PrivacyPolicy::latest()->first(),
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'content' => 'required|string|max:20000',
        ]);

        $policy = PrivacyPolicy::create([
            'content' => $request->content,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Privacy policy updated',
            'data' => $policy,
        ]);
    }
}
