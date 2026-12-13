<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Laravel-interne Tabellen für den Zwischenspeicher (Cache). Die Spalten gibt Laravel vor.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('zwischenspeicher', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->mediumText('value');
            $table->bigInteger('expiration')->index();
        });

        Schema::create('zwischenspeicher_sperren', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->string('owner');
            $table->bigInteger('expiration')->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('zwischenspeicher_sperren');
        Schema::dropIfExists('zwischenspeicher');
    }
};
