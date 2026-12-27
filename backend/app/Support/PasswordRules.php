<?php

namespace App\Support;

use App\Models\SecurityPolicy;
use Closure;

/**
 * Satu-satunya aturan password baru di aplikasi ini: pendaftaran, ganti
 * password, reset lewat OTP, dan reset lewat link memakai aturan yang sama
 * (CWE-521). Dulu tiap jalur menulis aturannya sendiri, sehingga pendaftaran
 * menerima password lemah yang ditolak di jalur lain.
 */
final class PasswordRules
{
    public const MAX_LENGTH = 255;

    public const FORMAT_MESSAGE = 'Password harus memiliki huruf besar, huruf kecil, dan angka atau simbol.';

    /**
     * Password yang memenuhi syarat huruf/angka tetapi selalu ada di urutan
     * teratas daftar kebocoran (OWASP A07:2025). Dibandingkan tanpa membedakan
     * huruf besar/kecil dan tanpa simbol di ujungnya, jadi "Password123!"
     * tertangkap oleh "password123".
     */
    private const COMMON = [
        'password', 'password1', 'password12', 'password123', 'password1234',
        'password12345', 'password123456', 'passw0rd', 'passw0rd1', 'passw0rd123',
        'p@ssw0rd', 'p@ssw0rd1', 'p@ssw0rd123', 'p@ssword', 'p@ssword1', 'p@ssword123',
        'qwerty12', 'qwerty123', 'qwerty1234', 'qwerty12345', 'qwertyuiop', 'qwertyuiop1',
        'qwerty123456', '1q2w3e4r', '1q2w3e4r5t', '1qaz2wsx', 'q1w2e3r4', 'q1w2e3r4t5',
        'abc12345', 'abcd1234', 'abcde12345', 'abcdef123', 'abc123456', 'aa123456', 'aa12345678',
        'a1b2c3d4', 'a123456789', 'asdf1234', 'asdfghjkl1', 'zxcvbnm1', 'zxcvbnm123',
        'admin123', 'admin1234', 'admin12345', 'administrator1', 'superadmin123',
        'welcome1', 'welcome123', 'welcome1234', 'letmein1', 'letmein123', 'changeme1', 'changeme123',
        'iloveyou1', 'iloveyou123', 'sunshine1', 'princess1', 'football1', 'baseball1', 'monkey123',
        'dragon123', 'master123', 'superman1', 'michael1', 'charlie1', 'trustno1',
        'indonesia1', 'indonesia123', 'indonesia45', 'bismillah1', 'bismillah123', 'sayang123',
        'rahasia1', 'rahasia123', 'jakarta1', 'jakarta123', 'lampung1', 'lampung123',
        'cemtrack', 'cemtrack1', 'cemtrack123', 'cemtrack1234',
    ];

    /** @return array<int, string|Closure> */
    public static function rules(bool $confirmed = false): array
    {
        $rules = [
            'bail',
            'required',
            'string',
            // Tidak pernah di bawah 8, sekalipun baris kebijakan lama di
            // database masih menyimpan angka yang lebih kecil.
            'min:'.max(8, (int) SecurityPolicy::current()->min_password_length),
            'max:'.self::MAX_LENGTH,
        ];

        if ($confirmed) {
            $rules[] = 'confirmed';
        }

        $rules[] = 'regex:/^(?=.*[a-z])(?=.*[A-Z])(?=.*[\d\W]).+$/';
        $rules[] = function (string $attribute, mixed $value, Closure $fail): void {
            if (is_string($value) && self::isCommon($value)) {
                $fail('Password ini terlalu umum dan mudah ditebak. Pilih password lain.');
            }
        };

        return $rules;
    }

    public static function isCommon(string $password): bool
    {
        $lower = mb_strtolower($password);

        return in_array($lower, self::COMMON, true)
            || in_array((string) preg_replace('/[^a-z0-9]+$/', '', $lower), self::COMMON, true);
    }
}
