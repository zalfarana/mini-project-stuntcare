<?php

namespace App\Http\Controllers\Api;

use App\Models\Child;
use App\Models\PredictionHistory;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class PredictionHistoryController extends Controller
{
    /**
     * Menampilkan semua riwayat prediksi milik user yang login (urut terbaru).
     * GET /api/histories
     */
    public function index(Request $request)
    {
        $childIds = $request->user()->children()->pluck('id');

        $histories = PredictionHistory::with('child:id,nama_anak,foto_anak,jenis_kelamin')
            ->whereIn('child_id', $childIds)
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $histories,
        ]);
    }

    /**
     * Menampilkan detail satu riwayat prediksi.
     * GET /api/histories/{id}
     */
    public function show(Request $request, string $id)
    {
        $history = PredictionHistory::with('child:id,nama_anak,foto_anak,jenis_kelamin,tanggal_lahir')
            ->find($id);

        if (!$history) {
            return response()->json([
                'success' => false,
                'message' => 'Riwayat tidak ditemukan.',
            ], 404);
        }

        // Pastikan riwayat milik anak dari user yang login
        $childIds = $request->user()->children()->pluck('id');

        if (!$childIds->contains($history->child_id)) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data'    => $history,
        ]);
    }

    /**
     * Menghapus satu riwayat prediksi.
     * DELETE /api/histories/{id}
     */
    public function destroy(Request $request, string $id)
    {
        $history = PredictionHistory::find($id);

        if (!$history) {
            return response()->json([
                'success' => false,
                'message' => 'Riwayat tidak ditemukan.',
            ], 404);
        }

        // Pastikan riwayat milik anak dari user yang login
        $childIds = $request->user()->children()->pluck('id');

        if (!$childIds->contains($history->child_id)) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        $history->delete();

        return response()->json([
            'success' => true,
            'message' => 'Riwayat prediksi berhasil dihapus.',
        ]);
    }

    /**
     * Menampilkan semua riwayat prediksi untuk satu anak tertentu (urut terbaru).
     * GET /api/children/{id}/histories
     */
    public function historyByChild(Request $request, string $id)
    {
        $child = Child::find($id);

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

        $histories = PredictionHistory::where('child_id', $id)
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $histories,
        ]);
    }
}