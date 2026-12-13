<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Das Ja/Nein-Feld „bruedergemeinde“ entfällt. Eine Einteilung der Gemeinden kann später
 * über einen Katalog (z. B. „Art der Gemeinde“) ergänzt werden.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('gemeinden', function (Blueprint $table) {
            $table->dropColumn('bruedergemeinde');
        });
    }

    public function down(): void
    {
        Schema::table('gemeinden', function (Blueprint $table) {
            $table->boolean('bruedergemeinde')->default(false)->after('erwachsenenverband_id');
        });
    }
};
