<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Passkeys der Benutzer (Windows Hello, Fingerabdruck, Handy): je Passkey die Kennung und der
 * öffentliche Schlüssel samt Zähler. Biometrische Daten verlassen das Gerät nie. Munus 1 kannte
 * keine Passkeys; eine Datenübernahme entfällt.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('zugangsschluessel', function (Blueprint $table) {
            $table->id();
            $table->foreignId('benutzer_id')->constrained('benutzer')->cascadeOnDelete();
            $table->string('bezeichnung', 100);
            $table->string('kennung', 255)->unique()->comment('Kennung des Passkeys (base64url)');
            $table->text('daten')->comment('Öffentlicher Schlüssel, Zähler und Merkmale (JSON)');
            $table->timestamp('zuletzt_genutzt_am')->nullable();
            $table->zeitstempel();
            $table->bearbeiter();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('zugangsschluessel');
    }
};
