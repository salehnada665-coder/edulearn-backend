<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

use App\Http\Controllers\CourseController;
Route::apiResource('courses', CourseController::class);
Route::post("/register",[\App\Http\Controllers\AuthController::class,"register"]);
Route::post("/login",[\App\Http\Controllers\AuthController::class,"login"]);
