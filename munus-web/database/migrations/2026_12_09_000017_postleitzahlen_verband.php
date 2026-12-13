<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Zuordnung einer Gemeinde zu einem Verband (Munus 1: Zentraldateien.PLZVorwahl.VER_ID), für die
 * Freizeitstatistik nach Verband (Liste 82).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('postleitzahlen', function (Blueprint $table) {
            $table->foreignId('verband_id')->nullable()->after('strasse')->comment('Munus 1: PLZ_VER_ID bzw. VER_ID')
                ->constrained('verbaende')->nullOnDelete();
            $table->index('kommune_schluessel');
        });
    }

    public function down(): void
    {
        Schema::table('postleitzahlen', function (Blueprint $table) {
            $table->dropIndex(['kommune_schluessel']);
            $table->dropConstrainedForeignId('verband_id');
        });
    }
};
