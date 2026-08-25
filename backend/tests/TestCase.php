<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Support\Facades\Http;

abstract class TestCase extends BaseTestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        // Pengujian tidak boleh pernah menghubungi layanan luar sungguhan.
        // Yang paling relevan di aplikasi ini adalah Nominatim/OSM, dipakai
        // ChemTrackingController@store untuk mengubah koordinat awal/akhir
        // perjalanan menjadi nama lokasi. Layanannya gratis dengan batas
        // 1 permintaan per detik untuk SELURUH aplikasi - kalau pengujian
        // ikut memakainya, selain jadi lambat dan bergantung jaringan, IP
        // pengembang juga berisiko diblokir.
        //
        // preventStrayRequests() membuat panggilan HTTP yang belum
        // di-fake langsung gagal, bukan diam-diam lolos ke internet.
        Http::preventStrayRequests();
        Http::fake([
            '*' => Http::response([
                'display_name' => 'Lokasi Uji, Bandar Lampung',
                'address' => ['road' => 'Jalan Uji'],
            ], 200),
        ]);
    }
}
