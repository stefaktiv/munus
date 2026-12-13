<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Teilnehmerlistenanforderungen aus der Onlinekomponente (Munus 1: Tabelle TLA_XML). Die
 * Freizeitleitung fordert über einen Link mit dem Zugangscode der Freizeit eine Liste an; Munus
 * holt die Anforderung ab und schickt die Liste an die Freizeitleiter. Keine Personendaten.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('listenanforderungen', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('online_id')->unique()->comment('Munus 1: TLA_ID');
            $table->foreignId('freizeit_id')->nullable()->constrained('freizeiten')->nullOnDelete();
            $table->string('listenart', 10)->comment('Kürzel wie in Munus 1, z. B. TS, ME');
            $table->dateTime('angefordert_am')->nullable();
            $table->string('stand', 20)->comment('versendet, leer, unbekannt, abgelehnt, fehler');
            $table->string('meldung', 500)->nullable();
            $table->foreignId('mailversand_id')->nullable()->constrained('mailversaende')->nullOnDelete();
            $table->zeitstempel();
            $table->bearbeiter();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('listenanforderungen');
    }
};
