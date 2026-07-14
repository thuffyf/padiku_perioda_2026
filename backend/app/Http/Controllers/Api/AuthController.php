<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'phone' => 'required|string',
            'password' => 'required',
        ]);

        if (Auth::attempt($request->only('phone', 'password'))) {
            $user = Auth::user();

            if ($user->status === 'pending') {
                Auth::logout();
                return response()->json([
                    'success' => false,
                    'message' => 'Akun Anda sedang dalam proses verifikasi berkas oleh admin.'
                ], 403);
            }

            if ($user->status === 'rejected') {
                Auth::logout();
                return response()->json([
                    'success' => false,
                    'message' => 'Pendaftaran akun Anda ditolak oleh admin. Silakan daftarkan ulang berkas Anda.'
                ], 403);
            }

            $token = $user->createToken('mobile-app')->plainTextToken;

            // Fetch statistics
            $totalLaporan = \App\Models\PestReport::where('user_id', $user->id)->count();
            $lahanAktif = \App\Models\Planting::where('user_id', $user->id)
                ->where('status', '!=', 'harvested')
                ->sum('area_hectares');

            return response()->json([
                'success' => true,
                'message' => 'Login successful',
                'data' => [
                    'user' => $user,
                    'token' => $token,
                    'stats' => [
                        'total_laporan' => $totalLaporan,
                        'lahan_aktif' => (float) $lahanAktif,
                    ]
                ]
            ], 200);
        }

        return response()->json([
            'success' => false,
            'message' => 'Nomor HP atau kata sandi salah'
        ], 401);
    }

    public function getFarmerGroups()
    {
        $groups = \App\Models\User::where('user_type', 'kelompok_tani')
                    ->where('status', '!=', 'rejected')
                    ->select('id', 'name', 'village')
                    ->get();
                    
        return response()->json([
            'success' => true,
            'data' => $groups
        ]);
    }

    public function register(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'nik' => 'required|string|size:16|unique:users,nik',
            'phone' => 'required|string|max:20|unique:users,phone',
            'village' => 'required|string|max:100',
            'password' => 'required|string|min:6',
            'farmer_type' => 'nullable|in:pemilik,penggarap',
            'profile_photo' => 'nullable|image|mimes:jpeg,png,jpg|max:5120',
            'user_type' => 'required|in:petani,kelompok_tani',
            'farmer_group' => 'nullable|string|max:255',
            'ktp_photo' => 'nullable|image|mimes:jpeg,png,jpg|max:5120',
        ]);

        $photoPath = null;
        if ($request->hasFile('profile_photo')) {
            $photoPath = $request->file('profile_photo')->store('profile_photos', 'public');
        }

        $ktpPath = null;
        if ($request->hasFile('ktp_photo')) {
            $ktpPath = $request->file('ktp_photo')->store('ktp_photos', 'public');
        }

        $user = \App\Models\User::create([
            'name' => $request->name,
            'nik' => $request->nik,
            'phone' => $request->phone,
            'village' => $request->village,
            'password' => \Illuminate\Support\Facades\Hash::make($request->password),
            'user_type' => $request->user_type,
            'farmer_type' => $request->farmer_type ?? 'pemilik',
            'farmer_group' => $request->farmer_group,
            'profile_photo_path' => $photoPath,
            'document_path' => $ktpPath,
            'status' => 'pending', // strict approval
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pendaftaran berhasil. Akun Anda menunggu persetujuan admin.',
            'data' => [
                'user' => $user
            ]
        ], 201);
    }

    public function updatePassword(Request $request)
    {
        $request->validate([
            'new_password' => 'required|string|min:8',
        ]);

        $user = $request->user();
        $user->password = \Illuminate\Support\Facades\Hash::make($request->new_password);
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Kata sandi berhasil diperbarui.'
        ]);
    }

    public function updatePhoto(Request $request)
    {
        $request->validate([
            'profile_photo' => 'required|image|mimes:jpeg,png,jpg|max:5120',
        ]);

        $user = $request->user();
        
        if ($request->hasFile('profile_photo')) {
            // Delete old photo if exists
            if ($user->profile_photo_path) {
                \Illuminate\Support\Facades\Storage::disk('public')->delete($user->profile_photo_path);
            }
            
            $photoPath = $request->file('profile_photo')->store('profile_photos', 'public');
            $user->profile_photo_path = $photoPath;
            $user->save();
            
            return response()->json([
                'success' => true,
                'message' => 'Foto profil berhasil diperbarui.',
                'photo_path' => $photoPath
            ]);
        }
        
        return response()->json([
            'success' => false,
            'message' => 'Gagal memperbarui foto profil.'
        ], 400);
    }
}
