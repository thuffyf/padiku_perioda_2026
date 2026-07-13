<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // 1. Modify users table email to be nullable
        // We use raw SQL for email to avoid requiring doctrine/dbal if it's not installed
        if (DB::getDriverName() !== 'sqlite') {
            DB::statement('ALTER TABLE users MODIFY email VARCHAR(255) NULL;');
        }

        // 2. Add photo_path to pest_reports
        if (!Schema::hasColumn('pest_reports', 'photo_path')) {
            Schema::table('pest_reports', function (Blueprint $table) {
                $table->string('photo_path')->nullable()->after('description');
            });
        }

        // 3. Create pest_treatments table (Master Data for Auto-Recommendation)
        if (!Schema::hasTable('pest_treatments')) {
            Schema::create('pest_treatments', function (Blueprint $table) {
                $table->id();
                $table->string('pest_type');
                $table->string('pesticide_name');
                $table->decimal('dosage_per_hectare', 8, 2);
                $table->string('unit')->default('Liter'); // e.g., Liter, Kg
                $table->timestamps();
            });
        }

        // 4. Create pesticide_distributions table (Replacement for fertilizer_schedules)
        if (!Schema::hasTable('pesticide_distributions')) {
            Schema::create('pesticide_distributions', function (Blueprint $table) {
                $table->id();
                $table->foreignId('distributed_by')->constrained('users')->onDelete('cascade'); // Admin or Ketua Kelompok
                $table->string('village');
                $table->string('pest_type');
                $table->string('pesticide_name');
                $table->decimal('total_area_hectares', 8, 2);
                $table->decimal('amount_distributed', 8, 2);
                $table->string('unit')->default('Liter');
                $table->date('distribution_date');
                $table->text('notes')->nullable();
                $table->timestamps();
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('pesticide_distributions');
        Schema::dropIfExists('pest_treatments');
        
        if (Schema::hasColumn('pest_reports', 'photo_path')) {
            Schema::table('pest_reports', function (Blueprint $table) {
                $table->dropColumn('photo_path');
            });
        }

        if (DB::getDriverName() !== 'sqlite') {
            DB::statement('ALTER TABLE users MODIFY email VARCHAR(255) NOT NULL;');
        }
    }
};
