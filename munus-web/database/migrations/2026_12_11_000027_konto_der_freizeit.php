<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Konto der Freizeit (Munus 1: FZ_separates_Konto mit eigenem Konto in den Kontaktdaten der
 * Freizeit). Ist es gesetzt, steht es auf Bestätigungen und im GiroCode; sonst gilt das
 * Standardkonto des Verbands aus den Einstellungen.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->foreignId('konto_id')->nullable()->after('preis_hinweis')
                ->comment('Konto für Zahlungen; leer = Standardkonto des Verbands')->constrained('konten')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('freizeiten', function (Blueprint $table) {
            $table->dropConstrainedForeignId('konto_id');
        });
    }
};
