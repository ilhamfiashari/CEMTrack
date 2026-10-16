<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\BugReport;
use App\Services\ActivityLogService;
use App\Support\PhotoUpload;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * "Lapor Bug & Saran Fitur" di Pengaturan > Bantuan & Informasi. Belum ada
 * halaman admin untuk meninjau laporan yang masuk - tabelnya sudah
 * disiapkan (lihat migration create_bug_reports_table) untuk pengembangan
 * lanjutan.
 */
class BugReportController extends Controller
{
    public function __construct(
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'type' => 'required|in:'.BugReport::TYPE_BUG.','.BugReport::TYPE_FEATURE,
            'category' => 'required|string|max:100',
            'page' => 'required|string|max:100',
            'title' => 'required|string|max:150',
            'description' => 'required|string|max:1000',
            // Beda dari foto profil/kendaraan (1MB, JPG/PNG saja): screenshot
            // layar penuh wajar lebih besar, dan WEBP juga diterima.
            'screenshot' => PhotoUpload::rules(['jpg', 'jpeg', 'png', 'webp'], 5 * 1024 * 1024),
            // Dikirim lewat multipart form (bukan JSON), jadi nilainya selalu
            // string - Laravel's 'boolean' rule TIDAK menerima literal string
            // "true"/"false" (cuma true/false/1/0/"1"/"0"), padahal itu persis
            // yang dikirim FormData.fromMap() di sisi Flutter untuk nilai bool.
            'allow_contact' => ['required', 'in:true,false,1,0'],
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $data = $request->only(['type', 'category', 'page', 'title', 'description']);
        // Request multipart mengirim boolean sebagai string ('true'/'false') -
        // cast (bool) polos akan membuat "false" dianggap true karena string
        // itu sendiri tidak kosong.
        $data['allow_contact'] = filter_var($request->input('allow_contact'), FILTER_VALIDATE_BOOLEAN);

        if ($request->hasFile('screenshot')) {
            $data['screenshot'] = PhotoUpload::store($request->file('screenshot'), 'bug-reports');
        }

        $data['user_id'] = $request->user()->id;

        $report = BugReport::create($data);

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_BUG_REPORT,
            $report->type === BugReport::TYPE_BUG
                ? 'Mengirim laporan bug: '.$report->title
                : 'Mengirim saran fitur: '.$report->title,
            $request,
        );

        return response()->json([
            'message' => 'Report submitted successfully.',
            'data' => $report,
        ], 201);
    }
}
