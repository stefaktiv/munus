<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Verknüpfungen zwischen Personen und Stammdaten (Munus 1: PersGmd mit PersGmd_Mitarbeiter,
 * PersVER, PersJUR, GmdJUR, OrgVerknüpfung, PersPers).
 *
 * Jede Verknüpfung ist ein eigener Datensatz mit Angaben (Funktion, seit wann, aktuell …).
 * Die alten Ja/Nein-Aufgabenfelder aus PersGmd entfallen; die Aufgaben in der Gemeinde stehen
 * in person_gemeinde_aufgaben (Art aus Katalog 35, Funktion aus Katalog 36).
 * Beziehungen zwischen Personen werden wie in Munus 1 als Paar gespeichert: Person →
 * Bezugsperson mit dem Wert aus Katalog 41 („die Bezugsperson ist … der Person“) und das
 * Gegenstück mit der gedrehten Beziehung.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('person_gemeinde', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('gemeinde_id')->constrained('gemeinden')->cascadeOnDelete();
            $table->boolean('mitglied')->default(false);
            $table->date('mitglied_seit')->nullable();
            $table->boolean('freundesliste')->default(false);
            $table->date('freundesliste_seit')->nullable();
            $table->boolean('dauerbesuch')->default(false)->comment('besucht die Gemeinde regelmäßig');
            $table->string('sonstige_aufgabe', 255)->nullable();
            $table->string('quelle', 255)->nullable();
            $table->string('hinweistext', 255)->nullable();
            $table->boolean('inaktuell')->default(false);
            $table->date('inaktuell_seit')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('person_gemeinde_aufgaben', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_gemeinde_id')->constrained('person_gemeinde')->cascadeOnDelete();
            $table->integer('art')->comment('Katalog 35');
            $table->integer('funktion')->comment('Katalog 36');
            $table->string('funktion_freitext', 50)->nullable();
            $table->date('beginn')->nullable();
            $table->date('ende')->nullable();
            $table->boolean('inaktuell')->default(false);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('person_verband', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('verband_id')->constrained('verbaende')->cascadeOnDelete();
            $table->integer('arbeitsbereich')->nullable()->comment('Katalog 6; Munus 1: Klartext');
            $table->integer('funktion')->nullable()->comment('Katalog 7; Munus 1: Klartext');
            $table->boolean('vorstand')->default(false);
            $table->boolean('hauptamtlich')->default(false);
            $table->unsignedSmallInteger('stundenzahl')->nullable()->comment('Wochenstunden, wenn hauptamtlich');
            $table->boolean('gewaehlt')->default(false);
            $table->date('letzte_wahl')->nullable();
            $table->date('seit')->nullable()->comment('Munus 1: aktuell_seit');
            $table->boolean('inaktuell')->default(false);
            $table->date('inaktuell_seit')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('person_jugendring', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('jugendring_id')->constrained('jugendringe')->cascadeOnDelete();
            $table->integer('funktion')->nullable()->comment('Katalog 39; Munus 1: Klartext');
            $table->boolean('hauptamtlich')->default(false);
            $table->boolean('verbandsvertreter')->default(false)->comment('vertritt den Verband im Jugendring');
            $table->date('vertreter_seit')->nullable();
            $table->date('vertreter_bis')->nullable();
            $table->string('zusatz', 255)->nullable();
            $table->boolean('inaktuell')->default(false);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('gemeinde_jugendring', function (Blueprint $table) {
            $table->id();
            $table->foreignId('gemeinde_id')->constrained('gemeinden')->cascadeOnDelete();
            $table->foreignId('jugendring_id')->constrained('jugendringe')->cascadeOnDelete();
            $table->boolean('mitglied')->default(false);
            $table->date('mitglied_seit')->nullable();
            $table->boolean('mitgliedschaft_beantragt')->default(false);
            $table->boolean('mitgliedschaft_beendet')->default(false);
            $table->date('beendet_seit')->nullable();
            $table->boolean('alleiniger_vertreter')->default(false)->comment('Gemeinde vertritt den Verband allein');
            $table->string('weitere_vertreter', 255)->nullable();
            $table->string('hinweistext', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('person_organisation', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('organisation_id')->constrained('organisationen')->cascadeOnDelete();
            $table->integer('art')->nullable()->comment('Katalog 17');
            $table->string('zusatz', 255)->nullable();
            $table->boolean('inaktuell')->default(false);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('person_beziehungen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('bezugsperson_id')->constrained('personen')->cascadeOnDelete();
            $table->integer('beziehung')->comment('Katalog 41: die Bezugsperson ist … der Person');
            $table->string('hinweistext', 255)->nullable();
            $table->boolean('inaktuell')->default(false);
            $table->date('inaktuell_seit')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['person_id', 'bezugsperson_id'], 'person_beziehungen_paar');
        });
    }

    public function down(): void
    {
        foreach (['person_beziehungen', 'person_organisation', 'gemeinde_jugendring', 'person_jugendring',
            'person_verband', 'person_gemeinde_aufgaben', 'person_gemeinde'] as $tabelle) {
            Schema::dropIfExists($tabelle);
        }
    }
};
