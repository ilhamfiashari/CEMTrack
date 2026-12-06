<?php

namespace Tests\Fuzz;

use App\Services\LoginActivityLocationService;
use App\Support\PasswordHasher;
use Illuminate\Http\Client\Factory;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Random\Engine\Mt19937;
use Random\Randomizer;
use Tests\TestCase;

class SecurityAndContentFuzzTest extends TestCase
{
    private const CASES = 256;

    public function test_password_hasher_never_throws_on_arbitrary_hash_strings_and_preserves_verification(): void
    {
        $seed = FuzzGenerator::seedFromEnv(20261205);
        $random = new Randomizer(new Mt19937($seed + 21));
        $alphabet = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789$./!@#%^&*()_+-=';

        $knownPlain = 'CemTrack-Fuzz-Secret-2026';
        $bcryptHash = Hash::driver('bcrypt')->make($knownPlain);
        $argonHash = Hash::driver('argon2id')->make($knownPlain);

        for ($index = 0; $index < self::CASES; $index++) {
            $len = $random->getInt(0, 96);
            $mutated = '';
            for ($c = 0; $c < $len; $c++) {
                $mutated .= $alphabet[$random->getInt(0, strlen($alphabet) - 1)];
            }
            $context = "seed={$seed} case={$index}";

            // Random malformed hash must never throw RuntimeException and must return false
            $this->assertFalse(PasswordHasher::check($knownPlain, $mutated), $context);

            // Random plaintext must not validate against known hashes unless identical
            if ($mutated !== $knownPlain) {
                $this->assertFalse(PasswordHasher::check($mutated, $bcryptHash), $context);
                $this->assertFalse(PasswordHasher::check($mutated, $argonHash), $context);
            }

            // Periodic positive check for both drivers
            if ($index % 16 === 0) {
                $this->assertTrue(PasswordHasher::check($knownPlain, $bcryptHash), $context);
                $this->assertTrue(PasswordHasher::check($knownPlain, $argonHash), $context);
            }
        }
    }

    public function test_login_location_service_never_calls_provider_for_private_reserved_or_malformed_ips(): void
    {
        Cache::flush();
        Http::swap(new Factory);
        Http::fake([
            '*ipapi.co/*' => Http::response([
                'city' => 'Bandung',
                'region' => 'West Java',
                'country_name' => 'Indonesia',
            ], 200),
        ]);

        $seed = FuzzGenerator::seedFromEnv(20261205);
        $random = new Randomizer(new Mt19937($seed + 22));
        $service = new LoginActivityLocationService;

        $privateCount = 0;
        for ($index = 0; $index < self::CASES; $index++) {
            $kind = $index % 5;
            $context = "seed={$seed} case={$index} kind={$kind}";

            if ($kind === 0) {
                $ip = '10.'.$random->getInt(0, 255).'.'.$random->getInt(0, 255).'.'.$random->getInt(1, 254);
                $this->assertSame('Jaringan lokal / pengembangan', $service->initialLocation($ip), $context);
                $this->assertSame('Jaringan lokal / pengembangan', $service->resolve($ip), $context);
                $privateCount++;
            } elseif ($kind === 1) {
                $ip = '192.168.'.$random->getInt(0, 255).'.'.$random->getInt(1, 254);
                $this->assertSame('Jaringan lokal / pengembangan', $service->resolve($ip), $context);
                $privateCount++;
            } elseif ($kind === 2) {
                $ip = '127.0.0.'.$random->getInt(1, 254);
                $this->assertSame('Jaringan lokal / pengembangan', $service->resolve($ip), $context);
                $privateCount++;
            } elseif ($kind === 3) {
                $ip = 'not-an-ip-'.$random->getInt(1, 99999).':bad';
                $this->assertSame('Jaringan lokal / pengembangan', $service->resolve($ip), $context);
                $privateCount++;
            } else {
                $ip = '172.'.$random->getInt(16, 31).'.'.$random->getInt(0, 255).'.'.$random->getInt(1, 254);
                $this->assertSame('Jaringan lokal / pengembangan', $service->resolve($ip), $context);
                $privateCount++;
            }
        }

        $this->assertSame(self::CASES, $privateCount);
        Http::assertNothingSent();
    }
}
