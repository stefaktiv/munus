<?php

namespace App\Providers;

use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Benutzer;
use App\Models\Brieftext;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use App\Models\Buchungsschlagwort;
use App\Models\Emailadresse;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Fuehrungszeugnis;
use App\Models\Gemeinde;
use App\Models\GemeindeJugendring;
use App\Models\Jugendring;
use App\Models\Kalendereintrag;
use App\Models\Konto;
use App\Models\Newsletter;
use App\Models\Newsletterabo;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonBeziehung;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Models\PersonJugendring;
use App\Models\PersonOrganisation;
use App\Models\PersonVerband;
use App\Models\Qualifikation;
use App\Models\Ressource;
use App\Models\Rufnummer;
use App\Models\Umsatz;
use App\Models\Verband;
use App\Models\Wordvorlage;
use App\Models\Zuwendungsbestaetigung;
use App\Policies\BrieftextPolicy;
use App\Policies\BuchungPolicy;
use App\Policies\BuchungsjahrPolicy;
use App\Policies\FuehrungszeugnisPolicy;
use App\Policies\KontenrahmenPolicy;
use App\Policies\NewsletterPolicy;
use App\Policies\StammdatenPolicy;
use App\Policies\UmsatzPolicy;
use App\Policies\VerknuepfungPolicy;
use App\Policies\WordvorlagePolicy;
use App\Policies\ZuwendungsbestaetigungPolicy;
use App\Zentraldatei\Beobachter as ZentraldateiBeobachter;
use Filament\Forms\Components\Field;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Http\Middleware\TrustProxies;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        $this->schemaErweiterungen();

        // Filament schreibt Feldbezeichnungen in Fehlermeldungen klein („ende“). Im Deutschen
        // bleibt die Bezeichnung, wie sie ist („Ende“).
        Field::configureUsing(fn (Field $feld) => $feld->validationAttribute(
            fn (Field $component): string => strip_tags((string) $component->getLabel()),
        ));

        // Rechte (Katalog 47) lassen sich wie Laravel-Berechtigungen prüfen:
        // $benutzer->can('daten.aendern'), @can('daten.aendern'). Policies gehen vor.
        Relation::enforceMorphMap([
            'person' => Person::class,
            'gemeinde' => Gemeinde::class,
            'verband' => Verband::class,
            'jugendring' => Jugendring::class,
            'organisation' => Organisation::class,
            'benutzer' => Benutzer::class,
        ]);

        foreach ([Freizeit::class, Person::class, Gemeinde::class, Verband::class, Jugendring::class, Organisation::class,
            Adresse::class, Rufnummer::class, Emailadresse::class, Konto::class, Kalendereintrag::class] as $modell) {
            Gate::policy($modell, StammdatenPolicy::class);
        }

        foreach ([PersonGemeinde::class, PersonGemeindeAufgabe::class, PersonVerband::class, PersonJugendring::class,
            GemeindeJugendring::class, PersonOrganisation::class, PersonBeziehung::class, Anmeldung::class,
            Freizeitoption::class, Ressource::class, AnmeldungRessource::class, Qualifikation::class] as $modell) {
            Gate::policy($modell, VerknuepfungPolicy::class);
        }

        Gate::policy(Fuehrungszeugnis::class, FuehrungszeugnisPolicy::class);

        foreach ([Buchungskategorie::class, Buchungskonto::class, Buchungsschlagwort::class, Buchungsart::class] as $modell) {
            Gate::policy($modell, KontenrahmenPolicy::class);
        }
        Gate::policy(Buchungsjahr::class, BuchungsjahrPolicy::class);
        Gate::policy(Buchung::class, BuchungPolicy::class);
        Gate::policy(Umsatz::class, UmsatzPolicy::class);
        Gate::policy(Zuwendungsbestaetigung::class, ZuwendungsbestaetigungPolicy::class);
        Gate::policy(Brieftext::class, BrieftextPolicy::class);
        Gate::policy(Wordvorlage::class, WordvorlagePolicy::class);
        Gate::policy(Newsletter::class, NewsletterPolicy::class);
        Gate::policy(Newsletterabo::class, NewsletterPolicy::class);

        foreach ([Person::class, Fuehrungszeugnis::class, Qualifikation::class] as $modell) {
            $modell::observe(ZentraldateiBeobachter::class);
        }

        Gate::before(fn (Benutzer $benutzer, string $recht): ?bool => str_contains($recht, '.') && $benutzer->darf($recht) ? true : null);

        self::proxysVertrauen();

        // Läuft die Anwendung unter https, erzeugt sie auch nur https-Adressen.
        if (str_starts_with((string) config('app.url'), 'https://')) {
            URL::forceScheme('https');
        }
    }

    /** Hinter einem Reverse-Proxy (z. B. der NAS) gelten dessen Angaben zu https und Absender. */
    public static function proxysVertrauen(): void
    {
        $proxys = trim((string) config('munus.proxys'));
        if ($proxys !== '') {
            TrustProxies::at($proxys === '*' ? '*' : array_map('trim', explode(',', $proxys)));
        }
    }

    /**
     * Kurzformen für Migrationen, damit alle Tabellen dieselben deutschen Spalten bekommen:
     * $table->zeitstempel(), $table->bearbeiter(), $table->geloeschtAm().
     */
    private function schemaErweiterungen(): void
    {
        Blueprint::macro('zeitstempel', function (): void {
            /** @var Blueprint $this */
            $this->timestamp('angelegt_am')->nullable();
            $this->timestamp('geaendert_am')->nullable();
        });

        Blueprint::macro('bearbeiter', function (): void {
            /** @var Blueprint $this */
            $this->foreignId('angelegt_von')->nullable()->constrained('benutzer')->nullOnDelete();
            $this->foreignId('geaendert_von')->nullable()->constrained('benutzer')->nullOnDelete();
        });

        Blueprint::macro('geloeschtAm', function (): void {
            /** @var Blueprint $this */
            $this->softDeletes('geloescht_am');
        });
    }
}
