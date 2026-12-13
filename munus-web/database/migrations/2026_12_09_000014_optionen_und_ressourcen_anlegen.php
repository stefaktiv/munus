<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Zweite Ausbaustufe, Schritt 3: Optionen und Ressourcen einer Freizeit (Munus 1:
 * Freizeitoptionen, Ressourcen, PersFZRes).
 *
 * Eine Ressource ist entweder eine Gruppe der Freizeit (Kategorie 100, ohne Option) oder eine
 * Auswahlmöglichkeit einer Option (Kategorie 200), z. B. Option „Zimmerwunsch“ mit den
 * Auswahlmöglichkeiten „Einzelzimmer“ und „Doppelzimmer“. Katalog 4 legt fest, für wen eine
 * Ressource gedacht ist, Katalog 28 die Kategorie.
 *
 * Noch nicht enthalten: Felder der Onlinekomponente (Online, Anzahl der Felder, oberste
 * Auswahl als Standard, Zugangscode, Onlinekomponente sperren). Res_Buchung und
 * Res_Buchung_Betrag werden zu „aufpreis“; die Buchung selbst folgt mit der Buchhaltung.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('freizeitoptionen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('freizeit_id')->constrained('freizeiten')->cascadeOnDelete();
            $table->string('titel', 255);
            $table->string('beschreibung', 255)->nullable();
            $table->unsignedSmallInteger('anzahl_pro_person')->default(1)->comment('Wie viele Auswahlmöglichkeiten eine Person wählen darf');
            $table->boolean('vorlage')->default(false)->comment('Lässt sich in andere Freizeiten übernehmen');
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('ressourcen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('freizeit_id')->constrained('freizeiten')->cascadeOnDelete();
            $table->foreignId('freizeitoption_id')->nullable()->constrained('freizeitoptionen')->cascadeOnDelete();
            $table->integer('kategorie')->default(200)->comment('Katalog 28: 100 Gruppe, 200 Auswahlmöglichkeit');
            $table->string('titel', 250);
            $table->string('beschreibung', 255)->nullable();
            $table->integer('sortierung')->default(0);
            $table->integer('zielgruppe')->default(7)->comment('Katalog 4');
            $table->unsignedInteger('max_gesamt')->nullable();
            $table->boolean('geschlecht_egal')->default(true);
            $table->unsignedInteger('max_maennlich')->nullable();
            $table->unsignedInteger('max_weiblich')->nullable();
            $table->boolean('nur_maennlich')->default(false);
            $table->boolean('nur_weiblich')->default(false);
            $table->foreignId('person_id')->nullable()->constrained('personen')->nullOnDelete()->comment('Gruppenleiter');
            $table->foreignId('gemeinde_id')->nullable()->constrained('gemeinden')->nullOnDelete();
            $table->decimal('aufpreis', 10, 2)->default(0);
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();

            $table->index(['freizeit_id', 'kategorie']);
        });

        Schema::create('anmeldung_ressource', function (Blueprint $table) {
            $table->id();
            $table->foreignId('anmeldung_id')->constrained('anmeldungen')->cascadeOnDelete();
            $table->foreignId('ressource_id')->constrained('ressourcen')->cascadeOnDelete();
            $table->string('hinweistext', 255)->nullable();
            $table->boolean('inaktuell')->default(false);
            $table->date('inaktuell_seit')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['anmeldung_id', 'ressource_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('anmeldung_ressource');
        Schema::dropIfExists('ressourcen');
        Schema::dropIfExists('freizeitoptionen');
    }
};
