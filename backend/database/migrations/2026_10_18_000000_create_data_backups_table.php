<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('data_backups', function (Blueprint $table) {
            $table->id();
            $table->string('filename');
            $table->unsignedBigInteger('size_bytes')->default(0);
            // Apa saja yang disertakan dump ini - lihat App\Services\BackupService.
            $table->json('includes');
            // manual (ditekan admin) atau auto_before_restore (pengaman otomatis
            // sebelum BackupService::restore() menimpa data).
            $table->string('type')->default('manual');
            $table->string('status')->default('success');
            $table->text('failure_reason')->nullable();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('data_backups');
    }
};
