<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Verbände, Gemeinden, Jugendringe und Organisationen (Munus 1: Verbände, Gemeinden,
 * Jugendringe, Organisationen). Die IDs aus Munus 1 bleiben bei der Übernahme erhalten.
 *
 * Katalogfelder speichern die Nummer des Katalogwerts. In Munus 1 standen Konfession, Bezirk
 * und Ebene als Klartext in der Tabelle; die Übernahme ordnet sie den Katalogwerten zu.
 * Der Erwachsenenverband einer Gemeinde war in Munus 1 die VER_ID in einem Textfeld und ist
 * jetzt ein Verweis.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('verbaende', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('kuerzel', 10)->nullable();
            $table->integer('art')->nullable()->comment('Katalog 42');
            $table->string('homepage', 255)->nullable();
            $table->string('zusatz', 255)->nullable();
            $table->boolean('zentralaustausch')->default(false);
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();
        });

        Schema::create('gemeinden', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->string('ort', 100)->nullable();
            $table->integer('konfession')->nullable()->comment('Katalog 12');
            $table->integer('bezirk')->nullable()->comment('Katalog 9');
            $table->foreignId('erwachsenenverband_id')->nullable()->constrained('verbaende')->nullOnDelete();
            $table->boolean('bruedergemeinde')->default(false);
            $table->boolean('internationale_gemeinde')->default(false);
            $table->string('homepage', 255)->nullable();
            $table->string('zusatz', 255)->nullable();
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();

            $table->index('name');
        });

        Schema::create('jugendringe', function (Blueprint $table) {
            $table->id();
            $table->integer('ebene')->nullable()->comment('Katalog 37');
            $table->string('ort', 100)->nullable();
            $table->integer('bezirk')->nullable()->comment('Katalog 38');
            $table->string('homepage', 255)->nullable();
            $table->string('zusatz', 255)->nullable();
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();
        });

        Schema::create('organisationen', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->integer('rechtsform')->nullable()->comment('Katalog 16');
            $table->integer('art')->nullable()->comment('Katalog 15');
            $table->string('homepage', 255)->nullable();
            $table->string('zusatz', 255)->nullable();
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();

            $table->index('name');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('organisationen');
        Schema::dropIfExists('jugendringe');
        Schema::dropIfExists('gemeinden');
        Schema::dropIfExists('verbaende');
    }
};
