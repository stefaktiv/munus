<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Zweite Ausbaustufe, Schritt 2: Teilnehmer und Mitarbeiter einer Freizeit (Munus 1: PersFZ).
 *
 * Status aus Katalog 3 (Teilnehmer, Begleitperson, Mitarbeiter, Referent; ab 300 zählt die
 * Person als Mitarbeiter). Die Ja/Nein-Felder Freizeitleiter, Kassierer, Materialwart und
 * Küche werden zu Aufgaben aus dem neuen Katalog 49. Anmeldedatum und -zeit sind ein Feld.
 *
 * Noch nicht enthalten: Felder der Onlinekomponente (Link, IP, Mailrückmeldung,
 * Optionsfelder 1–3) und der Buchhaltung (Mahnung); sie kommen mit diesen Teilen.
 */
return new class extends Migration
{
    /** [Katalog, Wert, Klartext, Beschreibung, nicht löschbar] */
    private const WERTE = [
        [1, 49, 'Aufgabe bei der Freizeit', 'Aufgaben der Mitarbeiter einer Freizeit (Munus 1: Ja/Nein-Felder in PersFZ)', true],
        [49, 10, 'Freizeitleiter', null, true],
        [49, 20, 'Kassierer', null, false],
        [49, 30, 'Materialwart', null, false],
        [49, 40, 'Küche', null, false],
    ];

    public function up(): void
    {
        Schema::create('anmeldungen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('freizeit_id')->constrained('freizeiten')->cascadeOnDelete();
            $table->integer('status')->default(100)->comment('Katalog 3');
            $table->json('aufgaben')->nullable()->comment('Katalog 49');
            $table->dateTime('angemeldet_am')->nullable();
            $table->boolean('warteliste')->default(false);

            $table->boolean('absage')->default(false)->comment('Absage durch den Veranstalter');
            $table->date('absage_am')->nullable();
            $table->string('absage_grund', 255)->nullable();
            $table->boolean('stornierung')->default(false)->comment('Rücktritt der Person');
            $table->date('stornierung_am')->nullable();
            $table->date('stornierung_bestaetigt_am')->nullable();

            $table->dateTime('spaetere_anreise')->nullable();
            $table->dateTime('fruehere_abreise')->nullable();

            $table->boolean('teilnahmebestaetigung')->default(false);
            $table->date('teilnahmebestaetigung_am')->nullable();
            $table->boolean('teilnahmebestaetigung_per_post')->default(false);
            $table->boolean('freizeitbrief')->default(false);
            $table->date('freizeitbrief_am')->nullable();
            $table->boolean('elternbestaetigung')->default(false);
            $table->date('elternbestaetigung_angefordert_am')->nullable();

            $table->boolean('gruppenanmeldung')->default(false);
            $table->string('gruppenanmeldung_durch', 255)->nullable();
            $table->integer('aufmerksam')->nullable()->comment('Katalog 44');
            $table->string('quelle', 255)->nullable();
            $table->string('hinweistext', 255)->nullable();
            $table->boolean('anwesend')->default(false);

            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['freizeit_id', 'person_id']);
            $table->index(['freizeit_id', 'absage', 'stornierung', 'warteliste']);
        });

        $jetzt = now();
        foreach (self::WERTE as [$katalog, $wert, $klartext, $beschreibung, $nichtLoeschbar]) {
            DB::table('katalogwerte')->insertOrIgnore([
                'katalog' => $katalog, 'wert' => $wert, 'klartext' => $klartext, 'beschreibung' => $beschreibung,
                'nicht_loeschbar' => $nichtLoeschbar, 'inaktuell' => false, 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('anmeldungen');
        foreach (self::WERTE as [$katalog, $wert]) {
            DB::table('katalogwerte')->where('katalog', $katalog)->where('wert', $wert)->delete();
        }
    }
};
