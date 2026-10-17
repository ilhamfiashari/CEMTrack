<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Menambah kolom triase admin untuk "Rekap Laporan Bug & Fitur":
 * - priority: 'low' | 'medium' | 'high', diisi admin (pengirim laporan
 *   tidak pernah mengisi ini) - default 'medium'.
 * - status: memperluas dari 1 nilai praktis ('open', belum ada UI admin
 *   untuk mengubahnya) ke 5 nilai workflow triase:
 *   'new' | 'in_review' | 'in_progress' | 'done' | 'backlog'.
 *   Baris lama yang masih 'open' dipetakan ke 'new'.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('bug_reports', function (Blueprint $table) {
            $table->string('priority')->default('medium')->after('status');
        });

        DB::table('bug_reports')->where('status', 'open')->update(['status' => 'new']);

        Schema::table('bug_reports', function (Blueprint $table) {
            $table->string('status')->default('new')->change();
        });
    }

    public function down(): void
    {
        Schema::table('bug_reports', function (Blueprint $table) {
            $table->dropColumn('priority');
            $table->string('status')->default('open')->change();
        });
    }
};
