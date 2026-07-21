<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ChildController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\PredictionController;
use App\Http\Controllers\Api\PredictionHistoryController;
use App\Http\Controllers\Api\AdminController;

/*
|--------------------------------------------------------------------------
| Public Routes (tidak memerlukan autentikasi)
|--------------------------------------------------------------------------
*/
Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login',    [AuthController::class, 'login']);
    Route::post('/google',   [AuthController::class, 'googleLogin']);
});

/*
|--------------------------------------------------------------------------
| Protected Routes (memerlukan Bearer Token Sanctum)
|--------------------------------------------------------------------------
*/
Route::middleware('auth:sanctum')->group(function () {

    // --- Profile & Dashboard ---
    Route::get('/profile',   [AuthController::class, 'profile']);
    Route::get('/dashboard', [DashboardController::class, 'index']);

    // --- Children (CRUD) ---
    Route::apiResource('children', ChildController::class);
    Route::post('/children/{id}/photo', [ChildController::class, 'uploadPhoto']);
    // Method spoofing untuk Flutter Web (browser tidak support PUT/DELETE via Dio langsung)
    Route::post('/children/{id}/update', [ChildController::class, 'update']);
    Route::post('/children/{id}/delete', [ChildController::class, 'destroy']);

    // --- Prediction ---
    Route::post('/predict', [PredictionController::class, 'predict']);

    // --- History ---
    Route::get('/histories',                     [PredictionHistoryController::class, 'index']);
    Route::get('/histories/{id}',                [PredictionHistoryController::class, 'show']);
    Route::delete('/histories/{id}',             [PredictionHistoryController::class, 'destroy']);
    Route::post('/histories/{id}/delete',        [PredictionHistoryController::class, 'destroy']);
    Route::get('/children/{id}/histories',       [PredictionHistoryController::class, 'historyByChild']);

    // ─────────────────────────────────────────────────────────────
    // Admin Routes (memerlukan role = 'admin')
    // ─────────────────────────────────────────────────────────────
    Route::prefix('admin')->middleware('admin')->group(function () {
        Route::get('/stats',                        [AdminController::class, 'stats']);
        Route::get('/users',                        [AdminController::class, 'index']);
        Route::get('/users/{id}',                   [AdminController::class, 'show']);
        Route::post('/users/{id}/update',           [AdminController::class, 'update']);
        Route::post('/users/{id}/toggle',           [AdminController::class, 'toggleActive']);
        Route::delete('/users/{id}',                [AdminController::class, 'destroy']);
    });
});
