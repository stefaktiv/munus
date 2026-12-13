<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Zweite Ausbaustufe, Schritt 1: Freizeiten (Munus 1: Freizeiten, FZVER).
 *
 * Noch nicht enthalten sind die Felder der Onlinekomponente (FZ_online_…), der Buchhaltung
 * (Buchungskonten, separates Konto) und die geforderte Qualifikation; sie kommen mit den
 * jeweiligen Ausbaustufen. „Weitere Veranstalter“ ergibt sich aus freizeit_verband.
 *
 * Außerdem entfällt personen.profil (Munus 1: Pers_Profil), ersetzt durch personen.reiter.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('freizeiten', function (Blueprint $table) {
            $table->id();
            $table->string('titel', 255);
            $table->string('titel_zusatz', 255)->nullable();
            $table->string('titel_geschlecht', 50)->nullable()->comment('z. B. „für Mädchen“');
            $table->integer('art')->nullable()->comment('Katalog 2');
            $table->integer('status')->default(1)->comment('Katalog 25');
            $table->foreignId('verband_id')->nullable()->constrained('verbaende')->nullOnDelete()->comment('Veranstalter');

            $table->dateTime('beginn')->nullable();
            $table->dateTime('ende')->nullable();
            $table->date('anmeldeschluss')->nullable();
            $table->string('ort', 50)->nullable();
            $table->integer('land')->nullable()->comment('Katalog 10; Munus 1: Klartext');
            $table->string('abfahrtsort', 100)->nullable();
            $table->string('anreise', 100)->nullable();

            $table->string('altersgruppe', 50)->nullable();
            $table->unsignedTinyInteger('alter_min')->nullable();
            $table->unsignedTinyInteger('alter_max')->nullable();
            $table->unsignedSmallInteger('teilnehmer_min')->nullable();
            $table->unsignedSmallInteger('teilnehmer_max')->nullable();
            $table->boolean('geschlecht_egal')->default(true)->comment('sonst Höchstzahlen je Geschlecht');
            $table->unsignedSmallInteger('teilnehmer_max_maennlich')->nullable();
            $table->unsignedSmallInteger('teilnehmer_max_weiblich')->nullable();

            $table->decimal('preis', 10, 2)->default(0);
            $table->decimal('anzahlung', 10, 2)->default(0);
            $table->decimal('mitarbeiterpreis', 10, 2)->default(0);
            $table->boolean('fruehbucherrabatt')->default(false);
            $table->date('fruehbucherrabatt_bis')->nullable();
            $table->decimal('fruehbucherpreis', 10, 2)->nullable();
            $table->boolean('gruppenrabatt')->default(false);
            $table->decimal('gruppenpreis', 10, 2)->nullable();
            $table->string('preis_hinweis', 255)->nullable()->comment('Munus 1: FZ_Preis_Info');

            $table->string('leitung', 100)->nullable();
            $table->text('beschreibung')->nullable();
            $table->string('leistungen', 255)->nullable();
            $table->string('leistungen_extern', 255)->nullable()->comment('nicht im Preis enthalten');

            $table->integer('bestaetigungsart')->nullable()->comment('Katalog 5');
            $table->integer('logo')->nullable()->comment('Katalog 26');
            $table->integer('veroeffentlichung')->nullable()->comment('Katalog 27; Munus 1: FZ_Profil');
            $table->boolean('gruppen')->default(false)->comment('Teilnehmer werden in Gruppen eingeteilt');
            $table->boolean('schwimmbadbesuch')->default(true);
            $table->boolean('fuehrungszeugnis_erforderlich')->default(false);

            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();

            $table->index('beginn');
            $table->index('titel');
        });

        Schema::create('freizeit_verband', function (Blueprint $table) {
            $table->id();
            $table->foreignId('freizeit_id')->constrained('freizeiten')->cascadeOnDelete();
            $table->foreignId('verband_id')->constrained('verbaende')->cascadeOnDelete();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['freizeit_id', 'verband_id']);
        });

        Schema::table('personen', function (Blueprint $table) {
            $table->dropColumn('profil');
        });
    }

    public function down(): void
    {
        Schema::table('personen', function (Blueprint $table) {
            $table->integer('profil')->nullable()->after('religion')->comment('Katalog 13');
        });
        Schema::dropIfExists('freizeit_verband');
        Schema::dropIfExists('freizeiten');
    }
};
