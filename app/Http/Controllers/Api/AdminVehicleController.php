<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Vehicle;

class AdminVehicleController extends Controller
{
    /**
     * Mengambil daftar kendaraan dengan filter nama/plat dan status
     */
    public function getVehicles(Request $request)
    {
        return $this->generateVehicleResponse($request);
    }

    /**
     * Memperbarui status kendaraan (Aktif / Nonaktif)
     */
    public function updateVehicle(Request $request, $id)
    {

        $vehicle = Vehicle::findOrFail($id);
        
        // Memastikan status tersimpan dalam huruf kecil sesuai default migration ('aktif' / 'nonaktif')
        if($request->is_active) {
            $vehicle->status = strtolower('aktif');
        } else {
            $vehicle->status = strtolower('nonaktif');
        }

        $vehicle->save();

        // Mengembalikan response list terbaru
        return $this->generateVehicleResponse($request);
    }

    /**
     * Menghapus kendaraan
     */
    public function deleteVehicle(Request $request, $id)
    {
        $vehicle = Vehicle::findOrFail($id);
        $vehicle->delete();

        // Mengembalikan response list terbaru setelah data dihapus
        return $this->generateVehicleResponse($request);
    }

    /**
     * Private helper untuk memproses query dan format response
     * Digunakan ulang agar format response selalu konsisten
     */
    private function generateVehicleResponse(Request $request)
    {
        $queryStr = $request->query('q');
        $statusFilter = $request->query('status');

        // Mengambil data kendaraan beserta relasi user (pemilik) dan chemTrackings (untuk metrik)
        $query = Vehicle::with(['user', 'chemTrackings']);

        // Filter Pencarian (Nama Kendaraan atau Plat Nomor)
        if (!empty($queryStr)) {
            $query->where(function ($q) use ($queryStr) {
                $q->where('vehicle_name', 'LIKE', "%{$queryStr}%");
            });
        }

        // Filter Status
        // Mengabaikan filter jika valuenya kosong atau "Semua Status" dari mobile
        if (!empty($statusFilter) && strtolower($statusFilter) !== 'semua status') {
            $query->where('status', strtolower($statusFilter));
        }

        $vehicles = $query->get();

        // Hitung Summary Cards (Berdasarkan hasil query saat ini)
        $totalVehicles = $vehicles->count();
        $activeVehicles = $vehicles->where('status', 'aktif')->count();
        $inactiveVehicles = $vehicles->where('status', 'nonaktif')->count();
        
        // Mapping Data untuk List Item
        $data = $vehicles->map(function ($v) {
            $trackings = $v->chemTrackings;

            // Kalkulasi dari tabel chem_trackings
            $totalCo2 = $trackings->sum('co2');
            $totalCh4 = $trackings->sum('ch4');
            $totalN2o = $trackings->sum('n2o');
            $totalDistance = $trackings->sum('distance');
            $tripCount = $trackings->count();

            // Kalkulasi Tambahan
            $totalEmission = $totalCo2 + $totalCh4 + $totalN2o;
            $avgCo2 = $totalDistance > 0 ? ($totalCo2 / $totalDistance) : 0; // Rata-rata CO2 per Km

            return [
                'id' => $v->id,
                'plate_number' => $v->plate_number ?? '-',
                'vehicle_name' => $v->vehicle_name,
                'owner_name' => $v->user ? $v->user->name : 'Tidak Diketahui',
                'status' => $v->status,
                'photo' => $v->photo,
                'fuel_type' => $v->fuel_type,
                'metrics' => [
                    'co2_kg' => round($totalCo2, 2),
                    'ch4_kg' => round($totalCh4, 2),
                    'n2o_kg' => round($totalN2o, 2),
                    'distance_km' => round($totalDistance, 2),
                    'trip_count' => $tripCount,
                    'total_emission_kg' => round($totalEmission, 2), // <- Data baru
                    'avg_co2_kg' => round($avgCo2, 2),               // <- Data baru
                ]
            ];
        });

        // Hitung Total Jarak Keseluruhan untuk Summary Card
        $totalDistanceKm = $data->sum('metrics.distance_km');

        return response()->json([
            'summary' => [
                'total_vehicles' => $totalVehicles,
                'active_vehicles' => $activeVehicles,
                'inactive_vehicles' => $inactiveVehicles,
                'total_distance_km' => round($totalDistanceKm, 0), // Dibulatkan tanpa desimal sesuai desain
            ],
            'data' => $data->values() // values() untuk memastikan array json yang dikembalikan reset index
        ]);
    }
}