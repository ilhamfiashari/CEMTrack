<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use App\Models\UploadEndpointSetting;
use App\Models\Vehicle;
use App\Services\ActivityLogService;
use App\Support\PhotoUpload;
use App\Support\Pagination;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class VehicleController extends Controller
{
    public function __construct(
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function index(Request $request)
    {
        $vehicles = $request->user()
            ->vehicles()
            ->latest()
            // ->where('status', 'aktif')
            ->get();

        return response()->json([
            'message' => 'Vehicle list fetched successfully.',
            'data' => $vehicles,
        ]);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'vehicle_name' => 'required|string|max:255',
            'photo' => PhotoUpload::rulesForEndpoint(UploadEndpointSetting::KEY_VEHICLE_PHOTO_USER),
            'fuel_type' => 'required|in:Bensin,Solar',
            'year' => 'required|integer|min:1900|max:' . (date('Y') + 1),
            'engine_capacity' => 'required|integer|min:1|max:100000',
            'fuel_consumption' => 'nullable|integer|min:0|max:100000',
            'fuel_variant' => 'nullable|string|max:50',
            // 'fuel_consumption' => 'required|integer|min:1',
            // 'fuel_variant' => 'required|string|in:RON 90,RON 92,RON 95,RON 98,RON 100,CN 48,CN 51,CN 53',
            'status' => 'required|in:aktif,tidak aktif',
            'plate_number' => 'required|string|max:20',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $data = $request->only([
            'vehicle_name',
            'fuel_type',
            'year',
            'engine_capacity',
            'fuel_consumption',
            'fuel_variant',
            'status',
            'plate_number',
        ]);

        if ($request->hasFile('photo')) {
            $data['photo'] = PhotoUpload::store($request->file('photo'), 'vehicles');
        }

        $data['user_id'] = $request->user()->id;

        $vehicle = Vehicle::create($data);

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_VEHICLE_CREATE,
            'Menambahkan kendaraan '.$vehicle->plate_number,
            $request,
        );

        return response()->json([
            'message' => 'Vehicle added successfully.',
            'data' => $vehicle,
        ], 201);
    }

    public function show(Request $request, $id)
    {
        // Dicari manual (bukan route-model binding) supaya bisa mengembalikan
        // pesan 404 yang jelas alih-alih pesan generik bawaan Laravel saat ID
        // tidak ditemukan.
        $vehicle = Vehicle::find($id);

        if (!$vehicle) {
            return response()->json([
                'success' => false,
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($vehicle->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Forbidden.'], 403);
        }

        return response()->json([
            'success' => true,
            'message' => 'Vehicle detail fetched successfully.',
            'data' => $vehicle->load('user'),
        ]);
    }

    public function adminIndex(Request $request)
    {
        $vehicles = Vehicle::with('user')
            ->latest()
            ->paginate(Pagination::perPage($request));

        return response()->json([
            'message' => 'Vehicle list fetched successfully.',
            'data' => $vehicles->items(),
            'pagination' => [
                'current_page' => $vehicles->currentPage(),
                'per_page' => $vehicles->perPage(),
                'total' => $vehicles->total(),
                'last_page' => $vehicles->lastPage(),
            ],
        ]);
    }

    public function adminShow(Vehicle $vehicle)
    {
        return response()->json([
            'message' => 'Vehicle detail fetched successfully.',
            'data' => $vehicle->load('user'),
        ]);
    }

    function edit(Request $request, $vehicle)
    {
        $vehicleModel = Vehicle::find($vehicle);

        if (!$vehicleModel) {
            return response()->json([
                'success' => false,
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($vehicleModel->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki akses untuk mengubah kendaraan ini.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'vehicle_name' => 'required|string|max:255',
            'photo' => PhotoUpload::rulesForEndpoint(UploadEndpointSetting::KEY_VEHICLE_PHOTO_USER),
            'fuel_type' => 'required|in:Bensin,Solar',
            'year' => 'required|integer|min:1900|max:' . (date('Y') + 1),
            'engine_capacity' => 'required|integer|min:1|max:100000',
            'fuel_consumption' => 'nullable|integer|min:0|max:100000',
            'fuel_variant' => 'nullable|string|max:50',
            'status' => 'required|in:aktif,tidak aktif',
            'plate_number' => 'required|string|max:20',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $data = $request->only([
            'vehicle_name',
            'fuel_type',
            'year',
            'engine_capacity',
            'fuel_consumption',
            'fuel_variant',
            'status',
            'plate_number',
        ]);

        if ($request->hasFile('photo')) {
            $data['photo'] = PhotoUpload::store($request->file('photo'), 'vehicles');
        }

        $vehicleModel->update($data);

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_VEHICLE_UPDATE,
            'Mengubah data kendaraan '.$vehicleModel->plate_number,
            $request,
        );

        return response()->json([
            'message' => 'Vehicle updated successfully.',
            'data' => $vehicleModel->fresh(),
        ]);
    }

    public function delete(Request $request, $id)
    {
        $vehicle = Vehicle::find($id);

        if (!$vehicle) {
            return response()->json([
                'success' => false,
                'message' => 'Kendaraan dengan ID tersebut tidak ditemukan.'
            ], 404);
        }

        if ($vehicle->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak memiliki akses untuk menghapus kendaraan ini.'
            ], 403);
        }

        $plateNumber = $vehicle->plate_number;
        $vehicle->delete();

        $this->activityLogs->record(
            $request->user(),
            ActivityLog::TYPE_VEHICLE_DELETE,
            'Menghapus kendaraan '.$plateNumber,
            $request,
        );

        return response()->json([
            'success' => true,
            'message' => 'Vehicle deleted successfully.'
        ]);
    }
}
