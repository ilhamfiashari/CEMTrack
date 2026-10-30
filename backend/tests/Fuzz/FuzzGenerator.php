<?php

namespace Tests\Fuzz;

/**
 * Pembangkit input acak untuk fuzz testing. Seluruhnya ditentukan oleh satu
 * seed (mt_srand), jadi kegagalan di CI bisa diulang persis di mesin lokal:
 *   FUZZ_SEED=123 php artisan test tests/Fuzz
 * Tanpa FUZZ_SEED, seed tetap dipakai agar CI deterministik; workflow
 * terjadwal memberi seed baru tiap minggu supaya ruang input terus bergeser.
 */
final class FuzzGenerator
{
    /** Nilai yang sejarahnya sering memicu bug: batas angka, injeksi, traversal, unicode. */
    private const NASTY_STRINGS = [
        '', ' ', "\0", "\r\n", '0', '-1', '1e999', 'NaN', 'null', 'true', '[]', '{}',
        "' OR '1'='1", '"; DROP TABLE users; --', '%27%20OR%201%3D1', '<script>alert(1)</script>',
        '{{7*7}}', '${jndi:ldap://x/a}', '../../etc/passwd', '..\\..\\windows\\win.ini', '%2e%2e%2f',
        'file:///etc/passwd', 'http://169.254.169.254/latest/meta-data', 'php://filter/read=convert.base64-encode/resource=.env',
        '9223372036854775807', '9223372036854775808', '-9223372036854775809', '4294967296',
        "\u{202E}evil", "\u{FEFF}", "\u{0000}", "😀", "ａｄｍｉｎ", "İ", "ß",
        'admin@example.com', 'a@b', '@', '+62', '2026-02-30', '0000-00-00', '24:61:61',
    ];

    public function __construct(public readonly int $seed)
    {
        mt_srand($seed);
    }

    public static function seedFromEnv(int $default = 20261030): int
    {
        $value = getenv('FUZZ_SEED');

        return $value !== false && $value !== '' ? (int) $value : $default;
    }

    public static function iterationsFromEnv(int $default = 2): int
    {
        $value = getenv('FUZZ_ITER');

        return $value !== false && (int) $value > 0 ? (int) $value : $default;
    }

    public function scalar(): mixed
    {
        return match (mt_rand(0, 9)) {
            0 => null,
            1 => (bool) mt_rand(0, 1),
            2 => mt_rand(-5, 5),
            3 => [PHP_INT_MAX, PHP_INT_MIN, 0, -0.0, 1.0E+308, -1.0E+308, 5.0E-324][mt_rand(0, 6)],
            4 => mt_rand() / mt_getrandmax() * 1000 - 500,
            5, 6 => self::NASTY_STRINGS[mt_rand(0, count(self::NASTY_STRINGS) - 1)],
            7 => str_repeat(self::NASTY_STRINGS[mt_rand(0, count(self::NASTY_STRINGS) - 1)] ?: 'A', mt_rand(1, 400)),
            8 => $this->randomString(mt_rand(0, 60)),
            default => (string) mt_rand(),
        };
    }

    public function value(int $depth = 0): mixed
    {
        if ($depth >= 3 || mt_rand(0, 3) > 0) {
            return $this->scalar();
        }

        $items = [];
        for ($i = 0, $n = mt_rand(0, 4); $i < $n; $i++) {
            $items[mt_rand(0, 1) ? $this->key() : $i] = $this->value($depth + 1);
        }

        return $items;
    }

    /** Badan JSON: nama field yang umum dipakai API ini dengan nilai acak, ditambah field liar. */
    public function body(): array
    {
        $known = ['name', 'email', 'password', 'password_confirmation', 'current_password', 'new_password', 'token', 'otp', 'code',
            'vehicle_id', 'user_id', 'role', 'status', 'is_active', 'search', 'query', 'sort', 'period', 'per_page', 'page',
            'start_date', 'end_date', 'year', 'fuel_type', 'engine_capacity', 'plate_number', 'vehicle_name', 'distance',
            'duration', 'co2', 'ch4', 'n2o', 'start_time', 'end_time', 'route_points', 'title', 'description', 'message',
            'content', 'version', 'ids', 'items', 'data', 'lat', 'lng', 'latitude', 'longitude', 'locale', 'credential',
            'id_token', 'device_name', 'photo', 'enabled', 'key', 'value', 'allowed_extensions', 'max_bytes'];

        $body = [];
        for ($i = 0, $n = mt_rand(0, 8); $i < $n; $i++) {
            $body[$known[mt_rand(0, count($known) - 1)]] = $this->value();
        }
        for ($i = 0, $n = mt_rand(0, 2); $i < $n; $i++) {
            $body[$this->key()] = $this->value();
        }

        return $body;
    }

    public function query(): array
    {
        $query = [];
        foreach (['per_page', 'page', 'search', 'sort', 'direction', 'period', 'start_date', 'end_date', 'vehicle_id', 'status', 'role'] as $key) {
            if (mt_rand(0, 2) === 0) {
                $query[$key] = mt_rand(0, 4) === 0 ? [$this->scalar()] : $this->scalar();
            }
        }

        return $query;
    }

    public function key(): string
    {
        return (string) (mt_rand(0, 3) === 0 ? $this->scalar() : $this->randomString(mt_rand(1, 12)));
    }

    public function pathSegment(): string
    {
        $value = $this->scalar();

        return rawurlencode(is_scalar($value) ? (string) $value : json_encode($value));
    }

    public function randomString(int $length): string
    {
        $out = '';
        for ($i = 0; $i < $length; $i++) {
            $out .= chr(mt_rand(32, 126));
        }

        return $out;
    }

    public function randomBytes(int $length): string
    {
        $out = '';
        for ($i = 0; $i < $length; $i++) {
            $out .= chr(mt_rand(0, 255));
        }

        return $out;
    }

    /** Ubah beberapa byte: balik, hapus, sisipkan, atau potong. Strategi mutasi dasar fuzzer. */
    public function mutate(string $data): string
    {
        for ($i = 0, $n = mt_rand(1, 6); $i < $n && $data !== ''; $i++) {
            $pos = mt_rand(0, strlen($data) - 1);
            switch (mt_rand(0, 4)) {
                case 0: $data[$pos] = chr(ord($data[$pos]) ^ (1 << mt_rand(0, 7)));
                    break;
                case 1: $data = substr($data, 0, $pos).substr($data, $pos + 1);
                    break;
                case 2: $data = substr($data, 0, $pos).$this->randomBytes(mt_rand(1, 16)).substr($data, $pos);
                    break;
                case 3: $data = substr($data, 0, $pos);
                    break;
                default: $data[$pos] = chr(mt_rand(0, 255));
            }
        }

        return $data;
    }
}
