<?php

namespace Tests\Feature;

use App\Models\MaintenanceSetting;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Perilaku model MaintenanceSetting secara langsung (batas waktu, payload
 * publik, Retry-After). Pengujian lewat HTTP ada di MaintenanceModeTest.
 */
class MaintenanceSettingTest extends TestCase
{
    use RefreshDatabase;

    private function set(array $attributes): void
    {
        MaintenanceSetting::current()->fill($attributes)->save();
        MaintenanceSetting::forgetCache();
    }

    public function test_current_membuat_satu_baris_ber_id_1_dan_idempoten(): void
    {
        $first = MaintenanceSetting::current();
        $second = MaintenanceSetting::current();

        $this->assertSame(1, $first->id);
        $this->assertSame(1, $second->id);
        $this->assertSame(1, MaintenanceSetting::count());
        $this->assertFalse($first->is_enabled);
    }

    public function test_batas_waktu_selesai_bersifat_eksklusif(): void
    {
        $end = CarbonImmutable::parse('2026-10-25 12:00:00');
        $this->set(['is_enabled' => true, 'ends_at' => $end]);

        $this->assertTrue(MaintenanceSetting::isActive($end->subSecond()));
        $this->assertFalse(MaintenanceSetting::isActive($end), 'tepat di waktu selesai sudah tidak aktif');
        $this->assertFalse(MaintenanceSetting::isActive($end->addSecond()));
    }

    public function test_batas_waktu_mulai_bersifat_inklusif(): void
    {
        $start = CarbonImmutable::parse('2026-10-25 10:00:00');
        $this->set([
            'is_enabled' => true,
            'starts_at' => $start,
            'ends_at' => $start->addHours(2),
        ]);

        $this->assertFalse(MaintenanceSetting::isActive($start->subSecond()));
        $this->assertTrue(MaintenanceSetting::isActive($start), 'tepat di waktu mulai sudah aktif');
    }

    public function test_saklar_mati_mengalahkan_jendela_waktu(): void
    {
        $this->set([
            'is_enabled' => false,
            'starts_at' => now()->subHour(),
            'ends_at' => now()->addHour(),
        ]);

        $this->assertFalse(MaintenanceSetting::isActive());
    }

    public function test_payload_publik_menyembunyikan_jadwal_dan_pesan_saat_saklar_mati(): void
    {
        $this->set([
            'is_enabled' => false,
            'starts_at' => now()->subHour(),
            'ends_at' => now()->addHour(),
            'message' => 'Rahasia internal',
        ]);

        $payload = MaintenanceSetting::publicPayload();

        $this->assertFalse($payload['active']);
        $this->assertNull($payload['starts_at']);
        $this->assertNull($payload['ends_at']);
        $this->assertNull($payload['message']);
    }

    public function test_payload_publik_menandai_scheduled_hanya_sebelum_waktu_mulai(): void
    {
        $now = CarbonImmutable::parse('2026-10-25 09:00:00');
        $this->set([
            'is_enabled' => true,
            'starts_at' => $now->addHour(),
            'ends_at' => $now->addHours(3),
        ]);

        $this->assertTrue(MaintenanceSetting::publicPayload($now)['scheduled']);
        $this->assertFalse(MaintenanceSetting::publicPayload($now->addHours(2))['scheduled']);
        $this->assertTrue(MaintenanceSetting::publicPayload($now->addHours(2))['active']);
    }

    public function test_retry_after_dibatasi_antara_15_dan_3600_detik(): void
    {
        $this->set(['is_enabled' => true, 'ends_at' => now()->addSeconds(5)]);
        $this->assertSame('15', MaintenanceSetting::blockedResponse()->headers->get('Retry-After'));

        $this->set(['is_enabled' => true, 'ends_at' => now()->addHours(5)]);
        $this->assertSame('3600', MaintenanceSetting::blockedResponse()->headers->get('Retry-After'));

        $this->set(['is_enabled' => true, 'ends_at' => null]);
        $this->assertSame('60', MaintenanceSetting::blockedResponse()->headers->get('Retry-After'));
    }

    public function test_respons_diblokir_berstatus_503_dengan_penanda_maintenance(): void
    {
        $this->set(['is_enabled' => true, 'ends_at' => now()->addHour()]);

        $response = MaintenanceSetting::blockedResponse();

        $this->assertSame(503, $response->getStatusCode());
        $data = $response->getData(true);
        $this->assertTrue($data['maintenance']);
        $this->assertTrue($data['maintenance_status']['active']);
    }
}
