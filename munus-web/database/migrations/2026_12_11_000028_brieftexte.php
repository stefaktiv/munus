<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Texte der Bestätigungen und Schreiben zu Anmeldungen (Munus 1: fest in der Prozedur
 * Prod_Bericht_Anmeldung_Listen). Je Schreiben eine Zeile; fehlende Zeilen legt die Anwendung
 * mit den Vorgaben (App\Briefe\Vorgaben) an.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('brieftexte', function (Blueprint $table) {
            $table->id();
            $table->string('schluessel', 30)->unique()->comment('App\Briefe\Schreiben');
            $table->string('anrede', 3)->default('du')->comment('du oder sie');
            $table->string('betreff', 255);
            $table->text('text');
            $table->text('mailtext')->comment('Begleittext der Mail, das Schreiben hängt als PDF an');
            $table->zeitstempel();
            $table->bearbeiter();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('brieftexte');
    }
};
