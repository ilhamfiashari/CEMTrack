<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Store when the code was actually verified, separately from when it was
     * sent. That timestamp is the start of the password-reset grant.
     */
    public function up(): void
    {
        Schema::table('password_otps', function (Blueprint $table) {
            $table->timestamp('verified_at')->nullable()->after('verified');
        });
    }

    public function down(): void
    {
        Schema::table('password_otps', function (Blueprint $table) {
            $table->dropColumn('verified_at');
        });
    }
};
