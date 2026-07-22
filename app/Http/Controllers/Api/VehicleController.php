<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Vehicle;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class VehicleController extends Controller
{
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
            'photo' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
            'fuel_type' => 'required|in:Bensin,Solar',
            'year' => 'required|integer|min:1900|max:' . (date('Y') + 1),
            'engine_capacity' => 'required|integer|min:1',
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
            $path = $request->file('photo')->store('vehicles', 'public');
            $data['photo'] = Storage::url($path);
        }

        $data['user_id'] = $request->user()->id;

        $vehicle = Vehicle::create($data);

        return response()->json([
            'message' => 'Vehicle added successfully.',
            'data' => $vehicle,
        ], 201);
    }

    public function show(Request $request, Vehicle $vehicle)
    {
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
            ->paginate($request->query('per_page', 10));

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

    function edit(Request $request, Vehicle $vehicle)
    {
        $validator = Validator::make($request->all(), [
            'vehicle_name' => 'required|string|max:255',
            'photo' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
            'fuel_type' => 'required|in:Bensin,Solar',
            'year' => 'required|integer|min:1900|max:' . (date('Y') + 1),
            'engine_capacity' => 'required|integer|min:1',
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
            $path = $request->file('photo')->store('vehicles', 'public');
            $data['photo'] = Storage::url($path);
        }
        
        $vehicle->update($data);

        return response()->json([
            'message' => 'Vehicle updated successfully.',
            'data' => $vehicle->fresh(),
        ]);    
    }

    public function delete($id)
    {
        $vehicle = Vehicle::findOrFail($id);
        $vehicle->delete();

        return response()->json([
            'message' => 'Vehicle updated successfully.'
        ]);    
    }
}
