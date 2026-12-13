<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Zweite Ausbaustufe, Schritt 4: Führungszeugnisse und Qualifikationen (Munus 1:
 * Führungszeugnisse, Qualifikationen).
 *
 * Führungszeugnisse: gespeichert wird nur, was § 72a Abs. 5 SGB VIII erlaubt: dass Einsicht
 * genommen wurde, das Datum des Führungszeugnisses und ob eine Verurteilung nach § 72a Abs. 1
 * eingetragen ist. „Ohne Einträge“ aus Munus 1 entfällt deshalb. Angaben zur Einsicht und die
 * Verurteilung stehen verschlüsselt in der Datenbank. Gelöscht wird endgültig (ohne
 * geloescht_am), drei Monate nach Ende der Tätigkeit.
 *
 * Freizeiten: fuehrungszeugnis_erforderlich darf leer sein („noch offen“), bis ein Benutzer
 * mit dem Recht „Führungszeugnisse schreiben“ entschieden hat. Bei Anmeldungen kann ein
 * Mitarbeiter für eine Freizeit vom Führungszeugnis befreit werden.
 *
 * Nicht übernommen: ZFÜZ_ID und ZQF_ID (Zentraldatei), FÜZ_Status und QF_Status (in Munus 1
 * ohne Bedeutung), QF_beschränkte_Gültigkeit (ergibt sich aus gueltig_bis).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->boolean('fuehrungszeugnis_erforderlich')->nullable()->default(null)->comment('leer = noch nicht entschieden')->change();
        });

        Schema::table('anmeldungen', function (Blueprint $table) {
            $table->boolean('fuehrungszeugnis_befreit')->default(false)->after('aufgaben');
        });

        Schema::create('fuehrungszeugnisse', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->foreignId('verband_id')->nullable()->constrained('verbaende')->nullOnDelete();
            $table->date('ausgestellt_am');
            $table->date('eingesehen_am')->nullable();
            $table->text('eingesehen_durch')->nullable()->comment('verschlüsselt');
            $table->text('verurteilung')->nullable()->comment('verschlüsselt: Verurteilung nach § 72a Abs. 1 SGB VIII');
            $table->date('taetig_bis')->nullable()->comment('Ende der Tätigkeit, falls nicht aus den Freizeiten ersichtlich');
            $table->text('hinweistext')->nullable()->comment('verschlüsselt');
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('qualifikationen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();
            $table->integer('art')->comment('Katalog 18');
            $table->integer('stufe')->nullable()->comment('Katalog 19');
            $table->foreignId('verband_id')->nullable()->constrained('verbaende')->nullOnDelete();
            $table->foreignId('freizeit_id')->nullable()->constrained('freizeiten')->nullOnDelete()->comment('erworben bei');
            $table->date('gueltig_von')->nullable();
            $table->date('gueltig_bis')->nullable();
            $table->string('hinweistext', 255)->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('qualifikationen');
        Schema::dropIfExists('fuehrungszeugnisse');
        Schema::table('anmeldungen', fn (Blueprint $table) => $table->dropColumn('fuehrungszeugnis_befreit'));
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->boolean('fuehrungszeugnis_erforderlich')->nullable(false)->default(false)->change();
        });
    }
};
