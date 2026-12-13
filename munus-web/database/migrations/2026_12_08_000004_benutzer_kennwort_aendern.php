<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Merker, dass der Benutzer sein Kennwort bei der nächsten Anmeldung ändern muss
 * (Startkennwort vom Admin).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('benutzer', function (Blueprint $table) {
            $table->boolean('kennwort_aendern')->default(false)->after('kennwort');
        });
    }

    public function down(): void
    {
        Schema::table('benutzer', function (Blueprint $table) {
            $table->dropColumn('kennwort_aendern');
        });
    }
};
