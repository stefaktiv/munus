<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Versand, Schritt 3: Serienmail mit Versandprotokoll (Munus 1: Newsletter-Modul, Versand
 * über Outlook oder CDO ohne Protokoll).
 *
 * - Je Versand: Betreff, Text, Absender, Empfängerkreis, Anhänge (Base64 in der Datenbank).
 *   Nach einem Jahr werden Text und Anhänge gelöscht; Empfänger, Betreff und Stand bleiben.
 * - Je Empfänger: Mailadresse, Stand (wartend, in_arbeit, gesendet, fehler) und Fehlertext.
 *   Die Spalte „link“ ist für einen persönlichen Link der Onlinekomponente vorgesehen.
 * - Signatur je Benutzer (wie Munus 1).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('mailversaende', function (Blueprint $table) {
            $table->id();
            $table->foreignId('benutzer_id')->nullable()->constrained('benutzer')->nullOnDelete();
            $table->string('betreff', 250);
            $table->longText('text')->nullable()->comment('Markdown mit Platzhaltern; nach einem Jahr gelöscht');
            $table->text('signatur')->nullable();
            $table->string('empfaengerkreis', 250)->comment('Beschreibung der Auswahl');
            $table->string('absender_name', 150);
            $table->string('absender_adresse', 255);
            $table->string('antwort_adresse', 255)->nullable();
            $table->dateTime('inhalt_geloescht_am')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('mailversand_empfaenger', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mailversand_id')->constrained('mailversaende')->cascadeOnDelete();
            $table->string('empfaenger_typ', 20)->comment('person oder gemeinde');
            $table->unsignedBigInteger('empfaenger_id');
            $table->string('name', 250);
            $table->string('adresse', 255);
            $table->json('platzhalter')->nullable()->comment('Werte für Anrede, Vorname usw. beim Anlegen');
            $table->string('stand', 20)->default('wartend');
            $table->string('fehler', 1000)->nullable();
            $table->dateTime('gesendet_am')->nullable();
            $table->string('link', 255)->nullable()->comment('Später: persönlicher Link der Onlinekomponente');
            $table->zeitstempel();

            $table->index(['mailversand_id', 'stand']);
            $table->index(['empfaenger_typ', 'empfaenger_id']);
        });

        Schema::create('mailversand_anhaenge', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mailversand_id')->constrained('mailversaende')->cascadeOnDelete();
            $table->string('name', 255);
            $table->string('mime', 100);
            $table->unsignedInteger('groesse');
            $table->longText('inhalt')->nullable()->comment('Base64; nach einem Jahr gelöscht');
            $table->zeitstempel();
        });

        Schema::table('benutzer', function (Blueprint $table) {
            $table->text('signatur')->nullable()->comment('Signatur für Serienmails');
        });
    }

    public function down(): void
    {
        Schema::table('benutzer', function (Blueprint $table) {
            $table->dropColumn('signatur');
        });
        Schema::dropIfExists('mailversand_anhaenge');
        Schema::dropIfExists('mailversand_empfaenger');
        Schema::dropIfExists('mailversaende');
    }
};
