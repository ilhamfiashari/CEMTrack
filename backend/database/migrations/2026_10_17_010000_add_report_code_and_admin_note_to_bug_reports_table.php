<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Menambah kolom untuk "Tracking Laporan" sisi user (Lapor Bug & Saran
 * Fitur > tab ketiga):
 * - report_code: ID singkat yang ditampilkan ke pengguna, format
 *   BUG-YYMMDD-NN / FIT-YYMMDD-NN (NN = urutan per jenis per hari).
 *   Dibuat sekali saat laporan dikirim (lihat BugReportController::store()),
 *   TIDAK dihitung ulang di sini kecuali untuk baris lama yang sudah ada.
 * - admin_note / admin_note_at: catatan balasan admin ke pelapor (diisi
 *   lewat AdminBugReportController::update()), ditampilkan di panel detail
 *   tracking milik pengguna.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('bug_reports', function (Blueprint $table) {
            $table->string('report_code')->nullable()->after('id');
            $table->text('admin_note')->nullable()->after('priority');
            $table->timestamp('admin_note_at')->nullable()->after('admin_note');
        });

        $sequenceByGroup = [];
        DB::table('bug_reports')->orderBy('type')->orderBy('created_at')->orderBy('id')
            ->get(['id', 'type', 'created_at'])
            ->each(function ($row) use (&$sequenceByGroup) {
                $date = \Illuminate\Support\Carbon::parse($row->created_at)->format('ymd');
                $prefix = $row->type === 'feature' ? 'FIT' : 'BUG';
                $groupKey = "{$prefix}-{$date}";
                $sequenceByGroup[$groupKey] = ($sequenceByGroup[$groupKey] ?? 0) + 1;
                $code = sprintf('%s-%02d', $groupKey, $sequenceByGroup[$groupKey]);
                DB::table('bug_reports')->where('id', $row->id)->update(['report_code' => $code]);
            });

        Schema::table('bug_reports', function (Blueprint $table) {
            $table->string('report_code')->nullable(false)->unique()->change();
        });
    }

    public function down(): void
    {
        Schema::table('bug_reports', function (Blueprint $table) {
            $table->dropColumn(['report_code', 'admin_note', 'admin_note_at']);
        });
    }
};
