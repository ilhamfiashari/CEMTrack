<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bug_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            // 'bug' | 'feature' - lihat BugReportController.
            $table->string('type');
            $table->string('category');
            $table->string('page');
            $table->string('title');
            $table->text('description');
            $table->string('screenshot')->nullable();
            $table->boolean('allow_contact')->default(true);
            // Status triase - belum ada UI admin untuk mengubahnya, disiapkan
            // untuk pengembangan lanjutan.
            $table->string('status')->default('open');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bug_reports');
    }
};
