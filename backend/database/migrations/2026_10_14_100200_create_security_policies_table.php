<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('security_policies', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('min_password_length')->default(8);
            $table->unsignedInteger('max_login_attempts')->default(10);
            $table->unsignedInteger('login_lockout_minutes')->default(15);
            $table->unsignedInteger('session_idle_timeout_minutes')->nullable();
            $table->boolean('require_2fa_for_admin')->default(false);
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('security_policies');
    }
};
