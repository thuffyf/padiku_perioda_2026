<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Planting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class PlantingController extends Controller
{
    public function index()
    {
        $plantings = Planting::where('user_id', Auth::id())->with(['pestReports', 'recommendations', 'fertilizerSchedules'])->get();
        return response()->json($plantings);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'location_name' => 'required|string',
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
            'area_hectares' => 'required|numeric',
            'planting_date' => 'required|date',
            'rice_variety' => 'required|string',
            'expected_harvest_date' => 'nullable|date',
            'notes' => 'nullable|string',
            'district' => 'nullable|string',
            'village' => 'nullable|string',
        ]);

        $user = Auth::user();

        $plantingDate = \Carbon\Carbon::parse($validated['planting_date']);
        $district = $validated['district'] ?? ($user->district ?? 'Cikampek');

        // Aturan baru: Cek kuota berdasarkan luas Hektar (bukan jumlah petani)
        $totalHectares = Planting::whereHas('user', function($q) use ($district) {
                $q->where('district', $district);
            })
            ->whereBetween('planting_date', [
                $plantingDate->copy()->subDays(7), 
                $plantingDate->copy()->addDays(7)
            ])
            ->sum('area_hectares');

        // Note: Tidak ada lagi hard block (return 422) di sini.
        // Peringatan Soft Block ditangani di checkConflict() dan frontend.
        // Jika petani tetap memilih simpan (setelah peringatan), sistem mengizinkan.

        $planting = $user->plantings()->create([
            'location_name' => $validated['location_name'],
            'latitude' => $validated['latitude'],
            'longitude' => $validated['longitude'],
            'area_hectares' => $validated['area_hectares'],
            'planting_date' => $validated['planting_date'],
            'rice_variety' => $validated['rice_variety'],
            'expected_harvest_date' => $validated['expected_harvest_date'] ?? $plantingDate->copy()->addDays(90)->format('Y-m-d'),
            'status' => 'growing',
            'notes' => $validated['notes'] ?? null,
            'district' => $validated['district'] ?? null,
            'village' => $validated['village'] ?? null,
        ]);

        return response()->json($planting, 201);
    }

    public function checkConflict(Request $request)
    {
        $request->validate([
            'planting_date' => 'required|date'
        ]);

        $user = Auth::user();
        if (!$user) {
            return response()->json(['conflict' => false]);
        }

        $plantingDate = \Carbon\Carbon::parse($request->planting_date);
        $district = $user->district ?? 'Cikampek';

        // Aturan baru: Hitung total luas lahan (Hektar) di kecamatan tersebut
        $totalHectares = Planting::whereHas('user', function($q) use ($district) {
                $q->where('district', $district);
            })
            ->whereBetween('planting_date', [
                $plantingDate->copy()->subDays(7), 
                $plantingDate->copy()->addDays(7)
            ])
            ->sum('area_hectares');

        // Batas maksimal contoh: 50 hektar per minggu per kecamatan
        if ($totalHectares >= 50) {
            return response()->json([
                'conflict' => true,
                'message' => 'Kuota tanam desa/kec. ' . $district . ' penuh (oversupply = ' . $totalHectares . ' hektar minggu ini tercapai). Jika tetap tanam hari ini, harga panen berisiko anjlok. Saran: Tunda 1 minggu.',
                'recommendation_date' => $plantingDate->copy()->addDays(7)->format('Y-m-d')
            ]);
        }

        // Expected harvest date is 90 days from planting date
        $expectedHarvestDate = $plantingDate->copy()->addDays(90)->format('Y-m-d');

        return response()->json([
            'conflict' => false,
            'expected_harvest_date' => $expectedHarvestDate,
            'message' => '✅ Aman: Tidak ada konflik penanaman di Kec. ' . $district . ' pada minggu ini. Anda diperbolehkan menanam.'
        ]);
    }

    public function show(string $id)
    {
        $planting = Planting::where('user_id', Auth::id())->with(['pestReports', 'recommendations', 'fertilizerSchedules'])->findOrFail($id);
        return response()->json($planting);
    }

    public function update(Request $request, string $id)
    {
        $planting = Planting::where('user_id', Auth::id())->findOrFail($id);

        $validated = $request->validate([
            'location_name' => 'sometimes|string',
            'latitude' => 'sometimes|numeric',
            'longitude' => 'sometimes|numeric',
            'area_hectares' => 'sometimes|numeric',
            'planting_date' => 'sometimes|date',
            'rice_variety' => 'sometimes|string',
            'status' => 'sometimes|in:planned,growing,harvested',
            'expected_harvest_date' => 'nullable|date',
            'notes' => 'nullable|string',
        ]);

        $planting->update($validated);

        return response()->json($planting);
    }

    public function destroy(string $id)
    {
        $planting = Planting::where('user_id', Auth::id())->findOrFail($id);
        $planting->delete();

        return response()->json(['message' => 'Planting deleted successfully']);
    }
}
