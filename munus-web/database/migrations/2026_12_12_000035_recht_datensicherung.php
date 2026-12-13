<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Recht „Datensicherung“ (Munus 1: Komplettexport im Notfallmenü mit Superuser-Kennwort). Es ist
 * keiner Rolle zugeordnet und wird einzelnen Benutzern bewusst gegeben.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', 'daten.sichern')->exists()) {
            return;
        }
        $jetzt = now();
        DB::table('katalogwerte')->insert([
            'katalog' => 47, 'wert' => (int) DB::table('katalogwerte')->where('katalog', 47)->max('wert') + 1,
            'kuerzel' => 'daten.sichern', 'klartext' => 'Datensicherung',
            'beschreibung' => 'Alle Daten entschlüsselt als kennwortgeschützte ZIP-Datei herunterladen.',
            'nicht_loeschbar' => true, 'angelegt_am' => $jetzt, 'geaendert_am' => $jetzt,
        ]);
    }

    public function down(): void
    {
        DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', 'daten.sichern')->delete();
    }
};
