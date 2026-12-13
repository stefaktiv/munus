<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Herkunft übernommener Einträge: Führungszeugnisse und Qualifikationen, die aus der
 * Zentraldatei kommen, nennen den Verband, von dem sie stammen. Sie werden nicht wieder in die
 * Zentraldatei gemeldet (Munus 1: LogFÜZ_Art 8, kopierte Qualifikationen).
 */
return new class extends Migration
{
    public function up(): void
    {
        foreach (['fuehrungszeugnisse', 'qualifikationen'] as $tabelle) {
            Schema::table($tabelle, function (Blueprint $table) {
                $table->string('aus_zentraldatei', 150)->nullable()->after('hinweistext')->comment('Verband, von dem der Eintrag übernommen wurde');
            });
        }
    }

    public function down(): void
    {
        foreach (['fuehrungszeugnisse', 'qualifikationen'] as $tabelle) {
            Schema::table($tabelle, fn (Blueprint $table) => $table->dropColumn('aus_zentraldatei'));
        }
    }
};
