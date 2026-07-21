<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Child;

class DatabaseSeeder extends Seeder
{ 
    /**
     * Seed the application's database.
     */
    public function run()
    {
        User::create([
            'name' => 'Zalfa',
            'email' => 'zalfa@gmail.com',
            'password' => bcrypt('12345678'),
        ]);

        Child::create([
            'user_id' => '1',
            'nama_anak' => 'akmal',
            'jenis_kelamin' => 'L',
            'tanggal_lahir' => '2020-01-01',
        ]);

    }
}
