<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class PredictRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'child_id'    => 'required|integer|exists:children,id',
            'tinggi_badan' => 'required|numeric|min:30|max:200',
            'berat_badan'  => 'required|numeric|min:1|max:100',
        ];
    }

    public function messages(): array
    {
        return [
            'child_id.required'     => 'Data anak wajib dipilih.',
            'child_id.exists'       => 'Data anak tidak ditemukan.',
            'tinggi_badan.required' => 'Tinggi badan wajib diisi.',
            'tinggi_badan.numeric'  => 'Tinggi badan harus berupa angka.',
            'tinggi_badan.min'      => 'Tinggi badan minimal 30 cm.',
            'tinggi_badan.max'      => 'Tinggi badan maksimal 200 cm.',
            'berat_badan.required'  => 'Berat badan wajib diisi.',
            'berat_badan.numeric'   => 'Berat badan harus berupa angka.',
            'berat_badan.min'       => 'Berat badan minimal 1 kg.',
            'berat_badan.max'       => 'Berat badan maksimal 100 kg.',
        ];
    }
}
