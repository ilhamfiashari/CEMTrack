<?php

use App\Models\User;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Widen role enum agar mendukung 'superadmin', lalu naikkan akun tetap
     * di User::SUPERADMIN_EMAILS (jika sudah terdaftar) menjadi superadmin.
     */
    public function up(): void
    {
        // SQLite tidak punya ENUM (kolomnya sudah TEXT bebas) dan tidak
        // mendukung sintaks MODIFY COLUMN - lewati ALTER di sana, cukup
        // jalankan untuk MySQL/MariaDB (dipakai di produksi).
        if (DB::connection()->getDriverName() === 'mysql') {
            DB::statement("ALTER TABLE users MODIFY COLUMN role ENUM('user', 'admin', 'superadmin') NOT NULL DEFAULT 'user'");
        }

        DB::table('users')
            ->whereIn('email', User::SUPERADMIN_EMAILS)
            ->update(['role' => 'superadmin']);
    }

    public function down(): void
    {
        DB::table('users')
            ->where('role', 'superadmin')
            ->update(['role' => 'admin']);

        if (DB::connection()->getDriverName() === 'mysql') {
            DB::statement("ALTER TABLE users MODIFY COLUMN role ENUM('user', 'admin') NOT NULL DEFAULT 'user'");
        }
    }
};
