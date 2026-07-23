<?php

namespace App\Http\Controllers\Api;

use Carbon\Carbon;
use App\Models\Child;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use App\Models\PredictionHistory;
use App\Http\Controllers\Controller;
use App\Http\Requests\PredictRequest;

class PredictionController extends Controller
{
    /**
     * Menjalankan prediksi stunting via FastAPI ML Service.
     * POST /api/predict
     *
     * Request:
     *   child_id     : integer (required)
     *   tinggi_badan : numeric, cm (required)
     *   berat_badan  : numeric, kg (required)
     *
     * Alur:
     *   1. Ambil data anak, hitung usia dalam bulan
     *   2. Kirim request HTTP ke FastAPI
     *   3. Terima hasil prediksi
     *   4. Simpan ke prediction_histories
     *   5. Kembalikan response ke Flutter
     */
    public function predict(PredictRequest $request)
    {
        $child = Child::find($request->child_id);

        // Pastikan anak milik user yang login
        if ($child->user_id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses tidak diizinkan.',
            ], 403);
        }

        // Hitung usia dalam bulan berdasarkan tanggal lahir
        $usiaBulan = (int) Carbon::parse($child->tanggal_lahir)->diffInMonths(now());

        // Validasi usia: hanya anak 0-60 bulan yang bisa dideteksi
        if ($usiaBulan > 60) {
            return response()->json([
                'success' => false,
                'message' => 'Deteksi stunting hanya tersedia untuk anak usia 0-60 bulan (0-5 tahun). Usia anak saat ini: ' . $usiaBulan . ' bulan.',
            ], 422);
        }

        // Encode jenis kelamin: L = 0, P = 1
        $gender = $child->jenis_kelamin === 'L' ? 0 : 1;

        // Kirim request ke FastAPI ML Service
        $mlServiceUrl = rtrim(env('ML_SERVICE_URL', 'http://127.0.0.1:8001'), '/');

        try {
            $mlResponse = Http::timeout(30)->post("{$mlServiceUrl}/predict", [
                'umur'          => $usiaBulan,
                'jenis_kelamin' => $gender,
                'tinggi_badan'  => (float) $request->tinggi_badan,
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'ML Service tidak dapat dihubungi. Pastikan FastAPI sudah berjalan.',
                'error'   => $e->getMessage(),
            ], 503);
        }

        if (!$mlResponse->successful()) {
            return response()->json([
                'success' => false,
                'message' => 'ML Service mengembalikan error.',
                'error'   => $mlResponse->body(),
            ], 502);
        }

        $result = $mlResponse->json();

        if (empty($result['success']) || !$result['success']) {
            return response()->json([
                'success' => false,
                'message' => 'Prediksi gagal: ' . ($result['message'] ?? 'Unknown error'),
            ], 500);
        }

        $status = strtolower($result['status']);

        // Map hasil prediksi ke probabilitas & rekomendasi
        [$probabilitas, $rekomendasi] = $this->getRekomendasi($status);

        // Simpan ke tabel prediction_histories
        $history = PredictionHistory::create([
            'child_id'      => $child->id,
            'usia_bulan'    => $usiaBulan,
            'tinggi_badan'  => $request->tinggi_badan,
            'berat_badan'   => $request->berat_badan,
            'hasil_prediksi' => $status,
            'probabilitas'  => $probabilitas,
            'rekomendasi'   => $rekomendasi,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Prediksi berhasil.',
            'data'    => [
                'history_id'     => $history->id,
                'nama_anak'      => $child->nama_anak,
                'jenis_kelamin'  => $child->jenis_kelamin,
                'usia_bulan'     => $usiaBulan,
                'tinggi_badan'   => $request->tinggi_badan,
                'berat_badan'    => $request->berat_badan,
                'hasil_prediksi' => $status,
                'probabilitas'   => $probabilitas,
                'rekomendasi'    => $rekomendasi,
            ],
        ]);
    }

    /**
     * Mengembalikan probabilitas dan rekomendasi berdasarkan hasil prediksi ML.
     */
    private function getRekomendasi(string $status): array
    {
        return match ($status) {
            'normal'           => [15.0, 'Pertahankan pola makan sehat dan pemantauan rutin.'],
            'stunted'          => [75.0, 'Perbanyak konsumsi protein hewani dan konsultasi ke Posyandu.'],
            'severely stunted' => [95.0, 'Segera konsultasikan ke dokter spesialis anak atau ahli gizi.'],
            'tinggi'           => [5.0,  'Pertumbuhan anak berada di atas rata-rata usianya.'],
            default            => [50.0, 'Lakukan pemeriksaan lanjutan ke tenaga kesehatan terdekat.'],
        };
    }
}
