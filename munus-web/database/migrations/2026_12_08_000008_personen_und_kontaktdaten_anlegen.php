<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Personen und ihre Kontaktdaten (Munus 1: Personen, Adressen, Rufnummern, Emailadressen,
 * Konten mit den Zuordnungstabellen PersAdr, PersTel, PersEmail, PersKto).
 *
 * Adressen, Rufnummern, Mailadressen und Konten sind wie in Munus 1 eigene Datensätze; eine
 * Adresse kann also mehreren Inhabern gehören (z. B. einer Familie). Die Zuordnung steht in
 * <art>_inhaber mit inhaber_typ (person, gemeinde, verband, jugendring, organisation) und
 * inhaber_id; Freizeiten und weitere Bereiche kommen später ohne Umbau dazu. Die Spalten der
 * Zuordnung heißen anders als die des Kontaktdatums (zuordnung_hinweis statt hinweistext),
 * weil Formulare beide zusammen bearbeiten.
 *
 * Religion und Krankheiten werden verschlüsselt gespeichert (APP_KEY sichern!).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('personen', function (Blueprint $table) {
            $table->id();
            $table->string('nachname', 100);
            $table->string('vorname', 50)->nullable();
            $table->string('weitere_vornamen', 50)->nullable();
            $table->string('rufname', 50)->nullable()->comment('Munus 1: Nickname');
            $table->string('geburtsname', 50)->nullable();
            $table->date('geburtsdatum')->nullable();
            $table->string('geburtsort', 50)->nullable();
            $table->integer('geburtsland')->nullable()->comment('Katalog 10');
            $table->integer('geschlecht')->nullable()->comment('Katalog 23');
            $table->text('religion')->nullable()->comment('Katalog 11, verschlüsselt');
            $table->integer('profil')->nullable()->comment('Katalog 13');
            $table->text('krankheiten')->nullable()->comment('verschlüsselt');
            $table->string('hinweistext', 500)->nullable();
            $table->boolean('freizeitsperre')->default(false);
            $table->boolean('zwilling')->default(false);
            $table->boolean('geburtstag_im_kalender')->default(false);
            $table->boolean('anonymisiert')->default(false)->comment('Munus 1: Pers_Status 300');
            $table->zeitstempel();
            $table->bearbeiter();
            $table->geloeschtAm();

            $table->index(['nachname', 'vorname']);
            $table->index('geburtsdatum');
        });

        Schema::create('adressen', function (Blueprint $table) {
            $table->id();
            $table->string('strasse', 100)->nullable();
            $table->integer('hausnummer_von')->nullable();
            $table->integer('hausnummer_bis')->nullable();
            $table->string('hausnummer_zusatz', 10)->nullable()->comment('Munus 1: Buchstabe');
            $table->string('plz', 12)->nullable();
            $table->string('ort', 50)->nullable();
            $table->integer('land')->nullable()->comment('Katalog 10; Munus 1: Klartext');
            $table->string('zusatz', 150)->nullable();
            $table->boolean('aktuell')->default(true);
            $table->boolean('newslettersperre')->default(false);
            $table->string('bundesland_schluessel', 2)->nullable();
            $table->string('bundesland', 25)->nullable();
            $table->string('regierungsbezirk_schluessel', 3)->nullable();
            $table->string('regierungsbezirk', 50)->nullable();
            $table->string('kreis_schluessel', 5)->nullable();
            $table->string('kreis', 50)->nullable();
            $table->string('kommune_schluessel', 15)->nullable()->comment('Munus 1: Adr_Gemeinde_Schlüssel');
            $table->string('kommune', 50)->nullable();
            $table->string('quelle', 100)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->index(['plz', 'ort']);
        });

        Schema::create('rufnummern', function (Blueprint $table) {
            $table->id();
            $table->string('landesvorwahl', 10)->nullable();
            $table->string('vorwahl', 10)->nullable();
            $table->string('rufnummer', 20)->nullable();
            $table->string('durchwahl', 10)->nullable();
            $table->boolean('dienstlich')->default(false);
            $table->boolean('privat')->default(false);
            $table->boolean('mobil')->default(false)->comment('Munus 1: Handy');
            $table->boolean('fax')->default(false);
            $table->boolean('aktuell')->default(true);
            $table->string('hinweistext', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('emailadressen', function (Blueprint $table) {
            $table->id();
            $table->string('adresse', 255);
            $table->boolean('dienstlich')->default(false);
            $table->boolean('privat')->default(false);
            $table->boolean('verbandsadresse')->default(false)->comment('Munus 1: Email_VER');
            $table->boolean('aktuell')->default(true);
            $table->boolean('newslettersperre')->default(false);
            $table->boolean('sperre_mitarbeiteraktualisierung')->default(false);
            $table->boolean('sperre_geburtstagsmails')->default(false);
            $table->string('hinweistext', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->index('adresse');
        });

        Schema::create('konten', function (Blueprint $table) {
            $table->id();
            $table->string('inhaber', 100)->nullable()->comment('Name des Kontoinhabers');
            $table->string('iban', 50)->nullable();
            $table->string('bic', 20)->nullable();
            $table->string('bank', 100)->nullable();
            $table->string('bank_ort', 100)->nullable();
            $table->string('bank_region', 50)->nullable();
            $table->string('kontonummer', 50)->nullable()->comment('alt, vor IBAN');
            $table->string('blz', 10)->nullable()->comment('alt, vor IBAN');
            $table->boolean('barkonto')->default(false);
            $table->boolean('onlinebanking')->default(false);
            $table->boolean('aktuell')->default(true);
            $table->string('zusatz', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });

        foreach (['adresse' => 'adressen', 'rufnummer' => 'rufnummern', 'emailadresse' => 'emailadressen', 'konto' => 'konten'] as $art => $tabelle) {
            Schema::create("{$art}_inhaber", function (Blueprint $table) use ($art, $tabelle) {
                $table->id();
                $table->foreignId("{$art}_id")->constrained($tabelle)->cascadeOnDelete();
                $table->string('inhaber_typ', 30);
                $table->unsignedBigInteger('inhaber_id');
                $table->string('zuordnung_quelle', 50)->nullable();
                $table->string('zuordnung_hinweis', 255)->nullable();
                $table->boolean('inaktuell')->default(false);
                $table->timestamp('inaktuell_seit')->nullable();
                $table->zeitstempel();
                $table->bearbeiter();

                $table->index(['inhaber_typ', 'inhaber_id'], "{$art}_inhaber_inhaber");
                $table->unique(["{$art}_id", 'inhaber_typ', 'inhaber_id'], "{$art}_inhaber_eindeutig");
            });
        }
    }

    public function down(): void
    {
        foreach (['konto', 'emailadresse', 'rufnummer', 'adresse'] as $art) {
            Schema::dropIfExists("{$art}_inhaber");
        }
        foreach (['konten', 'emailadressen', 'rufnummern', 'adressen', 'personen'] as $tabelle) {
            Schema::dropIfExists($tabelle);
        }
    }
};
