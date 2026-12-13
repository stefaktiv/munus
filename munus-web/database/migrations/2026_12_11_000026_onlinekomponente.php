<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Onlinekomponente, Schritt A1+A2: Felder für die Onlineanmeldung und das Protokoll der
 * Abgleiche (Munus 1: FZ_online_…, FZO_Online, FZO_oberste_Auswahl_als_Standard, Res_Zugangscode, Res_Onlinekomponente_sperren,
 * Dokumentenspeicher, VER_Online_URL, VER_App_anzeigen).
 *
 * Abweichend von Munus 1: Ein Optionsfeld des Anmeldeformulars ist eingeschaltet, sobald es
 * eine Beschreibung hat (Munus 1: Kennzeichen und Beschreibung getrennt). FZO_Anzahl_Felder_online
 * entfällt: Das Formular bietet je Option genau eine Auswahl.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->boolean('online')->default(false)->comment('In der Onlinekomponente hinterlegt');
            $table->dateTime('online_am')->nullable()->comment('Zuletzt hochgeladen');
            $table->foreignId('online_von')->nullable()->comment('Benutzer')->constrained('benutzer')->nullOnDelete();
            $table->boolean('online_einzelanmeldung')->default(true)->comment('Anmeldung durch die Teilnehmer');
            $table->boolean('online_gruppenanmeldung')->default(false)->comment('Anmeldung durch Gruppenleiter');
            $table->boolean('online_gruppe')->default(false)->comment('Gruppe im Formular wählbar');
            $table->boolean('online_begleitpersonen')->default(false)->comment('Anmeldung auch als Begleitperson');
            $table->boolean('online_pflichtfelder_reduziert')->default(false);
            $table->boolean('online_geschwisterrabatt')->default(false);
            $table->boolean('online_fahrgemeinschaften')->default(false);
            $table->boolean('online_mail_verband')->default(true)->comment('Benachrichtigung an den Verband');
            $table->boolean('online_mail_teilnehmer')->default(true)->comment('Bestätigung an den Teilnehmer');
            foreach ([1, 2, 3] as $nummer) {
                $table->string('online_optionsfeld_'.$nummer, 100)->nullable()->comment('Beschreibung; leer = Feld nicht im Formular');
            }
            foreach ([1, 2, 3, 4, 5, 6] as $nummer) {
                $table->string('online_hinweis_'.$nummer, 255)->nullable();
            }
            $table->string('online_mitarbeitercode', 16)->nullable()->comment('Leer = keine Mitarbeiteranmeldung');
            $table->string('online_zugangscode', 32)->nullable()->comment('Für Teilnehmerlisten der Mitarbeiter');
            $table->string('online_adresse_extern', 255)->nullable()->comment('Eigene Anmeldeseite statt des Formulars');
        });

        Schema::table('freizeitoptionen', function (Blueprint $table) {
            $table->boolean('online')->default(true)->comment('Im Anmeldeformular');
            $table->boolean('oberste_auswahl_standard')->default(false);
        });

        Schema::table('ressourcen', function (Blueprint $table) {
            $table->string('zugangscode', 50)->nullable()->comment('Gruppen: Code für die Gruppenanmeldung');
            $table->boolean('online_gesperrt')->default(false)->comment('Nicht in die Onlinekomponente laden');
        });

        Schema::table('verbaende', function (Blueprint $table) {
            $table->string('online_adresse', 255)->nullable()->comment('Adresse der Onlinekomponente des Verbands');
            $table->boolean('in_app_anzeigen')->default(false)->comment('In der Verbandsliste der App');
        });

        Schema::create('freizeitdokumente', function (Blueprint $table) {
            $table->id();
            $table->foreignId('freizeit_id')->constrained('freizeiten')->cascadeOnDelete();
            $table->unsignedSmallInteger('zweck')->default(320)->comment('310 Titelbild, 311 weiteres Bild, 320 Flyer');
            $table->string('datei', 255)->comment('Pfad im privaten Speicher');
            $table->string('dateiname', 255);
            $table->unsignedInteger('groesse')->default(0);
            $table->string('hashwert', 64)->nullable()->comment('SHA-256 des Inhalts');
            $table->string('copyright', 255)->nullable();
            $table->string('copyright_link', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('online_abgleiche', function (Blueprint $table) {
            $table->id();
            $table->string('art', 30)->comment('verbindungstest, kataloge, freizeit, freizeit_entfernen, verbandsliste');
            $table->foreignId('freizeit_id')->nullable()->constrained('freizeiten')->nullOnDelete();
            $table->boolean('erfolgreich')->default(false);
            $table->unsignedInteger('anzahl')->default(0)->comment('Übertragene Datensätze');
            $table->text('meldung')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
            $table->index('angelegt_am');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('online_abgleiche');
        Schema::dropIfExists('freizeitdokumente');
        Schema::table('verbaende', function (Blueprint $table) {
            $table->dropColumn(['online_adresse', 'in_app_anzeigen']);
        });
        Schema::table('ressourcen', function (Blueprint $table) {
            $table->dropColumn(['zugangscode', 'online_gesperrt']);
        });
        Schema::table('freizeitoptionen', function (Blueprint $table) {
            $table->dropColumn(['online', 'oberste_auswahl_standard']);
        });
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->dropConstrainedForeignId('online_von');
            $table->dropColumn(['online', 'online_am', 'online_einzelanmeldung', 'online_gruppenanmeldung', 'online_gruppe',
                'online_begleitpersonen', 'online_pflichtfelder_reduziert', 'online_geschwisterrabatt',
                'online_fahrgemeinschaften', 'online_mail_verband', 'online_mail_teilnehmer',
                'online_optionsfeld_1', 'online_optionsfeld_2', 'online_optionsfeld_3',
                'online_hinweis_1', 'online_hinweis_2', 'online_hinweis_3', 'online_hinweis_4', 'online_hinweis_5', 'online_hinweis_6',
                'online_mitarbeitercode', 'online_zugangscode', 'online_adresse_extern']);
        });
    }
};
