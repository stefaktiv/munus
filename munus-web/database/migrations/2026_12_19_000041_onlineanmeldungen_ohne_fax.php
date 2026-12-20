<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Die Onlineanmeldung fragt keine Faxnummer mehr ab; der Eingangskorb braucht die Spalten nicht.
 * Bei den Rufnummern einer Person lässt sich eine Faxnummer weiterhin erfassen.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('onlineanmeldungen', function (Blueprint $table) {
            $table->dropColumn(['fax_landesvorwahl', 'fax_vorwahl', 'fax_rufnummer']);
        });
    }

    public function down(): void
    {
        Schema::table('onlineanmeldungen', function (Blueprint $table) {
            $table->string('fax_landesvorwahl', 10)->nullable()->after('handy_rufnummer');
            $table->string('fax_vorwahl', 10)->nullable()->after('fax_landesvorwahl');
            $table->string('fax_rufnummer', 20)->nullable()->after('fax_vorwahl');
        });
    }
};
