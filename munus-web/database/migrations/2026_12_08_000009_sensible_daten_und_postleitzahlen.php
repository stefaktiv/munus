<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 1. Zwei neue Rechte für sensible Personendaten: Religion und Krankheiten getrennt, weil
 *    z. B. kirchliche Träger die Religion üblicherweise allen zeigen. Beide gehen zunächst an
 *    alle vorhandenen Rollen; wer sie nicht sehen soll, bekommt sie in der Rolle entzogen.
 * 2. Postleitzahlen (Munus 1: Zentraldateien.PLZVorwahl). Aus ihnen werden die regionalen
 *    Schlüssel einer Adresse automatisch gefüllt.
 */
return new class extends Migration
{
    private const RECHTE = [
        'personen.religion' => ['Religion sehen und bearbeiten', 'Neu in Munus 2'],
        'personen.sensibel' => ['Sensible Personendaten (Krankheiten) sehen und bearbeiten', 'Neu in Munus 2'],
    ];

    public function up(): void
    {
        $jetzt = now();
        $rollen = DB::table('katalogwerte')->where('katalog', 48)->pluck('id');

        foreach (self::RECHTE as $kuerzel => [$klartext, $beschreibung]) {
            if (DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', $kuerzel)->exists()) {
                continue;
            }
            $recht = DB::table('katalogwerte')->insertGetId([
                'katalog' => 47, 'wert' => (int) DB::table('katalogwerte')->where('katalog', 47)->max('wert') + 1,
                'kuerzel' => $kuerzel, 'klartext' => $klartext, 'beschreibung' => $beschreibung,
                'nicht_loeschbar' => true, 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
            foreach ($rollen as $rolle) {
                DB::table('rolle_recht')->insert(['rolle_id' => $rolle, 'recht_id' => $recht]);
            }
        }

        Schema::create('postleitzahlen', function (Blueprint $table) {
            $table->id();
            $table->string('plz', 10);
            $table->string('ort', 50)->nullable();
            $table->string('bundesland_schluessel', 2)->nullable();
            $table->string('bundesland', 25)->nullable();
            $table->string('regierungsbezirk_schluessel', 3)->nullable();
            $table->string('regierungsbezirk', 50)->nullable();
            $table->string('kreis_schluessel', 5)->nullable();
            $table->string('kreis', 50)->nullable();
            $table->string('kommune_schluessel', 15)->nullable();
            $table->string('kommune', 50)->nullable();
            $table->string('ortsteil_schluessel', 15)->nullable();
            $table->string('vorwahl', 10)->nullable();
            $table->string('strasse', 50)->nullable();

            $table->index('plz');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('postleitzahlen');
        DB::table('katalogwerte')->where('katalog', 47)->whereIn('kuerzel', array_keys(self::RECHTE))->delete();
    }
};
