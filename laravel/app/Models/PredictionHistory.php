<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PredictionHistory extends Model
{
    use HasFactory;

    protected $table = 'prediction_histories';

    protected $fillable = [
        'child_id',
        'usia_bulan',
        'tinggi_badan',
        'berat_badan',
        'hasil_prediksi',
        'probabilitas',
        'rekomendasi',
    ];

    protected $casts = [
        'tinggi_badan' => 'float',
        'berat_badan' => 'float',
        'probabilitas' => 'float',
    ];

    public function child()
    {
        return $this->belongsTo(Child::class);
    }
}
