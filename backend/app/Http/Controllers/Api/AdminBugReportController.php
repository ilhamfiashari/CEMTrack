<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BugReport;
use App\Support\Pagination;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Backend untuk halaman admin "Rekap Laporan Bug & Fitur" (Pengaturan >
 * Data Aplikasi), dibuka dari BugReportDialog sisi pengguna (lihat
 * BugReportController::store() - yang menulis baris yang dibaca di sini).
 */
class AdminBugReportController extends Controller
{
    private function applyFilters(Request $request)
    {
        $query = BugReport::query()->with('user:id,name,email');

        if ($type = $request->query('type')) {
            $query->where('type', $type);
        }
        if ($status = $request->query('status')) {
            $query->where('status', $status);
        }
        if ($priority = $request->query('priority')) {
            $query->where('priority', $priority);
        }
        if ($days = $request->query('days')) {
            $query->where('created_at', '>=', now()->subDays((int) $days));
        }
        if ($q = trim((string) $request->query('q', ''))) {
            $query->where(function ($sub) use ($q) {
                $sub->where('title', 'LIKE', "%{$q}%")
                    ->orWhere('description', 'LIKE', "%{$q}%")
                    ->orWhereHas('user', fn ($uq) => $uq->where('name', 'LIKE', "%{$q}%"));
            });
        }

        return $query;
    }

    private function serialize(BugReport $report): array
    {
        return [
            'id' => $report->id,
            'report_code' => $report->report_code,
            'type' => $report->type,
            'category' => $report->category,
            'page' => $report->page,
            'title' => $report->title,
            'description' => $report->description,
            'screenshot' => $report->screenshot,
            'allow_contact' => (bool) $report->allow_contact,
            'status' => $report->status,
            'priority' => $report->priority,
            'admin_note' => $report->admin_note,
            'admin_note_at' => $report->admin_note_at?->toIso8601String(),
            'reporter' => $report->user ? [
                'id' => $report->user->id,
                'name' => $report->user->name,
                'email' => $report->user->email,
            ] : null,
            'created_at' => $report->created_at->toIso8601String(),
            'updated_at' => $report->updated_at->toIso8601String(),
        ];
    }

    public function index(Request $request)
    {
        $perPage = Pagination::perPage($request);

        $paginated = $this->applyFilters($request)
            ->orderByDesc('created_at')
            ->paginate($perPage);

        $data = $paginated->getCollection()->map(fn (BugReport $r) => $this->serialize($r));

        return response()->json([
            'data' => $data,
            'pagination' => [
                'current_page' => $paginated->currentPage(),
                'per_page' => $paginated->perPage(),
                'total' => $paginated->total(),
                'last_page' => $paginated->lastPage(),
            ],
        ]);
    }

    /** 4 kartu KPI + donut (jenis) + breakdown status + 5 laporan terbaru, puncak halaman. */
    public function stats(Request $request)
    {
        $thisWeekStart = Carbon::now()->startOfWeek();
        $lastWeekStart = $thisWeekStart->copy()->subWeek();

        $countCreatedBetween = function (?string $type, Carbon $from, Carbon $to) {
            $q = BugReport::query()->whereBetween('created_at', [$from, $to]);
            if ($type) {
                $q->where('type', $type);
            }

            return $q->count();
        };

        $pct = function (int $current, int $previous): float {
            if ($previous === 0) {
                return $current > 0 ? 100.0 : 0.0;
            }

            return round((($current - $previous) / $previous) * 100, 1);
        };

        $totalThisWeek = $countCreatedBetween(null, $thisWeekStart, now());
        $totalLastWeek = $countCreatedBetween(null, $lastWeekStart, $thisWeekStart);
        $bugThisWeek = $countCreatedBetween(BugReport::TYPE_BUG, $thisWeekStart, now());
        $bugLastWeek = $countCreatedBetween(BugReport::TYPE_BUG, $lastWeekStart, $thisWeekStart);
        $featureThisWeek = $countCreatedBetween(BugReport::TYPE_FEATURE, $thisWeekStart, now());
        $featureLastWeek = $countCreatedBetween(BugReport::TYPE_FEATURE, $lastWeekStart, $thisWeekStart);

        $doneThisWeek = BugReport::query()->where('status', 'done')
            ->whereBetween('updated_at', [$thisWeekStart, now()])->count();
        $doneLastWeek = BugReport::query()->where('status', 'done')
            ->whereBetween('updated_at', [$lastWeekStart, $thisWeekStart])->count();

        $total = BugReport::count();
        $bugCount = BugReport::where('type', BugReport::TYPE_BUG)->count();
        $featureCount = BugReport::where('type', BugReport::TYPE_FEATURE)->count();

        $statusCounts = BugReport::selectRaw('status, count(*) as total')
            ->groupBy('status')->pluck('total', 'status');
        $statusBreakdown = collect(BugReport::STATUSES)->map(fn ($status) => [
            'status' => $status,
            'count' => (int) ($statusCounts[$status] ?? 0),
            'pct' => $total > 0 ? round((($statusCounts[$status] ?? 0) / $total) * 100, 1) : 0.0,
        ])->values();

        $recent = BugReport::with('user:id,name')
            ->orderByDesc('created_at')->limit(5)->get()
            ->map(fn (BugReport $r) => [
                'id' => $r->id,
                'title' => $r->title,
                'type' => $r->type,
                'reporter_name' => $r->user?->name,
                'created_at' => $r->created_at->toIso8601String(),
            ]);

        return response()->json([
            'data' => [
                'total' => ['count' => $total, 'change_pct' => $pct($totalThisWeek, $totalLastWeek)],
                'bug' => ['count' => $bugCount, 'change_pct' => $pct($bugThisWeek, $bugLastWeek)],
                'feature' => ['count' => $featureCount, 'change_pct' => $pct($featureThisWeek, $featureLastWeek)],
                'completed_this_week' => ['count' => $doneThisWeek, 'change_pct' => $pct($doneThisWeek, $doneLastWeek)],
                'type_breakdown' => [
                    ['type' => 'bug', 'count' => $bugCount, 'pct' => $total > 0 ? round($bugCount / $total * 100, 1) : 0.0],
                    ['type' => 'feature', 'count' => $featureCount, 'pct' => $total > 0 ? round($featureCount / $total * 100, 1) : 0.0],
                ],
                'status_breakdown' => $statusBreakdown,
                'recent' => $recent,
            ],
        ]);
    }

