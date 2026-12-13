<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Newsletter und ihre Abos (Munus 1: Newsletter und EmailNL). Ein Abo gehört zu einer
 * Mailadresse, nicht zu einer Person: Wer sich über die Onlinekomponente anmeldet, muss in Munus
 * noch keine Person sein. Beendete Abos bleiben mit ihrem Ende erhalten.
 *
 * Versände als Newsletter (mailversaende.newsletter) erhalten in jeder Mail einen Abmeldelink.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('newsletter', function (Blueprint $table) {
            $table->id();
            $table->string('titel', 150);
            $table->text('beschreibung')->nullable();
            $table->boolean('aktuell')->default(true);
            $table->zeitstempel();
            $table->bearbeiter();
        });

        Schema::create('newsletterabos', function (Blueprint $table) {
            $table->id();
            $table->foreignId('newsletter_id')->constrained('newsletter')->cascadeOnDelete();
            $table->foreignId('emailadresse_id')->constrained('emailadressen')->cascadeOnDelete();
            $table->date('beginn')->nullable();
            $table->date('ende')->nullable();
            $table->string('quelle', 30)->default('manuell')->comment('manuell oder onlinekomponente');
            $table->zeitstempel();
            $table->bearbeiter();

            $table->unique(['newsletter_id', 'emailadresse_id']);
        });

        Schema::table('mailversaende', function (Blueprint $table) {
            $table->boolean('newsletter')->default(false)->after('anlass')->comment('Mit Abmeldelink in jeder Mail');
        });
    }

    public function down(): void
    {
        Schema::table('mailversaende', function (Blueprint $table) {
            $table->dropColumn('newsletter');
        });
        Schema::dropIfExists('newsletterabos');
        Schema::dropIfExists('newsletter');
    }
};
