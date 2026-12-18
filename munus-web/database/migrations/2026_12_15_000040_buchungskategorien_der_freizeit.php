<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Buchungskategorien der Freizeit (Munus 1: BUK_ID_Einnahmen, BUK_ID_Ausgaben). Die Freizeit wirkt
 * in beiden Kategorien als Unterkonto mit ihrer ID, z. B. „80 00-17“ für die Einnahmen. Bestehende
 * Freizeiten erhalten die Kategorien, wenn es genau zwei Kategorien für Freizeiten gibt: die
 * kleinere Nummer für die Ausgaben, die größere für die Einnahmen (wie in der Vorlage 30 und 80).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->foreignId('buchungskategorie_einnahmen_id')->nullable()->after('konto_id')
                ->comment('Munus 1: BUK_ID_Einnahmen')->constrained('buchungskategorien')->nullOnDelete();
            $table->foreignId('buchungskategorie_ausgaben_id')->nullable()->after('buchungskategorie_einnahmen_id')
                ->comment('Munus 1: BUK_ID_Ausgaben')->constrained('buchungskategorien')->nullOnDelete();
        });

        $kategorien = DB::table('buchungskategorien')->where('freizeiten', true)->where('ausserhalb_euer', false)
            ->orderBy('nummer')->pluck('id')->all();
        if (count($kategorien) === 2) {
            DB::table('freizeiten')->update(['buchungskategorie_ausgaben_id' => $kategorien[0], 'buchungskategorie_einnahmen_id' => $kategorien[1]]);
        }
    }

    public function down(): void
    {
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->dropConstrainedForeignId('buchungskategorie_ausgaben_id');
            $table->dropConstrainedForeignId('buchungskategorie_einnahmen_id');
        });
    }
};
