<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Mahnungen in zwei Stufen an der Anmeldung (Munus 1: PersFZ_Zahlung_angemahnt und
 * PersFZ_Datum_Mahnung, dort nur eine Stufe) und Kopie einer Mail an einen zweiten Empfänger
 * (Bestätigungen in Kopie an den Gruppenleiter).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('anmeldungen', function (Blueprint $table) {
            $table->unsignedTinyInteger('mahnstufe')->default(0)->after('elternbestaetigung_angefordert_am');
            $table->date('angemahnt_am')->nullable()->after('mahnstufe');
        });
        Schema::table('mailversand_empfaenger', function (Blueprint $table) {
            $table->string('kopie_an', 255)->nullable()->after('adresse');
        });
    }

    public function down(): void
    {
        Schema::table('mailversand_empfaenger', fn (Blueprint $table) => $table->dropColumn('kopie_an'));
        Schema::table('anmeldungen', fn (Blueprint $table) => $table->dropColumn(['mahnstufe', 'angemahnt_am']));
    }
};
