<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Dritte Ausbaustufe, Buchhaltung Schritt 1: Grundlagen.
 *
 * - Buchungsjahre (Munus 1: Buchungsjahr): Ein Jahr wird abgeschlossen (gesperrt) und nur mit
 *   dem Recht „buchhaltung.jahresabschluss“ und einer Begründung wieder geöffnet. Anders als
 *   in Munus 1 wird der Eintrag dabei nicht gelöscht, sondern geändert; jeder Wechsel steht
 *   mit Benutzer, Zeitpunkt und Begründung im Protokoll.
 * - Kontenrahmen aus Buchungskategorien und Buchungskonten (Munus 1: Buchungskategorien,
 *   Buchungskonten). Die Kontonummer ist vierstellig aus beiden Nummern. Freizeiten wirken
 *   in Kategorien mit „freizeiten“ als Unterkonten. Kategorien „außerhalb der EÜR“ (in
 *   Munus 1 fest die Nummer 99) sind jetzt ein Merkmal.
 * - Schlagworte (Munus 1: Buchungsschlagworte).
 * - Buchungsarten (Munus 1: Buchungsart) mit den festen Nummern aus Munus 1, weil die
 *   Programmlogik an ihnen hängt. Nur Bezeichnung und Vorgabewert lassen sich ändern.
 * - Neues Recht „buchhaltung.jahresabschluss“ (in Munus 1 an „Berechtigungen setzen“
 *   gebunden), nur für die Rolle „verwaltung“.
 *
 * Die Felder heißen anders als in Munus 1, damit Merkmale nicht wie Fremdschlüssel aussehen
 * (BUA_FZ → bei_freizeit usw.).
 */