    /** Mengubah status dan/atau prioritas triase - tidak ada endpoint lain yang menulis baris ini. */
    public function update(Request $request, $id)
    {
        $report = BugReport::find($id);
        if (! $report) {
            return response()->json(['message' => 'Laporan tidak ditemukan.'], 404);
        }

        $validator = Validator::make($request->all(), [
            'status' => ['sometimes', 'required', 'in:'.implode(',', BugReport::STATUSES)],
            'priority' => ['sometimes', 'required', 'in:'.implode(',', BugReport::PRIORITIES)],
            // Catatan balasan admin - tampil ke pelapor di tab "Tracking
            // Laporan" miliknya. Boleh dikosongkan (string kosong) untuk
            // menghapus catatan yang sudah ada.
            'admin_note' => ['sometimes', 'nullable', 'string', 'max:2000'],
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        if (! $request->filled('status') && ! $request->filled('priority')
            && ! $request->has('admin_note')) {
            return response()->json(['errors' => ['status' => ['Isi status, prioritas, atau catatan.']]], 422);
        }

        $report->fill($request->only(['status', 'priority']));
        if ($request->has('admin_note')) {
            $report->admin_note = $request->input('admin_note') ?: null;
            $report->admin_note_at = $report->admin_note ? now() : null;
        }
        $report->save();

        return response()->json([
            'message' => 'Laporan berhasil diperbarui.',
            'data' => $this->serialize($report->fresh('user')),
        ]);
    }

    /**
     * Judul laporan dan nama pelapor ditulis pengguna biasa. Sel yang diawali
     * = + - @ dijalankan Excel/Sheets sebagai rumus saat admin membuka berkasnya
     * (CWE-1236), jadi diberi tanda petik supaya dibaca sebagai teks.
     */
    private static function csvCell(mixed $value): mixed
    {
        return is_string($value) && preg_match('/^[\s]*[=+\-@\t\r]/', $value) === 1
            ? "'".$value
            : $value;
    }

    /** CSV rekap sesuai filter aktif - dibatasi 5000 baris supaya tidak menyedot seluruh tabel di satu permintaan. */
    public function export(Request $request): StreamedResponse
    {
        $reports = $this->applyFilters($request)->orderByDesc('created_at')->limit(5000)->get();

        $callback = function () use ($reports) {
            $handle = fopen('php://output', 'w');
            fputcsv($handle, ['ID', 'Kode', 'Jenis', 'Kategori', 'Halaman', 'Judul', 'Status', 'Prioritas', 'Pelapor', 'Email', 'Tanggal']);
            foreach ($reports as $report) {
                fputcsv($handle, array_map(self::csvCell(...), [
                    $report->id,
                    $report->report_code,
                    $report->type,
                    $report->category,
                    $report->page,
                    $report->title,
                    $report->status,
                    $report->priority,
                    $report->user?->name,
                    $report->user?->email,
                    $report->created_at->toDateTimeString(),
                ]));
            }
            fclose($handle);
        };

        $filename = 'rekap-laporan-bug-fitur-'.now()->format('Ymd-His').'.csv';

        return response()->streamDownload($callback, $filename, [
            'Content-Type' => 'text/csv',
        ]);
    }
}
