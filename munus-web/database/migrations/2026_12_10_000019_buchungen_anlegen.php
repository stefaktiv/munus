<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Dritte Ausbaustufe, Buchhaltung Schritt 2: Buchungen (Munus 1: Buchungen).
 *
 * - Eine Buchung gehört entweder zu einem Buchungskonto oder zu einer Freizeit (Unterkonto).
 *   Einnahmen sind positiv, Ausgaben negativ (wie in Munus 1).
 * - Gelöscht wird nur mit Löschvermerk (geloescht_am); wer gelöscht hat, steht im Protokoll.
 * - In einem abgeschlossenen Jahr und bei gesperrten Buchungen lässt sich nur der Zusatztext
 *   ändern. Korrigiert wird dann mit einer Stornobuchung (storno_von_id).
 * - „gesperrt“ setzt nur das Programm (Zuwendungsbestätigung), nie das Formular.
 * - Der Verweis auf den Umsatz (Munus 1: Ums_ID) kommt mit den Umsätzen.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('buchungen', function (Blueprint $table) {
            $table->id();
            $table->date('datum');
            $table->decimal('betrag', 12, 2)->comment('Einnahmen positiv, Ausgaben negativ');
            $table->unsignedSmallInteger('buchungsart_id');
            $table->foreign('buchungsart_id')->references('id')->on('buchungsarten')->restrictOnDelete();
            $table->foreignId('buchungskonto_id')->nullable()->constrained('buchungskonten')->restrictOnDelete();
            $table->foreignId('freizeit_id')->nullable()->constrained('freizeiten')->restrictOnDelete();
            $table->foreignId('anmeldung_id')->nullable()->constrained('anmeldungen')->nullOnDelete();
            $table->foreignId('person_id')->nullable()->constrained('personen')->restrictOnDelete();
            $table->foreignId('gemeinde_id')->nullable()->constrained('gemeinden')->restrictOnDelete();
            $table->foreignId('verband_id')->nullable()->constrained('verbaende')->restrictOnDelete();
            $table->foreignId('jugendring_id')->nullable()->constrained('jugendringe')->restrictOnDelete();
            $table->foreignId('organisation_id')->nullable()->constrained('organisationen')->restrictOnDelete();
            $table->foreignId('ressource_id')->nullable()->constrained('ressourcen')->nullOnDelete()->comment('Gruppe oder Auswahlmöglichkeit');
            $table->foreignId('buchungsschlagwort_id')->nullable()->constrained('buchungsschlagworte')->restrictOnDelete();
            $table->string('text', 250)->nullable();
            $table->string('belegnummer', 50)->nullable();
            $table->boolean('beleg_fehlt')->default(false);
            $table->string('zusatztext', 255)->nullable()->comment('Interne Notiz; auch nach dem Jahresabschluss änderbar');
            $table->boolean('gesperrt')->default(false)->comment('Vom Programm gesperrt, z. B. durch eine Zuwendungsbestätigung');
            $table->foreignId('storno_von_id')->nullable()->constrained('buchungen')->restrictOnDelete()->comment('Diese Buchung storniert die genannte');
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();

            $table->index('datum');
            $table->index(['buchungsart_id', 'datum']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('buchungen');
    }
};
