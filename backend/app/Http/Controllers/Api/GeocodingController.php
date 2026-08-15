<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\GeocodingService;
use Illuminate\Http\Request;

class GeocodingController extends Controller
{
    public function __construct(private GeocodingService $geocodingService)
    {
    }

    /**
     * Reverse-geocode satu titik koordinat untuk ditampilkan langsung di
     * aplikasi (mis. layar tracking live), terpisah dari penyimpanan nama
     * lokasi saat trip disimpan di ChemTrackingController@store.
     */
    public function reverse(Request $request)
    {
        $request->validate([
            'lat' => 'required|numeric|between:-90,90',
            'lng' => 'required|numeric|between:-180,180',
        ]);

        $locationName = $this->geocodingService->reverseGeocode(
            (float) $request->lat,
            (float) $request->lng
        );

        return response()->json([
            'location_name' => $locationName,
        ]);
    }
}
