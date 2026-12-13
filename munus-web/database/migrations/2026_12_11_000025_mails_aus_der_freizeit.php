<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Versand, Schritt 4: Mails aus der Freizeit (Munus 1: Liste 50 und die übrigen Freizeitlisten
 * an den Freizeitleiter, Bericht 304 „Führungszeugnis anfordern“).
 *
 * - Anlass des Versands (Serienmail, Freizeit, Führungszeugnis) und die Freizeit, um die es geht.
 * - Anhänge können zu einem einzelnen Empfänger gehören (persönliches Anschreiben).
 * - Funktion und Unterschrift (Bild, verschlüsselt) des Benutzers für Anschreiben.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('mailversaende', function (Blueprint $table) {
            $table->string('anlass', 20)->default('serienmail')->after('benutzer_id')->comment('serienmail, freizeit oder fuehrungszeugnis');
            $table->foreignId('freizeit_id')->nullable()->after('anlass')->constrained('freizeiten')->nullOnDelete();
            $table->index('anlass');
        });

        Schema::table('mailversand_anhaenge', function (Blueprint $table) {
            $table->foreignId('mailversand_empfaenger_id')->nullable()->after('mailversand_id')
                ->comment('Nur für diesen Empfänger, sonst für alle')->constrained('mailversand_empfaenger')->cascadeOnDelete();
        });

        Schema::table('benutzer', function (Blueprint $table) {
            $table->string('funktion', 100)->nullable()->comment('z. B. Geschäftsführer, für Anschreiben');
            $table->longText('unterschrift')->nullable()->comment('Bild der Unterschrift, verschlüsselt');
        });
    }

    public function down(): void
    {
        Schema::table('benutzer', function (Blueprint $table) {
            $table->dropColumn(['funktion', 'unterschrift']);
        });
        Schema::table('mailversand_anhaenge', function (Blueprint $table) {
            $table->dropConstrainedForeignId('mailversand_empfaenger_id');
        });
        Schema::table('mailversaende', function (Blueprint $table) {
            $table->dropIndex(['anlass']);
            $table->dropConstrainedForeignId('freizeit_id');
            $table->dropColumn('anlass');
        });
    }
};