return new class extends Migration
{
    /**
     * Die Buchungsarten aus den Grunddaten von Munus 1.
     * Nummer => [Titel, Wert, bei_anmeldung, bei_anmeldung_manuell, bei_storno, zielgruppe,
     *            je_anmeldung, titel_uebernehmen, bei_freizeit, bei_jugendring, mit_person,
     *            person_pflicht, euer, spendenquittung, kostenvoranschlag]
     */
    private const BUCHUNGSARTEN = [
        1 => ['Einnahme', 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0],
        11 => ['Teilnehmergebühren Geldeingang', 0, 1, 1, 0, 7, 0, 1, 0, 0, 1, 0, 1, 0, 0],
        13 => ['Stornogebühren Geldeingang', 0, 1, 1, 1, 7, 0, 1, 0, 0, 1, 0, 1, 0, 0],
        21 => ['Einnahme Spende', 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0],
        22 => ['Einnahme Spende (Verzicht auf Aufwendungsersatz)', 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0],
        31 => ['Einnahme pro Teilnehmer', 0, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 1],
        32 => ['Einnahme pro Mitarbeiter', 0, 0, 0, 0, 4, 1, 0, 1, 0, 0, 0, 0, 0, 1],
        33 => ['Einnahme pro Begleitperson', 0, 0, 0, 0, 2, 1, 0, 1, 0, 0, 0, 0, 0, 1],
        34 => ['Einnahme geplant', 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1],
        51 => ['Teilnehmergebühren', 0, 1, 0, 0, 3, 0, 1, 0, 0, 1, 0, 0, 0, 1],
        52 => ['Teilnehmergebühren Extrakosten', 0, 1, 1, 0, 3, 0, 0, 0, 0, 1, 0, 0, 0, 1],
        53 => ['Stornogebühren', 0, 1, 0, 0, 7, 0, 1, 0, 0, 1, 0, 0, 0, 1],
        54 => ['Mitarbeitergebühren', 0, 1, 0, 0, 4, 0, 1, 0, 0, 1, 0, 0, 0, 1],
        55 => ['Mitarbeitergebühren Extrakosten', 0, 1, 1, 0, 4, 0, 0, 0, 0, 1, 0, 0, 0, 1],
        100 => ['Kostenrahmen', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1],
        101 => ['Ausgabe', 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0],
        111 => ['Teilnehmergebühren Rückzahlung', 0, 1, 1, 0, 7, 0, 1, 0, 0, 0, 0, 1, 0, 0],
        113 => ['Stornogebühren Rückzahlung', 0, 1, 1, 1, 7, 0, 1, 0, 0, 0, 0, 1, 0, 0],
        131 => ['Ausgabe pro Teilnehmer', 0, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 1],
        132 => ['Ausgabe pro Mitarbeiter', 0, 0, 0, 0, 4, 1, 0, 1, 0, 0, 0, 0, 0, 1],
        133 => ['Ausgabe pro Begleitperson', 0, 0, 0, 0, 2, 1, 0, 1, 0, 0, 0, 0, 0, 1],
        134 => ['Ausgabe geplant', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1],
        135 => ['Kostenvoranschlag', 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1],
        151 => ['Rabatt auf Teilnehmergebühren', 0, 1, 1, 0, 3, 0, 0, 0, 0, 1, 0, 0, 0, 1],
        152 => ['Geschwisterrabatt', 10, 1, 1, 0, 3, 0, 1, 0, 0, 1, 0, 0, 0, 1],
        153 => ['Frühbucherrabatt', 0, 1, 0, 0, 3, 0, 1, 0, 0, 1, 0, 0, 0, 1],
        154 => ['Gruppenrabatt', 0, 1, 0, 0, 7, 0, 1, 0, 0, 1, 0, 0, 0, 1],
        155 => ['Rabatt auf Mitarbeitergebühren', 0, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1],
    ];

    private const MERKMALE = ['bei_anmeldung', 'bei_anmeldung_manuell', 'bei_storno', 'zielgruppe', 'je_anmeldung',
        'titel_uebernehmen', 'bei_freizeit', 'bei_jugendring', 'mit_person', 'person_pflicht', 'euer',
        'spendenquittung', 'kostenvoranschlag'];

    public function up(): void
    {
        Schema::create('buchungsjahre', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('jahr')->unique();
            $table->boolean('gesperrt')->default(true)->comment('Abgeschlossen: Buchungen dieses Jahres sind unveränderlich');
            $table->string('begruendung', 255)->nullable()->comment('Begründung des letzten Statuswechsels (Pflicht beim Entsperren)');
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('buchungskategorien', function (Blueprint $table) {
            $table->id();
            $table->unsignedTinyInteger('nummer')->unique()->comment('Zweistellig, erste Hälfte der Kontonummer');
            $table->string('titel', 150);
            $table->string('zusatztext', 255)->nullable();
            $table->boolean('freizeiten')->default(false)->comment('Freizeiten wirken als Unterkonten dieser Kategorie');
            $table->boolean('ausserhalb_euer')->default(false)->comment('Umbuchungen, die nicht in die EÜR eingehen (Munus 1: Nummer 99)');
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('buchungskonten', function (Blueprint $table) {
            $table->id();
            $table->foreignId('buchungskategorie_id')->constrained('buchungskategorien')->restrictOnDelete();
            $table->unsignedTinyInteger('nummer')->comment('Zweistellig, zweite Hälfte der Kontonummer');
            $table->string('titel', 150);
            $table->string('zusatztext', 255)->nullable();
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['buchungskategorie_id', 'nummer']);
        });

        Schema::create('buchungsschlagworte', function (Blueprint $table) {
            $table->id();
            $table->string('titel', 250);
            $table->string('beschreibung', 255)->nullable();
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('buchungsarten', function (Blueprint $table) {
            $table->unsignedSmallInteger('id')->primary()->comment('Feste Nummer aus Munus 1');
            $table->string('titel', 100);
            $table->decimal('wert', 10, 2)->default(0)->comment('Vorgabebetrag, z. B. beim Geschwisterrabatt');
            $table->boolean('bei_anmeldung')->default(false)->comment('Gehört zu einer Anmeldung (Teilnehmerkonto)');
            $table->boolean('bei_anmeldung_manuell')->default(false)->comment('Bei der Anmeldung von Hand buchbar');
            $table->boolean('bei_storno')->default(false)->comment('Für stornierte Anmeldungen');
            $table->unsignedTinyInteger('zielgruppe')->default(0)->comment('Katalog 4, 0 = ohne Bezug');
            $table->boolean('je_anmeldung')->default(false)->comment('Planwert, der mit der Zahl der Anmeldungen der Zielgruppe malgenommen wird');
            $table->boolean('titel_uebernehmen')->default(false)->comment('Der Titel der Buchungsart wird Buchungstext');
            $table->boolean('bei_freizeit')->default(false)->comment('Bei Buchungen einer Freizeit wählbar');
            $table->boolean('bei_jugendring')->default(false);
            $table->boolean('mit_person')->default(false)->comment('Eine Person lässt sich zuordnen');
            $table->boolean('person_pflicht')->default(false)->comment('Eine Person muss zugeordnet sein');
            $table->boolean('euer')->default(false)->comment('Echte Einnahme oder Ausgabe; sonst Forderung oder Planwert');
            $table->boolean('spendenquittung')->default(false)->comment('Geht in Zuwendungsbestätigungen ein');
            $table->boolean('kostenvoranschlag')->default(false)->comment('Im Kostenvoranschlag und Kostenrahmen wählbar');
            $table->zeitstempel();
            $table->bearbeiter();
        });

        $jetzt = now();
        foreach (self::BUCHUNGSARTEN as $id => $zeile) {
            DB::table('buchungsarten')->insert([
                'id' => $id, 'titel' => $zeile[0], 'wert' => $zeile[1],
                ...array_combine(self::MERKMALE, array_slice($zeile, 2)),
                'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
        }

        if (! DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', 'buchhaltung.jahresabschluss')->exists()) {
            $recht = DB::table('katalogwerte')->insertGetId([
                'katalog' => 47, 'wert' => (int) DB::table('katalogwerte')->where('katalog', 47)->max('wert') + 1,
                'kuerzel' => 'buchhaltung.jahresabschluss', 'klartext' => 'Buchungsjahre abschließen und entsperren',
                'beschreibung' => 'Ein Buchungsjahr abschließen oder mit Begründung wieder öffnen.',
                'nicht_loeschbar' => true, 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
            $verwaltung = DB::table('katalogwerte')->where('katalog', 48)->where('kuerzel', 'verwaltung')->value('id');
            if ($verwaltung !== null) {
                DB::table('rolle_recht')->insert(['rolle_id' => $verwaltung, 'recht_id' => $recht]);
            }
        }
    }

    public function down(): void
    {
        DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', 'buchhaltung.jahresabschluss')->delete();
        Schema::dropIfExists('buchungsarten');
        Schema::dropIfExists('buchungsschlagworte');
        Schema::dropIfExists('buchungskonten');
        Schema::dropIfExists('buchungskategorien');
        Schema::dropIfExists('buchungsjahre');
    }
};
