<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Dritte Ausbaustufe, Buchhaltung Schritt 6: Zuwendungsbestätigungen mit Register und Doppel
 * (Munus 1: SQ_Ausgabe, Berichte 402, 421, 423; dort ohne Nummer, Register und Doppel, B10).
 *
 * - Nummer „Jahr-laufende Nummer“ (2026-0001), je Jahr fortlaufend, nie wiederverwendet.
 * - Empfänger ist der Spender (Person, Organisation oder Gemeinde, Kurznamen der
 *   Morph-Zuordnung); Name und Anschrift werden beim Ausstellen festgehalten.
 * - Stand: gueltig, ersetzt (durch eine neue Bestätigung) oder zurueckgezogen (mit Grund).
 * - Das Doppel (§ 50 Abs. 7 EStDV) liegt als PDF in der Datenbank (Base64), mit Prüfsumme.
 *   Register und Doppel werden nie gelöscht.
 */
return new class extends Migration
{
    private const RECHT = 'zuwendungsbestaetigungen.erstellen';

    public function up(): void
    {
        Schema::create('zuwendungsbestaetigungen', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('jahr');
            $table->unsignedInteger('laufnummer');
            $table->string('nummer', 20)->unique()->comment('z. B. 2026-0001');
            $table->string('empfaenger_typ', 20)->comment('person, organisation oder gemeinde');
            $table->unsignedBigInteger('empfaenger_id');
            $table->string('empfaenger_name', 250)->comment('Name beim Ausstellen');
            $table->string('empfaenger_anschrift', 500)->nullable()->comment('Anschrift beim Ausstellen, Zeilen mit Zeilenumbruch');
            $table->date('beginn')->comment('Erste Zuwendung bzw. Beginn des Zeitraums');
            $table->date('ende');
            $table->decimal('betrag', 12, 2);
            $table->boolean('einzelbestaetigung')->default(false)->comment('Nur eine Zuwendung, sonst Sammelbestätigung');
            $table->string('vorlage', 30)->comment('oeffentlich oder koerperschaft');
            $table->string('stand', 20)->default('gueltig');
            $table->foreignId('ersetzt_id')->nullable()->unique()->constrained('zuwendungsbestaetigungen')->restrictOnDelete()
                ->comment('Diese Bestätigung ersetzt die genannte');
            $table->dateTime('zurueckgezogen_am')->nullable();
            $table->string('zurueckgezogen_grund', 500)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['jahr', 'laufnummer']);
            $table->index(['empfaenger_typ', 'empfaenger_id']);
        });

        Schema::create('zuwendungsbestaetigung_buchung', function (Blueprint $table) {
            $table->foreignId('zuwendungsbestaetigung_id')->constrained('zuwendungsbestaetigungen', 'id', 'zwb_buchung_bestaetigung_fk')->restrictOnDelete();
            $table->foreignId('buchung_id')->constrained('buchungen', 'id', 'zwb_buchung_buchung_fk')->restrictOnDelete();
            $table->primary(['zuwendungsbestaetigung_id', 'buchung_id']);
        });

        Schema::create('zuwendungsbestaetigungen_doppel', function (Blueprint $table) {
            $table->foreignId('zuwendungsbestaetigung_id')->primary()->constrained('zuwendungsbestaetigungen', 'id', 'zwb_doppel_bestaetigung_fk')->restrictOnDelete();
            $table->longText('inhalt')->comment('PDF, Base64');
            $table->string('pruefsumme', 64)->comment('SHA-256 des PDF');
            $table->unsignedInteger('groesse');
            $table->dateTime('angelegt_am');
        });

        if (! DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', self::RECHT)->exists()) {
            $jetzt = now();
            $recht = DB::table('katalogwerte')->insertGetId([
                'katalog' => 47, 'wert' => (int) DB::table('katalogwerte')->where('katalog', 47)->max('wert') + 1,
                'kuerzel' => self::RECHT, 'klartext' => 'Zuwendungsbestätigungen erstellen',
                'beschreibung' => 'Zuwendungsbestätigungen ausstellen, ersetzen und zurückziehen.',
                'nicht_loeschbar' => true, 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
            ]);
            foreach (DB::table('katalogwerte')->where('katalog', 48)->whereIn('kuerzel', ['verwaltung', 'kassierer'])->pluck('id') as $rolle) {
                DB::table('rolle_recht')->insert(['rolle_id' => $rolle, 'recht_id' => $recht]);
            }
        }
    }

    public function down(): void
    {
        $recht = DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', self::RECHT)->value('id');
        if ($recht !== null) {
            DB::table('rolle_recht')->where('recht_id', $recht)->delete();
            DB::table('katalogwerte')->where('id', $recht)->delete();
        }
        Schema::dropIfExists('zuwendungsbestaetigungen_doppel');
        Schema::dropIfExists('zuwendungsbestaetigung_buchung');
        Schema::dropIfExists('zuwendungsbestaetigungen');
    }
};
