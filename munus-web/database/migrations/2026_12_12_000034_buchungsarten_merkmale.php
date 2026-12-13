<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Merkmale der Buchungsarten berichtigt (12.12.2026): „Ausgabe geplant“ (134) ist wie
 * „Einnahme geplant“ (34) auch bei Freizeiten wählbar; „Rabatt auf Mitarbeitergebühren“ (155)
 * gehört zur Zielgruppe Mitarbeiter (in Munus 1 stand 1, angeboten wurde 155 aber nur
 * Mitarbeitern).
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('buchungsarten')->where('id', 134)->update(['bei_freizeit' => true]);
        DB::table('buchungsarten')->where('id', 155)->update(['zielgruppe' => 4]);
    }

    public function down(): void
    {
        DB::table('buchungsarten')->where('id', 134)->update(['bei_freizeit' => false]);
        DB::table('buchungsarten')->where('id', 155)->update(['zielgruppe' => 1]);
    }
};
