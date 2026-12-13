<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Wordvorlagen (Munus 1: Dokumentvorlagen im Programmordner, z. B. „Verband offizielles
 * Schreiben.dotx“, „Verband Fahrtkostenabrechnung.dotx“ und „Vorlagen\Freizeitticket_<ID>.dotx“).
 * Die Datei liegt im privaten Speicher; Platzhalter in der Form ${Name} werden ausgefüllt.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('wordvorlagen', function (Blueprint $table) {
            $table->id();
            $table->string('art', 20)->comment('person oder anmeldung');
            $table->string('bezeichnung', 100);
            $table->foreignId('freizeit_id')->nullable()->constrained('freizeiten')->nullOnDelete()->comment('nur für diese Freizeit (Munus 1: Freizeitticket_<ID>)');
            $table->string('datei', 255);
            $table->string('dateiname', 255);
            $table->unsignedInteger('groesse')->default(0);
            $table->string('hinweistext', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->index(['art', 'freizeit_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('wordvorlagen');
    }
};
