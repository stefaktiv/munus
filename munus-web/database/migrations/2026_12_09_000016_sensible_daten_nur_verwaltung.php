<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Krankheiten (Recht „personen.sensibel“) sehen nur noch Benutzer mit der Rolle „verwaltung“.
 * Migration 000009 hatte das Recht zunächst allen Rollen gegeben. Wer es weiter braucht, bekommt
 * es als Einzelrecht oder über eine eigene Rolle.
 */
return new class extends Migration
{
    private const ROLLEN = ['mitarbeiter', 'kassierer', 'nur_lesen'];

    public function up(): void
    {
        $recht = DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', 'personen.sensibel')->value('id');
        $rollen = DB::table('katalogwerte')->where('katalog', 48)->whereIn('kuerzel', self::ROLLEN)->pluck('id');

        if ($recht !== null) {
            DB::table('rolle_recht')->where('recht_id', $recht)->whereIn('rolle_id', $rollen)->delete();
        }
    }

    public function down(): void
    {
        $recht = DB::table('katalogwerte')->where('katalog', 47)->where('kuerzel', 'personen.sensibel')->value('id');
        if ($recht === null) {
            return;
        }
        foreach (DB::table('katalogwerte')->where('katalog', 48)->whereIn('kuerzel', self::ROLLEN)->pluck('id') as $rolle) {
            DB::table('rolle_recht')->insertOrIgnore(['rolle_id' => $rolle, 'recht_id' => $recht]);
        }
    }
};
