<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Stufe A3 und A4 der Onlinekomponente.
 *
 * - onlineanmeldungen: Eingangskorb der abgeholten Anmeldungen (Munus 1: Tabelle XML). Ein Eintrag
 *   wird gelöscht, sobald die Anmeldung übernommen oder verworfen ist. Die Religion wird
 *   verschlüsselt gespeichert; IP-Adresse und Browser werden nicht übernommen.
 * - anmeldungen: Code des Bestätigungslinks und Zeitpunkt der Rückmeldung (Munus 1: PersFZ_Link_ZC,
 *   PersFZ_Link_bestätigt). Die IP-Adresse wird nicht gespeichert.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('onlineanmeldungen', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('online_id')->comment('Anmeldung_ID der Onlinekomponente');
            $table->string('online_code', 32)->nullable()->comment('Anmeldung_ZC der Onlinekomponente');
            $table->unsignedBigInteger('online_freizeit_id')->nullable()->comment('FZ_ID wie gemeldet');
            $table->foreignId('freizeit_id')->nullable()->constrained('freizeiten')->nullOnDelete();
            $table->integer('status')->default(100)->comment('Katalog 3 wie anmeldungen.status');
            $table->string('nachname', 100);
            $table->string('vorname', 50)->nullable();
            $table->date('geburtsdatum')->nullable();
            $table->integer('geschlecht')->nullable()->comment('Katalog 23');
            $table->text('religion')->nullable()->comment('Katalog 11, verschlüsselt');
            $table->string('strasse', 100)->nullable();
            $table->integer('hausnummer_von')->nullable();
            $table->integer('hausnummer_bis')->nullable();
            $table->string('hausnummer_zusatz', 10)->nullable();
            $table->string('adresszusatz', 150)->nullable();
            $table->string('plz', 12)->nullable();
            $table->string('ort', 50)->nullable();
            $table->string('emailadresse', 255)->nullable();
            foreach (['telefon', 'handy', 'fax'] as $art) {
                $table->string($art.'_landesvorwahl', 10)->nullable();
                $table->string($art.'_vorwahl', 10)->nullable();
                $table->string($art.'_rufnummer', 20)->nullable();
            }
            $table->string('hinweis', 255)->nullable()->comment('Anmeldung_Zusatz');
            $table->integer('aufmerksam')->nullable()->comment('Katalog 44');
            $table->string('quelle', 255)->nullable();
            $table->string('gruppe', 100)->nullable()->comment('Titel der Gruppe');
            $table->unsignedBigInteger('gruppe_online_id')->nullable()->comment('Res_ID_intern der Onlinekomponente');
            $table->unsignedBigInteger('gruppe_ressource_id')->nullable()->comment('Res_ID: Gruppe der Verwaltung');
            $table->string('gruppe_code', 50)->nullable()->comment('Zugangscode der Gruppe');
            $table->boolean('gruppenleiter')->default(false);
            $table->unsignedBigInteger('gruppenleiter_online_id')->nullable()->comment('Anmeldung_ID des Gruppenleiters');
            $table->boolean('geschwisterrabatt')->default(false);
            $table->json('optionsfelder')->nullable()->comment('Liste aus Beschreibung und Wert');
            $table->json('optionen')->nullable()->comment('Gewählte Freizeitoptionen');
            $table->dateTime('angemeldet_am')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->index('online_id');
        });

        Schema::table('anmeldungen', function (Blueprint $table) {
            $table->string('bestaetigungscode', 32)->nullable()->after('elternbestaetigung_angefordert_am')
                ->comment('Code des Bestätigungslinks');
            $table->dateTime('empfang_bestaetigt_am')->nullable()->after('bestaetigungscode')
                ->comment('Bestätigungslink angeklickt');
        });
    }

    public function down(): void
    {
        Schema::table('anmeldungen', function (Blueprint $table) {
            $table->dropColumn(['bestaetigungscode', 'empfang_bestaetigt_am']);
        });
        Schema::dropIfExists('onlineanmeldungen');
    }
};
