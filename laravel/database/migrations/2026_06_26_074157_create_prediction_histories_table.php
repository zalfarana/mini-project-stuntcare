<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('prediction_histories', function (Blueprint $table) {
            $table->id();

            $table->foreignId('child_id')
                ->constrained('children')
                ->onDelete('cascade');

            $table->integer('usia_bulan');

            $table->decimal('tinggi_badan', 5, 2);
            $table->decimal('berat_badan', 5, 2);

            // Menggunakan string agar fleksibel sesuai output FastAPI:
            // 'normal', 'stunted', 'severely stunted', 'tinggi'
            $table->string('hasil_prediksi');

            $table->decimal('probabilitas', 5, 2)->nullable();

            $table->text('rekomendasi')->nullable();

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('prediction_histories');
    }
};