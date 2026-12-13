<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Katalogwerte wie in Munus 1 (Tabelle Katalogwerte): Jeder Wert gehört zu einem Katalog
 * (Kat_Schlüssel) und hat darin eine Nummer (Kat_Wert). Katalog 1 ist die Liste der Kataloge
 * selbst. Andere Tabellen verweisen über Katalog und Wert auf einen Katalogwert, nicht über die ID.
 *
 * Hier werden nur die Kataloge 1, 47 (Rechte) und 48 (Rollen) eingetragen; die übrigen
 * Grunddaten folgen mit der Katalogverwaltung.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('katalogwerte', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('katalog');
            $table->integer('wert');
            $table->string('kuerzel', 50)->nullable();
            $table->string('klartext', 255);
            $table->text('beschreibung')->nullable();
            $table->boolean('nicht_loeschbar')->default(false);
            $table->boolean('inaktuell')->default(false);
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['katalog', 'wert']);
            $table->unique(['katalog', 'kuerzel']);
        });

        $jetzt = now();
        DB::table('katalogwerte')->insert([
            ['katalog' => 1, 'wert' => 1, 'klartext' => 'Katalogschlüssel'],
            ['katalog' => 1, 'wert' => 47, 'klartext' => 'Recht'],
            ['katalog' => 1, 'wert' => 48, 'klartext' => 'Rolle'],
        ]);
        DB::table('katalogwerte')->update(['nicht_loeschbar' => true, 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt]);
    }

    public function down(): void
    {
        Schema::dropIfExists('katalogwerte');
    }
};
