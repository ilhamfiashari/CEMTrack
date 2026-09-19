<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('passkeys', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            // Base64url credential ID. Kunci privat/biometrik tidak disimpan.
            $table->string('credential_id', 512)->unique();
            // CredentialRecord WebAuthn berisi kunci publik dan counter saja.
            $table->longText('credential_data');
            $table->string('name', 100)->default('Passkey');
            $table->timestamp('last_used_at')->nullable();
            $table->timestamps();

            $table->index('user_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('passkeys');
    }
};
