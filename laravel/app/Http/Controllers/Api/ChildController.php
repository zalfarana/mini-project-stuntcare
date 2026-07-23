<?php

namespace App\Http\Controllers\Api;

use Carbon\Carbon;
use App\Models\Child;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use App\Http\Controllers\Controller;
use App\Http\Requests\StoreChildRequest;

class ChildController extends Controller
{
    /**
     * Menampilkan daftar semua anak milik user yang login.
     * GET /api/children
     */
    public function index(Request $request)
    {
        $children = $request->user()
            ->children()
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $children,
        ]);
    }

    /**
     * Menyimpan data anak baru.
     * POST /api/children
     */
    public function store(StoreChildRequest $request)
    {
        $data            = $request->validated();
        $data['user_id'] = $request->user()->id;

        // Validasi usia: hanya anak 0-60 bulan yang boleh didaftarkan
        $usiaBulan = (int) Carbon::parse($data['tanggal_lahir'])->diffInMonths(now());
        if ($usiaBulan > 60) {
            return response()->json([
                'success' => false,
                'message' => 'Hanya anak berusia 0-60 bulan (0-5 tahun) yang dapat didaftarkan. Usia berdasarkan tanggal lahir: ' . $usiaBulan . ' bulan.',
            ], 422);
        }

        $child = Child::create($data);

        return response()->json([
            'success' => true,
            'message' => 'Data anak berhasil ditambahkan.',
            'data'    => $child,
        ], 201);
    }

    /**
     * Menampilkan detail anak beserta riwayat prediksinya.
     * GET /api/children/{id}
     */
    public function show(Request $request, string $id)
    {
        $child = Child::with(['predictionHistories' => function ($q) {
            $q->latest();
        }])->find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan.',
            ], 404);
        }

        // Pastikan anak milik user yang login
        if ($child->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data'    => $child,
        ]);
    }

    /**
     * Memperbarui data anak.
     * PUT  /api/children/{id}          ← apiResource (native mobile)
     * POST /api/children/{id}/update   ← method spoofing (Flutter Web)
     */
    public function update(Request $request, string $id)
    {
        $request->validate([
            'nama_anak'     => 'sometimes|string|max:255',
            'jenis_kelamin' => 'sometimes|in:L,P',
            'tanggal_lahir' => 'sometimes|date|before_or_equal:today',
        ]);

        // Validasi usia jika tanggal lahir diubah
        if ($request->has('tanggal_lahir')) {
            $usiaBulan = (int) Carbon::parse($request->tanggal_lahir)->diffInMonths(now());
            if ($usiaBulan > 60) {
                return response()->json([
                    'success' => false,
                    'message' => 'Hanya anak berusia 0-60 bulan (0-5 tahun) yang dapat didaftarkan. Usia berdasarkan tanggal lahir: ' . $usiaBulan . ' bulan.',
                ], 422);
            }
        }

        $child = Child::find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan.',
            ], 404);
        }

        if ($child->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        $data = $request->only(['nama_anak', 'jenis_kelamin', 'tanggal_lahir']);
        $child->update($data);

        return response()->json([
            'success' => true,
            'message' => 'Data anak berhasil diperbarui.',
            'data'    => $child->fresh(),
        ]);
    }

    /**
     * Menghapus data anak beserta semua riwayat prediksinya.
     * DELETE /api/children/{id}
     */
    public function destroy(Request $request, string $id)
    {
        $child = Child::find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan.',
            ], 404);
        }

        if ($child->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        // Hapus foto dari storage jika ada
        if ($child->foto_anak && Storage::disk('public')->exists($child->foto_anak)) {
            Storage::disk('public')->delete($child->foto_anak);
        }

        $child->delete(); // Cascade otomatis hapus prediction_histories

        return response()->json([
            'success' => true,
            'message' => 'Data anak berhasil dihapus.',
        ]);
    }

    /**
     * Upload atau ganti foto anak.
     * POST /api/children/{id}/photo
     * Content-Type: multipart/form-data
     * Field: foto (file image)
     */
    public function uploadPhoto(Request $request, string $id)
    {
        $request->validate([
            'foto' => 'required|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        $child = Child::find($id);

        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Data anak tidak ditemukan.',
            ], 404);
        }

        if ($child->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        // Hapus foto lama jika ada
        if ($child->foto_anak && Storage::disk('public')->exists($child->foto_anak)) {
            Storage::disk('public')->delete($child->foto_anak);
        }

        // Simpan foto baru ke storage/app/public/children/
        $path = $request->file('foto')->store('children', 'public');

        $child->update(['foto_anak' => $path]);

        return response()->json([
            'success'   => true,
            'message'   => 'Foto anak berhasil diupload.',
            'foto_url'  => asset('storage/' . $path),
            'foto_path' => $path,
        ]);
    }
}