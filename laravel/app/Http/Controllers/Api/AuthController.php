<?php

namespace App\Http\Controllers\Api;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use App\Http\Controllers\Controller;
use App\Http\Requests\RegisterRequest;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\GoogleLoginRequest;

class AuthController extends Controller
{
    /** Helper: format user response */
    private function userResponse(User $user): array
    {
        return [
            'id'        => $user->id,
            'name'      => $user->name,
            'email'     => $user->email,
            'photo_url' => $user->photo_url,
            'role'      => $user->role,
            'is_active' => $user->is_active,
        ];
    }

    /**
     * Register menggunakan email & password.
     * Akun baru langsung nonaktif — harus diaktifkan admin dulu.
     */
    public function register(RegisterRequest $request)
    {
        $user = User::create([
            'name'      => $request->name,
            'email'     => $request->email,
            'password'  => Hash::make($request->password),
            'role'      => 'user',
            'is_active' => false,   // ← nonaktif by default
        ]);

        // Tidak buat token — user belum bisa login sampai diaktifkan admin
        return response()->json([
            'success' => true,
            'pending' => true,
            'message' => 'Registrasi berhasil! Akun Anda sedang menunggu aktivasi oleh administrator. Anda akan dapat login setelah akun diaktifkan.',
            'data'    => [
                'user' => [
                    'id'        => $user->id,
                    'name'      => $user->name,
                    'email'     => $user->email,
                    'is_active' => $user->is_active,
                ],
            ],
        ], 201);
    }

    /**
     * Login menggunakan email & password.
     */
    public function login(LoginRequest $request)
    {
        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Email atau password salah.'],
            ]);
        }

        // Cek apakah akun aktif
        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'pending' => true,
                'message' => 'Akun Anda sedang menunggu aktivasi oleh administrator. Silakan hubungi admin atau tunggu hingga akun diaktifkan sebelum Anda dapat masuk.',
            ], 403);
        }

        $user->tokens()->delete();
        $token = $user->createToken('stuntcare-token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'data'    => [
                'token' => $token,
                'user'  => $this->userResponse($user),
            ],
        ]);
    }

    /**
     * Login menggunakan Google Sign-In.
     */
    public function googleLogin(GoogleLoginRequest $request)
    {
        $user = User::where('google_id', $request->google_id)
            ->orWhere('email', $request->email)
            ->first();

        if ($user) {
            $user->update([
                'google_id' => $request->google_id,
                'name'      => $request->name,
                'photo_url' => $request->photo_url,
            ]);
        } else {
            $user = User::create([
                'name'      => $request->name,
                'email'     => $request->email,
                'google_id' => $request->google_id,
                'photo_url' => $request->photo_url,
                'password'  => null,
                'role'      => 'user',
                'is_active' => false, // ← Nonaktif by default saat register via Google
            ]);
        }

        // Cek jika akun belum/tidak aktif
        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'pending' => true,
                'message' => 'Akun Anda sedang menunggu aktivasi oleh administrator. Silakan hubungi admin atau tunggu hingga akun diaktifkan sebelum Anda dapat masuk.',
            ], 403);
        }

        $user->tokens()->delete();
        $token = $user->createToken('stuntcare-google-token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login Google berhasil.',
            'data'    => [
                'token' => $token,
                'user'  => $this->userResponse($user),
            ],
        ]);
    }

    /**
     * Mendapatkan data profil user yang sedang login.
     */
    public function profile(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'success' => true,
            'data'    => $this->userResponse($user),
        ]);
    }
}
