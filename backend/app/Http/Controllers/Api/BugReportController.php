<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\BugReport;
use App\Models\UploadEndpointSetting;
use App\Services\ActivityLogService;
use App\Support\Pagination;
use App\Support\PhotoUpload;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

/**
 * "Lapor Bug & Saran Fitur" di Pengaturan > Bantuan & Informasi - store()
 * menerima laporan baru, myReports() menyuplai tab "Tracking Laporan" milik
 * pengirimnya sendiri. Peninjauan admin (status/prioritas/catatan balasan)
 * ada di AdminBugReportController.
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
            'screenshot' => PhotoUpload::rulesForEndpoint(
                UploadEndpointSetting::KEY_BUG_REPORT_SCREENSHOT,
                ['jpg', 'jpeg', 'png', 'webp'],
                5 * 1024 * 1024,
            ),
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
        $data['report_code'] = BugReport::generateReportCode($data['type']);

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

    /** Tab "Tracking Laporan" - HANYA laporan milik pengirim sendiri, tidak pernah punya pengguna lain. */
    public function myReports(Request $request)
    {
        $query = BugReport::query()->where('user_id', $request->user()->id);

        if ($status = $request->query('status')) {
            $query->where('status', $status);
        }
        if ($q = trim((string) $request->query('q', ''))) {
            $query->where(function ($sub) use ($q) {
                $sub->where('title', 'LIKE', "%{$q}%")
                    ->orWhere('report_code', 'LIKE', "%{$q}%");
            });
        }

        // Ringkasan dihitung dari SELURUH laporan user (bukan dari hasil
        // filter/paginasi di atas) - 3 kartu KPI di puncak tab harus tetap
        // menunjukkan total sesungguhnya walau pengguna sedang memfilter.
        $allMine = BugReport::query()->where('user_id', $request->user()->id);
        $summary = [
            'total' => (clone $allMine)->count(),
            'in_progress' => (clone $allMine)->where('status', 'in_progress')->count(),
            'done' => (clone $allMine)->where('status', 'done')->count(),
        ];

        $paginated = $query->orderByDesc('created_at')->paginate(Pagination::perPage($request));

        $data = $paginated->getCollection()->map(fn (BugReport $r) => [
            'id' => $r->id,
            'report_code' => $r->report_code,
            'type' => $r->type,
            'category' => $r->category,
            'page' => $r->page,
            'title' => $r->title,
            'description' => $r->description,
            'screenshot' => $r->screenshot,
            'status' => $r->status,
            'admin_note' => $r->admin_note,
            'admin_note_at' => $r->admin_note_at?->toIso8601String(),
            'created_at' => $r->created_at->toIso8601String(),
        ]);

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
            'summary' => $summary,
        ]);
    }
}
