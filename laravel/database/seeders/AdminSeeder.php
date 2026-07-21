<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        // Buat admin jika belum ada
        User::firstOrCreate(
            ['email' => 'admin@stuntcare.com'],
            [
                'name'      => 'Administrator',
                'password'  => Hash::make('admin123'),
                'role'      => 'admin',
                'is_active' => true,
            ]
        );

        $this->command->info('Admin account created: admin@stuntcare.com / admin123');
    }
}
