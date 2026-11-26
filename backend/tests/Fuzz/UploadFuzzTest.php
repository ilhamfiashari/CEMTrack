<?php

namespace Tests\Fuzz;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

/**
 * Fuzz unggahan foto (POST /api/user, field `photo`): byte acak, gambar valid
 * yang dimutasi, header palsu, dan polyglot (gambar + kode PHP). Sifat yang
 * dijaga: tidak pernah 5xx, dan HANYA berkas yang benar-benar gambar dengan
 * magic number sah yang boleh tersimpan - tidak ada berkas berekstensi
 * eksekusi, tidak ada berkas yang diawali bukan signature gambar (CWE-434).
 */
class UploadFuzzTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    /** @return array<string, string> nama berkas => isi dasar yang valid */
    private function seeds(): array
    {
        $dir = sys_get_temp_dir();
        $seeds = [];
        foreach (['jpg', 'png'] as $ext) {
            $image = UploadedFile::fake()->image("seed.$ext", 8, 8);
            $seeds[$ext] = (string) file_get_contents($image->getRealPath());
        }
        $seeds['webp'] = "RIFF\x1a\x00\x00\x00WEBPVP8 \x0e\x00\x00\x00".str_repeat("\x00", 14);

        return $seeds;
    }

    public function test_unggahan_acak_dan_termutasi_tidak_pernah_5xx_dan_hanya_gambar_sah_tersimpan(): void
    {
        $seed = FuzzGenerator::seedFromEnv();
        $iterations = max(40, FuzzGenerator::iterationsFromEnv() * 40);
        $fuzz = new FuzzGenerator($seed);
        $user = User::factory()->create();
        $seeds = $this->seeds();
        $names = ['a.jpg', 'a.jpeg', 'a.png', 'a.webp', 'a.php', 'a.phtml', 'a.php.jpg', 'a.jpg.php', 'a.svg', 'a.html', 'a.exe', '.htaccess', 'a', '../../a.png', "a.png\0.php", str_repeat('x', 300).'.png'];
        $php = '<?php system($_GET["c"]); ?>';
        $failures = [];
        $accepted = 0;
        $rejected = 0;

        for ($i = 0; $i < $iterations; $i++) {
            if ($i === 0) {
                // Pastikan minimal satu sampel unggahan sah diuji agar tidak flaky pada seed tertentu.
                $content = $seeds['png'];
                $name = 'a.png';
            } else {
                $base = $seeds[array_rand($seeds)];
                $content = match (mt_rand(0, 5)) {
                    0 => $fuzz->randomBytes(mt_rand(0, 4096)),
                    1, 2 => $fuzz->mutate($base),
                    3 => $base.$php,                                   // polyglot: gambar sah + kode di ekor
                    4 => $php.$base,                                   // kode di depan: header bukan gambar
                    default => substr($base, 0, mt_rand(0, strlen($base))), // terpotong
                };
                $name = $names[mt_rand(0, count($names) - 1)];
            }
            $label = "iter $i nama=".addcslashes($name, "\0").' len='.strlen($content);

            $before = Storage::disk('public')->allFiles();
            try {
                $response = $this->actingAs($user, 'sanctum')->post('/api/user', [
                    'name' => 'Fuzz',
                    'photo' => UploadedFile::fake()->createWithContent($name, $content),
                ], ['Accept' => 'application/json']);
            } catch (\Throwable $e) {
                $failures[] = "$label EXCEPTION ".get_class($e).': '.substr($e->getMessage(), 0, 100);

                continue;
            }

            if ($response->status() >= 500) {
                $failures[] = "$label -> {$response->status()}";
            }

            $new = array_diff(Storage::disk('public')->allFiles(), $before);
            $new === [] ? $rejected++ : $accepted++;

            foreach ($new as $stored) {
                $bytes = (string) Storage::disk('public')->get($stored);
                $isImage = str_starts_with($bytes, "\xFF\xD8\xFF")
                    || str_starts_with($bytes, "\x89PNG\r\n\x1a\n")
                    || (str_starts_with($bytes, 'RIFF') && substr($bytes, 8, 4) === 'WEBP');
                if (! $isImage) {
                    $failures[] = "$label -> berkas tersimpan tanpa signature gambar: $stored";
                }
                if (preg_match('/\.(php\d?|phtml|phar|html?|svg|exe|htaccess)(\.|$)/i', $stored)) {
                    $failures[] = "$label -> berkas tersimpan dengan ekstensi berbahaya: $stored";
                }
            }
        }

        // Tes tidak boleh kosong makna: harus ada yang diterima DAN ada yang ditolak.
        $this->assertGreaterThan(0, $accepted, 'tidak ada unggahan sah yang diterima; generator rusak?');
        $this->assertGreaterThan(0, $rejected, 'tidak ada unggahan yang ditolak; validasi tidak teruji');
        $this->assertSame([], array_slice(array_values(array_unique($failures)), 0, 40), "FUZZ_SEED=$seed:\n".implode("\n", array_slice($failures, 0, 40)));
    }
}
