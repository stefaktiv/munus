<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Dritte Ausbaustufe, Buchhaltung: Wie in Munus 1 kann auch ein einzelnes Buchungskonto
 * außerhalb der EÜR liegen (Munus 1: Kontonummer 99 in jeder Kategorie). Das Merkmal der
 * Kategorie gilt weiter für alle ihre Konten.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('buchungskonten', function (Blueprint $table) {
            $table->boolean('ausserhalb_euer')->default(false)->after('zusatztext')
                ->comment('Buchungen auf diesem Konto gehen nicht in die EÜR ein (Munus 1: Kontonummer 99)');
        });
        DB::table('buchungskonten')->where('nummer', 99)->update(['ausserhalb_euer' => true]);
    }

    public function down(): void
    {
        Schema::table('buchungskonten', function (Blueprint $table) {
            $table->dropColumn('ausserhalb_euer');
        });
    }
};
