<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\User;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Create admin user for Dinas Pertanian
        User::create([
            'name' => 'Admin PADIKU',
            'phone' => '081234567890',
            'password' => bcrypt('adminpadiku'),
            'user_type' => 'dinas_pertanian',
            'address' => 'Kantor Dinas Pertanian Kabupaten Karawang',
            'district' => 'Karawang',
            'status' => 'approved',
            'email' => 'admin@padiku.test',
        ]);

        // Create Ketua Kelompok Tani user
        User::create([
            'name' => 'Pak Kades (Ketua Tani)',
            'phone' => '08111222333',
            'password' => bcrypt('ketua123'),
            'user_type' => 'kelompok_tani',
            'village' => 'Cikampek Pusaka',
            'status' => 'approved',
            'nik' => '3215011234567890',
            'email' => 'ketua@padiku.test',
        ]);

        // Create test farmer users based on requested data
        User::create([
            'name' => 'Petani Tester',
            'phone' => '081234567893',
            'password' => bcrypt('123456'),
            'user_type' => 'petani',
            'village' => 'Cikampek Pusaka',
            'status' => 'approved',
            'nik' => '1234567890123456',
            'email' => 'tester@padiku.test',
        ]);

        User::create([
            'name' => 'Budi Santoso',
            'email' => 'budi.cikampek@padiku.test',
            'password' => bcrypt('petani123'),
            'user_type' => 'petani',
            'phone' => '081234567891',
            'address' => 'Cikampek Pusaka',
            'district' => 'Cikampek',
        ]);

        User::create([
            'name' => 'Siti Rahayu',
            'email' => 'siti.cikampek@padiku.test',
            'password' => bcrypt('petani123'),
            'user_type' => 'petani',
            'phone' => '081234567892',
            'address' => 'Cikampek Pusaka',
            'district' => 'Cikampek',
        ]);

        User::create([
            'name' => 'Ahmad Fauzi',
            'phone' => '081234567893',
            'password' => bcrypt('petani123'),
            'user_type' => 'petani',
            'village' => 'Cikampek Pusaka',
            'status' => 'pending',
            'nik' => '3215011234567891',
            'email' => 'ahmad@padiku.test',
        ]);

        // Seed Pest Treatments (Master Data for Kalkulator Obat)
        $pestTreatments = [
            ['pest_type' => 'Wereng Coklat', 'pesticide_name' => 'Buprofezin 100 WP', 'dosage_per_hectare' => 2.0, 'unit' => 'Kg'],
            ['pest_type' => 'Ulat Grayak', 'pesticide_name' => 'Sipermetrin 50 EC', 'dosage_per_hectare' => 1.5, 'unit' => 'Liter'],
            ['pest_type' => 'Walang Sangit', 'pesticide_name' => 'Fipronil 50 SC', 'dosage_per_hectare' => 1.0, 'unit' => 'Liter'],
            ['pest_type' => 'Blas (Jamur)', 'pesticide_name' => 'Trisiklazol 75 WP', 'dosage_per_hectare' => 0.5, 'unit' => 'Kg'],
            ['pest_type' => 'Tikus', 'pesticide_name' => 'Kumatetralil', 'dosage_per_hectare' => 3.0, 'unit' => 'Kg'],
        ];

        foreach ($pestTreatments as $treatment) {
            \Illuminate\Support\Facades\DB::table('pest_treatments')->insert(array_merge($treatment, [
                'created_at' => now(),
                'updated_at' => now(),
            ]));
        }
    }
}
