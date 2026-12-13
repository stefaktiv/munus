<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Rückmeldungen der Gemeindemitarbeiter (Munus 1: PersGmd_Link_* und PersGmd_XML). Munus lädt die
 * Angaben einer Person in einer Gemeinde mit einem Zugangscode hoch und schickt ihr Links; ihre
 * Antwort (aktuell, geändert, arbeitet nicht mehr mit) kommt beim Abholen in diese Tabelle.
 * Änderungen werden erst nach Prüfung übernommen; danach werden die gemeldeten Daten gelöscht.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('person_gemeinde', function (Blueprint $table) {
            $table->string('rueckmeldecode', 64)->nullable()->comment('Zugangscode des laufenden Rückmeldelinks');
            $table->dateTime('aktualisierung_angefragt_am')->nullable();
            $table->date('aktualisierung_bestaetigt_am')->nullable();
        });

        Schema::create('mitarbeiterrueckmeldungen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('person_gemeinde_id')->constrained('person_gemeinde')->cascadeOnDelete();
            $table->unsignedBigInteger('online_id')->comment('Munus 1: GM_ID');
            $table->unsignedTinyInteger('status')->comment('1 aktuell, 2 geändert, 3 arbeitet nicht mehr mit, 4 keine Rückmeldung');
            $table->string('stand', 20)->comment('offen, uebernommen, verworfen, erledigt');
            $table->date('rueckgemeldet_am')->nullable();
            $table->text('daten')->nullable()->comment('gemeldete Angaben, verschlüsselt; nach dem Erledigen gelöscht');
            $table->string('ergebnis', 1000)->nullable();
            $table->dateTime('erledigt_am')->nullable();
            $table->foreignId('erledigt_von')->nullable()->constrained('benutzer')->nullOnDelete();
            $table->zeitstempel();
            $table->bearbeiter();
            $table->index(['stand', 'id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('mitarbeiterrueckmeldungen');
        Schema::table('person_gemeinde', function (Blueprint $table) {
            $table->dropColumn(['rueckmeldecode', 'aktualisierung_angefragt_am', 'aktualisierung_bestaetigt_am']);
        });
    }
};
