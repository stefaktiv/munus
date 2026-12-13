<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Benutzer der Anwendung (Mitarbeiter in der Verwaltung) sowie die Laravel-internen
 * Tabellen für Kennwort-Rücksetzungen und Sitzungen. Die Spalten der beiden internen
 * Tabellen gibt Laravel vor.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('benutzer', function (Blueprint $table) {
            $table->id();
            $table->string('vorname', 50);
            $table->string('nachname', 100);
            $table->string('emailadresse', 150)->unique();
            $table->timestamp('emailadresse_bestaetigt_am')->nullable();
            $table->string('kennwort');
            $table->string('angemeldet_bleiben_token', 100)->nullable();
            $table->boolean('aktiv')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('kennwort_ruecksetzungen', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });

        Schema::create('sitzungen', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->foreignId('user_id')->nullable()->index();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->longText('payload');
            $table->integer('last_activity')->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sitzungen');
        Schema::dropIfExists('kennwort_ruecksetzungen');
        Schema::dropIfExists('benutzer');
    }
};
