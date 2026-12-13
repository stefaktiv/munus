<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Dritte Ausbaustufe, Buchhaltung Schritt 7: Anfangsbestand eines Finanzkontos als besonderer
 * Umsatz. Er ist der früheste Umsatz des Kontos, wird nicht verbucht
 * und erscheint weder in der EÜR noch in den Prüflisten. Je Konto gibt es höchstens einen.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('umsaetze', function (Blueprint $table) {
            $table->boolean('anfangsbestand')->default(false)->after('betrag')
                ->comment('Anfangsbestand beim Start mit Munus; wird nicht verbucht');
        });
    }

    public function down(): void
    {
        Schema::table('umsaetze', function (Blueprint $table) {
            $table->dropColumn('anfangsbestand');
        });
    }
};
