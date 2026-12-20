<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Wie in Munus 1 wählt eine Person je Option genau eine Auswahlmöglichkeit (Munus 1 speichert
 * FZO_Anzahl_pro_Person immer mit 1). Die Spalte bleibt für die Datenübernahme bestehen.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('freizeitoptionen')->where('anzahl_pro_person', '!=', 1)->update(['anzahl_pro_person' => 1]);
    }

    public function down(): void
    {
        // Nicht umkehrbar; die alte Anzahl ist nicht gespeichert.
    }
};
