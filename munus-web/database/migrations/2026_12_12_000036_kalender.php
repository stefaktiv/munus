<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Kalender (Munus 1: Kalender, KalAusnahme, KalVerknüpfung). Einträge mit Typ (Katalog 45),
 * auf Wunsch als Serie nach Katalog 46 wie in Outlook. Ausnahmen sind ausgefallene oder als
 * Einzeltermin herausgelöste Termine einer Serie. Einträge werden mit Personen verknüpft.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('kalendereintraege', function (Blueprint $table) {
            $table->id();
            $table->string('uid', 255)->nullable()->comment('Kennung aus einem Import (ICS, Outlook), verhindert doppelte Termine');
            $table->string('titel', 100);
            $table->unsignedSmallInteger('typ')->nullable()->comment('Katalog 45');
            $table->string('ort', 255)->nullable();
            $table->date('beginn_datum');
            $table->time('beginn_zeit')->nullable();
            $table->date('ende_datum')->nullable();
            $table->time('ende_zeit')->nullable();
            $table->boolean('ganztaegig')->default(false);
            $table->boolean('unscharf')->default(false)->comment('irgendwann zwischen Beginn und Ende');
            $table->boolean('serie')->default(false);
            $table->unsignedSmallInteger('serienmuster')->nullable()->comment('Katalog 46');
            $table->unsignedSmallInteger('serie_intervall')->nullable()->comment('alle n Tage, Wochen, Monate oder Jahre');
            $table->unsignedTinyInteger('serie_wochentage')->nullable()->comment('Summe: So 1, Mo 2, Di 4, Mi 8, Do 16, Fr 32, Sa 64');
            $table->unsignedTinyInteger('serie_tag')->nullable()->comment('Tag im Monat');
            $table->unsignedTinyInteger('serie_monat')->nullable();
            $table->unsignedTinyInteger('serie_instanz')->nullable()->comment('1. bis 4., 5 = letzter Wochentag im Monat');
            $table->unsignedSmallInteger('serie_anzahl')->nullable()->comment('Serie endet nach so vielen Terminen');
            $table->date('serie_ende')->nullable()->comment('letzter möglicher Termin; bei einer Anzahl berechnet');
            $table->text('beschreibung')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();

            $table->index('beginn_datum');
            $table->index('uid');
        });

        Schema::create('kalender_ausnahmen', function (Blueprint $table) {
            $table->id();
            $table->foreignId('kalendereintrag_id')->constrained('kalendereintraege')->cascadeOnDelete();
            $table->date('datum')->comment('Tag des ausgefallenen Termins');
            $table->foreignId('ersatz_id')->nullable()->constrained('kalendereintraege')->nullOnDelete()->comment('herausgelöster Einzeltermin');
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['kalendereintrag_id', 'datum']);
        });

        Schema::create('kalendereintrag_person', function (Blueprint $table) {
            $table->id();
            $table->foreignId('kalendereintrag_id')->constrained('kalendereintraege')->cascadeOnDelete();
            $table->foreignId('person_id')->constrained('personen')->cascadeOnDelete();

            $table->unique(['kalendereintrag_id', 'person_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kalendereintrag_person');
        Schema::dropIfExists('kalender_ausnahmen');
        Schema::dropIfExists('kalendereintraege');
    }
};
