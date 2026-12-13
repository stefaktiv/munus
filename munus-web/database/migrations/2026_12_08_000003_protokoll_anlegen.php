<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Protokoll der Änderungen: wer wann welchen Datensatz angelegt, geändert oder gelöscht hat,
 * mit alten und neuen Werten. Besonders schutzwürdige und verschlüsselte Felder werden nur
 * als „geändert“ vermerkt, nie mit ihrem Inhalt.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('protokoll', function (Blueprint $table) {
            $table->id();
            $table->timestamp('zeitpunkt')->useCurrent()->index();
            $table->foreignId('benutzer_id')->nullable()->constrained('benutzer')->nullOnDelete();
            $table->string('aktion', 20);
            $table->string('tabelle', 64);
            $table->unsignedBigInteger('datensatz_id')->nullable();
            $table->json('aenderungen')->nullable();
            $table->string('hinweis', 255)->nullable();

            $table->index(['tabelle', 'datensatz_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('protokoll');
    }
};
