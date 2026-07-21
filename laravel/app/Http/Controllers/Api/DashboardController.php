<?php

namespace App\Http\Controllers\Api;

use Illuminate\Http\Request;
use App\Http\Controllers\Controller;

class DashboardController extends Controller
{
    /**
     * Mengembalikan data ringkasan dashboard untuk user yang login.
     *
     * Response:
     * - data user (id, name, email, photo_url)
     * - jumlah_anak: total anak terdaftar
     * - anak_terakhir: data anak yang paling baru ditambahkan
     * - deteksi_terakhir: hasil prediksi paling baru dari semua anak user
     */
    public function index(Request $request)
    {
        $user = $request->user();

        // Ambil semua anak milik user ini
        $children = $user->children()->latest()->get();

        $jumlahAnak   = $children->count();
        $anakTerakhir = $children->first(); // anak paling baru ditambahkan

        // Ambil prediksi terakhir dari semua anak milik user
        $deteksiTerakhir = null;

        if ($jumlahAnak > 0) {
            $childIds = $children->pluck('id');

            $deteksiTerakhir = \App\Models\PredictionHistory::whereIn('child_id', $childIds)
                ->with('child:id,nama_anak,foto_anak')
                ->latest()
                ->first();
        }

        return response()->json([
            'success' => true,
            'data'    => [
                'user' => [
                    'id'        => $user->id,
                    'name'      => $user->name,
                    'email'     => $user->email,
                    'photo_url' => $user->photo_url,
                ],
                'jumlah_anak'     => $jumlahAnak,
                'anak_terakhir'   => $anakTerakhir,
                'deteksi_terakhir' => $deteksiTerakhir,
            ],
        ]);
    }
}
