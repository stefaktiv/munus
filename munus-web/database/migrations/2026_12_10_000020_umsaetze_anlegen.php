<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Dritte Ausbaustufe, Buchhaltung Schritt 3: Umsätze (Munus 1: Umsätze).
 *
 * - Echte Geldbewegungen je Finanzkonto (Bankverbindung mit „Onlinebanking“ oder Barkasse).
 *   Buchungen ordnen einen Umsatz ganz oder aufgeteilt zu (buchungen.umsatz_id).
 * - Bankumsätze kommen aus Kontoauszügen (CAMT.053). Doppelte erkennt die Prüfsumme je Konto;
 *   externe_id nimmt später die Kennung aus Hibiscus auf (Munus 1: Ums_ID_extern).
 * - Der Kassenstand einer Barkasse wird berechnet, nicht gespeichert (anders als Munus 1:
 *   Ums_Kontostand_laufend). kontostand ist nur der Stand laut Bank, falls bekannt.
 * - Gelöscht wird nur mit Löschvermerk.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('umsaetze', function (Blueprint $table) {
            $table->id();
            $table->foreignId('konto_id')->constrained('konten')->restrictOnDelete();
            $table->date('buchungstag');
            $table->date('valuta')->nullable();
            $table->decimal('betrag', 12, 2)->comment('Eingänge positiv, Ausgänge negativ');
            $table->string('waehrung', 3)->default('EUR');
            $table->string('gegenkonto_name', 140)->nullable();
            $table->string('gegenkonto_iban', 34)->nullable();
            $table->string('gegenkonto_bic', 11)->nullable();
            $table->string('verwendungszweck', 500)->nullable();
            $table->decimal('kontostand', 12, 2)->nullable()->comment('Stand laut Bank nach diesem Umsatz, falls bekannt');
            $table->string('referenz', 100)->nullable()->comment('Kennung der Bank (CAMT: AcctSvcrRef)');
            $table->boolean('importiert')->default(false)->comment('Aus einem Kontoauszug; Betrag und Datum sind dann fest');
            $table->string('pruefsumme', 64)->nullable()->comment('Erkennung doppelter Umsätze beim Einlesen');
            $table->unsignedBigInteger('externe_id')->nullable()->comment('Kennung in Hibiscus (Munus 1: Ums_ID_extern)');
            $table->string('notiz', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();

            $table->index(['konto_id', 'buchungstag']);
            $table->unique(['konto_id', 'pruefsumme']);
        });

        Schema::table('buchungen', function (Blueprint $table) {
            $table->foreignId('umsatz_id')->nullable()->after('id')->constrained('umsaetze')->restrictOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('buchungen', function (Blueprint $table) {
            $table->dropConstrainedForeignId('umsatz_id');
        });
        Schema::dropIfExists('umsaetze');
    }
};
