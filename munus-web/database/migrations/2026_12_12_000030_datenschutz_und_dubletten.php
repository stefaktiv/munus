<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Datenschutz und Dubletten (Munus 1: Datenschutzmenü und Qualitätssicherung).
 *
 * - personen.daten_reduziert_am: Die nicht steuerrelevanten Daten sind gelöscht, weil die
 *   Person noch Buchungen in der Aufbewahrungsfrist hat und deshalb nicht anonymisiert werden darf.
 * - personen.anonymisiert_am: Zeitpunkt der Anonymisierung (Merkmal „anonymisiert“ gibt es schon).
 * - dubletten_geprueft: Paare, die als „kein Doppel“ geprüft sind und in der Liste der
 *   möglichen Dubletten nicht mehr erscheinen. Die kleinere Personennummer steht vorn.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('personen', function (Blueprint $table) {
            $table->dateTime('daten_reduziert_am')->nullable()->after('anonymisiert')
                ->comment('Nicht steuerrelevante Daten gelöscht, Aufbewahrungsfrist läuft');
            $table->dateTime('anonymisiert_am')->nullable()->after('daten_reduziert_am');
        });

        Schema::create('dubletten_geprueft', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('andere_person_id')->constrained('personen')->cascadeOnDelete();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['person_id', 'andere_person_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('dubletten_geprueft');
        Schema::table('personen', function (Blueprint $table) {
            $table->dropColumn(['daten_reduziert_am', 'anonymisiert_am']);
        });
    }
};
