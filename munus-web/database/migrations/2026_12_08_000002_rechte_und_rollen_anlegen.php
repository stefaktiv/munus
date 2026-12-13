<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Rechte (Katalog 47) und Rollen (Katalog 48). Ein Benutzer erhält Rollen und/oder
 * Einzelrechte; wirksam ist die Summe. Einen Entzug gibt es nicht.
 *
 * Die Rechte entsprechen 1:1 den Berechtigungen der Tabelle Benutzer in Munus 1. Das Kürzel
 * ist fest (der Code prüft darauf), der Klartext lässt sich ändern. Neue Rechte kommen
 * jeweils mit einer neuen Migration hinzu.
 *
 * Ein Geltungsbereich (z. B. nur ein Verband) lässt sich später als zusätzliche Spalte in
 * benutzer_rolle und benutzer_recht nachrüsten.
 */
return new class extends Migration
{
    /** Kürzel => [Klartext, Spalte in Munus 1] */
    private const RECHTE = [
        'benutzer.verwalten' => ['Benutzer und Berechtigungen verwalten', 'Benutzer_Berechtigungen_setzen'],
        'kataloge.verwalten' => ['Kataloge verwalten', 'Benutzer_Katalogverwaltung'],
        'entwickler' => ['Entwicklerfunktionen', 'Benutzer_Entwickler'],
        'daten.importieren' => ['Daten importieren', 'Benutzer_Datenimport'],
        'daten.aendern' => ['Daten ändern', 'Benutzer_Datenänderung'],
        'daten.loeschen' => ['Daten löschen', 'Benutzer_Datenlöschung'],
        'datenschutz' => ['Datenschutzfunktionen', 'Benutzer_Datenschutz'],
        'protokoll.sehen' => ['Protokoll ansehen', 'Benutzer_Log_anzeigen'],
        'adressen.exportieren' => ['Adressen exportieren', 'Benutzer_Adressexport'],
        'personen.komplettliste' => ['Komplettliste und Postversand', 'Benutzer_Komplettliste'],
        'newsletter.versenden' => ['Newsletter und Versand', 'Benutzer_Newsletter'],
        'email.versenden' => ['E-Mails über die Datenbank versenden', 'Benutzer_Emailversand_über_DB'],
        'online.verwalten' => ['Onlinekomponente verwalten', 'Benutzer_Onlinerecht'],
        'anmeldungen.uebernehmen' => ['Onlineanmeldungen übernehmen', 'Benutzer_Datenübernahme_Anmeldungen'],
        'freizeiten.dokumente' => ['Freizeitdokumente', 'Benutzer_Freizeitdokumente'],
        'freizeiten.finanzen' => ['Freizeitfinanzen', 'Benutzer_Freizeitfinanzen'],
        'freizeiten.teilnehmergebuehren' => ['Teilnehmergebühren', 'Benutzer_Teilnehmergebühren'],
        'freizeiten.vorortanmeldung' => ['Vor-Ort-Anmeldung', 'Benutzer_Vorortanmeldung'],
        'buchhaltung.kassierer' => ['Kassierer', 'Benutzer_Kassierer'],
        'buchhaltung.sehen' => ['Buchhaltungsdaten sehen', 'Benutzer_Buchhaltungsdaten_sehen'],
        'buchhaltung.schreiben' => ['Buchhaltungsdaten schreiben', 'Benutzer_Buchhaltungsdaten_schreiben'],
        'buchhaltung.buchungskonten' => ['Buchungskonten bearbeiten', 'Benutzer_Buchungskonten_schreiben'],
        'abrechnung.sehen' => ['Abrechnungsdaten sehen', 'Benutzer_Abrechnungsdaten_sehen'],
        'abrechnung.schreiben' => ['Abrechnungsdaten schreiben', 'Benutzer_Abrechnungsdaten_schreiben'],
        'fuehrungszeugnisse.sehen' => ['Führungszeugnisse sehen', 'Benutzer_Führungszeugnis_sehen'],
        'fuehrungszeugnisse.schreiben' => ['Führungszeugnisse schreiben', 'Benutzer_Führungszeugnis_schreiben'],
        'fuehrungszeugnisse.email' => ['Führungszeugnisse: E-Mails versenden', 'Benutzer_Führungszeugnis_email'],
    ];

    /** Kürzel => [Klartext, Rechte (null = alle)]. Die Rolle „verwaltung“ ist nicht löschbar. */
    private const ROLLEN = [
        'verwaltung' => ['Verwaltung', null],
        'mitarbeiter' => ['Mitarbeiter', ['daten.aendern', 'adressen.exportieren', 'email.versenden', 'personen.komplettliste']],
        'kassierer' => ['Kassierer', ['buchhaltung.kassierer', 'buchhaltung.sehen', 'buchhaltung.schreiben',
            'buchhaltung.buchungskonten', 'abrechnung.sehen', 'abrechnung.schreiben', 'freizeiten.finanzen',
            'freizeiten.teilnehmergebuehren']],
        'nur_lesen' => ['Nur lesen', []],
    ];

    public function up(): void
    {
        Schema::create('rolle_recht', function (Blueprint $table) {
            $table->id();
            $table->foreignId('rolle_id')->constrained('katalogwerte')->cascadeOnDelete();
            $table->foreignId('recht_id')->constrained('katalogwerte')->cascadeOnDelete();
            $table->unique(['rolle_id', 'recht_id']);
        });

        Schema::create('benutzer_rolle', function (Blueprint $table) {
            $table->id();
            $table->foreignId('benutzer_id')->constrained('benutzer')->cascadeOnDelete();
            $table->foreignId('rolle_id')->constrained('katalogwerte')->cascadeOnDelete();
            $table->unique(['benutzer_id', 'rolle_id']);
        });

        Schema::create('benutzer_recht', function (Blueprint $table) {
            $table->id();
            $table->foreignId('benutzer_id')->constrained('benutzer')->cascadeOnDelete();
            $table->foreignId('recht_id')->constrained('katalogwerte')->cascadeOnDelete();
            $table->unique(['benutzer_id', 'recht_id']);
        });

        $jetzt = now();
        $wert = 0;
        $rechte = [];
        foreach (self::RECHTE as $kuerzel => [$klartext, $munus1]) {
            $rechte[$kuerzel] = DB::table('katalogwerte')->insertGetId([
                'katalog' => 47, 'wert' => ++$wert, 'kuerzel' => $kuerzel, 'klartext' => $klartext,
                'beschreibung' => "Munus 1: {$munus1}", 'nicht_loeschbar' => true,
                'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
        }

        $wert = 0;
        foreach (self::ROLLEN as $kuerzel => [$klartext, $rollenrechte]) {
            $rolle = DB::table('katalogwerte')->insertGetId([
                'katalog' => 48, 'wert' => ++$wert, 'kuerzel' => $kuerzel, 'klartext' => $klartext,
                'nicht_loeschbar' => $kuerzel === 'verwaltung', 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
            foreach ($rollenrechte ?? array_keys($rechte) as $recht) {
                DB::table('rolle_recht')->insert(['rolle_id' => $rolle, 'recht_id' => $rechte[$recht]]);
            }
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('benutzer_recht');
        Schema::dropIfExists('benutzer_rolle');
        Schema::dropIfExists('rolle_recht');
        DB::table('katalogwerte')->whereIn('katalog', [47, 48])->delete();
    }
};
