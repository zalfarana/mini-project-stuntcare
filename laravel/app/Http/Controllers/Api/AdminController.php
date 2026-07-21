<?php

namespace App\Http\Controllers\Api;

use App\Models\User;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;

class AdminController extends Controller
{
    /** Helper: format user data */
    private function formatUser(User $user): array
    {
        return [
            'id'         => $user->id,
            'name'       => $user->name,
            'email'      => $user->email,
            'photo_url'  => $user->photo_url,
            'role'       => $user->role,
            'is_active'  => $user->is_active,
            'google_id'  => $user->google_id,
            'created_at' => $user->created_at,
            'jumlah_anak'        => $user->children()->count(),
            'jumlah_prediksi'    => $user->children()
                                         ->withCount('predictionHistories')
                                         ->get()
                                         ->sum('prediction_histories_count'),
        ];
    }

    /**
     * GET /api/admin/users
     * Lihat semua data user (kecuali diri sendiri sebagai admin)
     */
    public function index(Request $request)
    {
        $search = $request->query('search');

        $users = User::when($search, function ($q) use ($search) {
                $q->where('name', 'like', "%$search%")
                  ->orWhere('email', 'like', "%$search%");
            })
            ->orderBy('created_at', 'desc')
            ->get()
            ->map(fn($u) => $this->formatUser($u));

        return response()->json([
            'success' => true,
            'data'    => $users,
            'total'   => $users->count(),
        ]);
    }

    /**
     * GET /api/admin/users/{id}
     * Lihat detail user
     */
    public function show(string $id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $this->formatUser($user),
        ]);
    }

    /**
     * POST /api/admin/users/{id}/update
     * Edit nama & email user
     */
    public function update(Request $request, string $id)
    {
        $request->validate([
            'name'  => 'sometimes|string|max:255',
            'email' => 'sometimes|email|unique:users,email,' . $id,
        ], [
            'email.unique' => 'Email sudah digunakan oleh user lain.',
        ]);

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan.',
            ], 404);
        }

        $user->update($request->only(['name', 'email']));

        return response()->json([
            'success' => true,
            'message' => 'Data user berhasil diperbarui.',
            'data'    => $this->formatUser($user->fresh()),
        ]);
    }

    /**
     * POST /api/admin/users/{id}/toggle
     * Aktifkan / nonaktifkan user
     */
    public function toggleActive(Request $request, string $id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan.',
            ], 404);
        }

        // Admin tidak bisa menonaktifkan dirinya sendiri
        if ($user->id === $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak dapat mengubah status akun Anda sendiri.',
            ], 422);
        }

        $user->is_active = !$user->is_active;
        $user->save();

        // Jika dinonaktifkan, hapus semua token (paksa logout)
        if (!$user->is_active) {
            $user->tokens()->delete();
        }

        return response()->json([
            'success' => true,
            'message' => $user->is_active
                ? "Akun {$user->name} berhasil diaktifkan."
                : "Akun {$user->name} berhasil dinonaktifkan.",
            'data'    => $this->formatUser($user),
        ]);
    }

    /**
     * DELETE /api/admin/users/{id}
     * Hapus user beserta semua datanya
     */
    public function destroy(Request $request, string $id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan.',
            ], 404);
        }

        // Admin tidak bisa menghapus dirinya sendiri
        if ($user->id === $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'Anda tidak dapat menghapus akun Anda sendiri.',
            ], 422);
        }

        // Hapus semua token user
        $user->tokens()->delete();

        // Hapus user (cascade hapus children & prediction_histories via DB)
        $user->delete();

        return response()->json([
            'success' => true,
            'message' => "Akun {$user->name} berhasil dihapus.",
        ]);
    }

    /**
     * GET /api/admin/stats
     * Statistik ringkasan untuk dashboard admin
     */
    public function stats()
    {
        $totalUsers    = User::where('role', 'user')->count();
        $activeUsers   = User::where('role', 'user')->where('is_active', true)->count();
        $inactiveUsers = $totalUsers - $activeUsers;

        $totalChildren   = \App\Models\Child::count();
        $totalPredictions = \App\Models\PredictionHistory::count();

        return response()->json([
            'success' => true,
            'data'    => [
                'total_users'      => $totalUsers,
                'active_users'     => $activeUsers,
                'inactive_users'   => $inactiveUsers,
                'total_children'   => $totalChildren,
                'total_predictions'=> $totalPredictions,
            ],
        ]);
    }
}
