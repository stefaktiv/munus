<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Tabellen der Zentraldatei (Munus 1: Datenbank „Zentraldateien“). Personen erscheinen nur als
 * Prüfsummen (HMAC-SHA-256) aus Nachname, Vorname und Geburtsdatum, in drei Stufen wie in
 * Munus 1. Läuft auf der Verbindung „zentraldatei“: php artisan munus:zentraldatei --einrichten
 */
return new class extends Migration
{
    protected $connection = 'zentraldatei';

    public function up(): void
    {
        Schema::connection('zentraldatei')->create('zentral_verbaende', function (Blueprint $table) {
            $table->id();
            $table->string('kennung', 50)->unique();
            $table->string('name', 150);
            $table->timestamp('angelegt_am')->nullable();
            $table->timestamp('geaendert_am')->nullable();
        });

        foreach (['zentral_fuehrungszeugnisse', 'zentral_qualifikationen'] as $tabelle) {
            Schema::connection('zentraldatei')->create($tabelle, function (Blueprint $table) use ($tabelle) {
                $table->id();
                $table->string('verband_kennung', 50);
                $table->unsignedBigInteger('lokale_id')->comment('ID in der Datenbank des Verbands');
                $table->char('pruefsumme_voll', 64)->nullable()->comment('Nachname, Vorname, Geburtsdatum');
                $table->char('pruefsumme_ohne_vorname', 64)->nullable()->comment('Nachname, Geburtsdatum');
                $table->char('pruefsumme_namen', 64)->comment('Nachname, Vorname');
                if ($tabelle === 'zentral_fuehrungszeugnisse') {
                    $table->date('ausgestellt_am');
                    $table->date('eingesehen_am')->nullable();
                } else {
                    $table->string('art', 100)->comment('Klartext aus Katalog 18');
                    $table->string('stufe', 100)->nullable()->comment('Klartext aus Katalog 19');
                    $table->date('gueltig_von')->nullable();
                    $table->date('gueltig_bis')->nullable();
                }
                $table->timestamp('angelegt_am')->nullable();
                $table->timestamp('geaendert_am')->nullable();

                $table->unique(['verband_kennung', 'lokale_id']);
                $table->index('pruefsumme_voll');
                $table->index('pruefsumme_ohne_vorname');
                $table->index('pruefsumme_namen');
            });
        }
    }

    public function down(): void
    {
        foreach (['zentral_qualifikationen', 'zentral_fuehrungszeugnisse', 'zentral_verbaende'] as $tabelle) {
            Schema::connection('zentraldatei')->dropIfExists($tabelle);
        }
    }
};
