<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Reiterauswahl bei Personen statt des Profils aus Munus 1 (Katalog 13).
 *
 * personen.reiter: Liste der angezeigten Reiter; leer (NULL) heißt „Standard verwenden“.
 * einstellungen: Grundeinstellungen, die die Verwaltung in der Oberfläche ändert, z. B. die
 * Standardreiter einer Person. Die Spalte personen.profil bleibt vorerst bestehen.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('personen', function (Blueprint $table) {
            $table->json('reiter')->nullable()->after('profil')->comment('angezeigte Reiter; NULL = Standard');
        });

        Schema::create('einstellungen', function (Blueprint $table) {
            $table->id();
            $table->string('schluessel', 100)->unique();
            $table->json('wert')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        DB::table('einstellungen')->insert([
            'schluessel' => 'personen.standardreiter',
            'wert' => json_encode(['adressen', 'rufnummern', 'emailadressen', 'gemeinden', 'beziehungen']),
            'angelegt_am' => now(), 'geaendert_am' => now(),
        ]);

        DB::table('katalogwerte')->where('katalog', 1)->where('wert', 13)
            ->update(['beschreibung' => 'Aus Munus 1, wird nicht mehr verwendet: Welche Reiter eine Person hat, wird jetzt bei der Person ausgewählt (Standard unter Verwaltung → Einstellungen).']);
    }

    public function down(): void
    {
        Schema::dropIfExists('einstellungen');
        Schema::table('personen', function (Blueprint $table) {
            $table->dropColumn('reiter');
        });
    }
};
