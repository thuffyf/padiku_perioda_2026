<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('farmer_group')->nullable()->after('farmer_type');
        });

        Schema::table('plantings', function (Blueprint $table) {
            $table->string('fertilizer_status')->default('Normal')->after('status');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('farmer_group');
        });

        Schema::table('plantings', function (Blueprint $table) {
            $table->dropColumn('fertilizer_status');
        });
    }
};
