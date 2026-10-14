<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

// 'role' sengaja TIDAK termasuk fillable - kalau nanti ada endpoint yang
// ceroboh mass-assign dari $request->all() ke User::create()/update(),
// field ini tidak akan pernah bisa dipalsukan client jadi 'admin'/
// 'superadmin' lewat situ. Satu-satunya jalur legit mengubah role adalah
// assignment atribut langsung ($user->role = ...; $user->save();) - lihat
// AuthController::register()/login() (social) dan
// AdminController::updateUserRole().
#[Fillable(['name', 'email', 'password', 'user_name', 'provider', 'provider_id', 'photo', 'phone', 'date_of_birth', 'gender', 'address'])]
#[Hidden(['password', 'remember_token', 'totp_secret'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    // Akun tetap yang selalu menjadi superadmin. Elevasi ke superadmin hanya
    // lewat daftar ini (migration + saat registrasi) - tidak ada endpoint
    // runtime untuk menjadikan akun lain superadmin, demi keamanan.
    const SUPERADMIN_EMAILS = [
        'firman.ashari@if.itera.ac.id',
        'ilhamfirman39@gmail.com',
        'ilhamfirman23@gmail.com',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'date_of_birth' => 'date',
            'password_changed_at' => 'datetime',
            'totp_secret' => 'encrypted',
        ];
    }

    public function chemTrackings()
    {
        return $this->hasMany(ChemTracking::class);
    }

    public function vehicles()
    {
        return $this->hasMany(Vehicle::class);
    }

    public function loginLogs()
    {
        return $this->hasMany(LoginLog::class);
    }

    public function passkeys()
    {
        return $this->hasMany(Passkey::class);
    }
}
