<?php

namespace App\Support;

use Illuminate\Http\Request;

/**
 * Ukuran halaman dari klien selalu dibatasi (CWE-770/CWE-20). Nilai mentah
 * `per_page` yang dilempar langsung ke paginate() memungkinkan satu permintaan
 * menarik seluruh tabel (mis. per_page=1000000) atau mengirim nilai negatif/teks.
 */
class Pagination
{
    public const DEFAULT = 10;

    public const MAX = 100;

    public static function perPage(Request $request, int $default = self::DEFAULT, int $max = self::MAX): int
    {
        $raw = $request->input('per_page', $default);

        if (! is_numeric($raw)) {
            return $default;
        }

        return max(1, min($max, (int) $raw));
    }
}
