<?php

namespace App\Online;

use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Fuehrungszeugnis;
use App\Models\Kontaktdatum;
use App\Models\Onlineanmeldung;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rufnummer;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;

/**
 * Prüfschritte vor der Übernahme einer Onlineanmeldung, nach dem Importmenü von Munus 1: Ein
 * Schritt läuft still durch, wenn es genau einen gleichen Treffer gibt (zuordnen) oder weder einen
 * gleichen noch einen ähnlichen (neu anlegen). Bei mehreren gleichen oder bei ähnlichen Treffern
 * (Alternativsuche) ist eine Entscheidung nötig. Die Prüfung ändert nichts an den Daten.
 */
class Uebernahmepruefung
{
    /** Kontaktdaten der Anmeldung: Schlüssel => Bezeichnung */
    public const KONTAKTE = ['adresse' => 'Adresse', 'emailadresse' => 'Mailadresse', 'telefon' => 'Telefon', 'handy' => 'Handy', 'fax' => 'Fax'];

    /** Ergebnisse eines Schritts */
    public const LEER = 'leer';

    public const VORHANDEN = 'vorhanden';

    public const ZUORDNEN = 'zuordnen';

    public const NEU = 'neu';

    public const WAHL = 'wahl';

    /** Höchstzahl der angezeigten Treffer */
    private const TREFFER_MAX = 10;

    /** Bezeichnungen am Ende eines Straßennamens für die Alternativsuche */
    private const STRASSENENDUNGEN = ['straße', 'strasse', 'str.', 'str', 'weg', 'platz', 'pl.', 'gasse', 'allee', 'ring'];

    public function __construct(public readonly Onlineanmeldung $eingang) {}

    /**
     * Schritt „Person“.
     *
     * @return array{ergebnis: string, text: string, treffer: array<string, string>, vorschlag: ?string}
     */
    public function person(): array
    {
        $gleiche = $this->eingang->gleichePersonen();
        $aehnliche = $this->eingang->aehnlichePersonen();
        $treffer = [];
        foreach ($gleiche->concat($aehnliche) as $p) {
            /** @var Person $p */
            $treffer[(string) $p->id] = $p->name().($p->geburtsdatum ? ', geb. '.$p->geburtsdatum->format('d.m.Y') : '')
                .($p->freizeitsperre ? ' – Freizeitsperre' : '');
        }

        if ($gleiche->count() === 1 && $aehnliche->isEmpty()) {
            return ['ergebnis' => self::ZUORDNEN, 'text' => 'Gleiche Person gefunden (Name, Geburtsdatum und Geschlecht): wird zugeordnet.',
                'treffer' => $treffer, 'vorschlag' => (string) $gleiche->first()->id];
        }
        if ($treffer === []) {
            return ['ergebnis' => self::NEU, 'text' => 'Keine passende Person gefunden: wird neu angelegt.', 'treffer' => [], 'vorschlag' => 'neu'];
        }
        $text = match (true) {
            $gleiche->count() > 1 => 'Mehrere gleiche Personen gefunden. Bitte die zutreffende wählen.',
            $gleiche->count() === 1 => 'Gleiche Person gefunden, dazu ähnliche. Bitte prüfen.',
            default => 'Keine gleiche Person, aber ähnliche gefunden. Bitte wählen oder neu anlegen.',
        };

        return ['ergebnis' => self::WAHL, 'text' => $text, 'treffer' => $treffer,
            'vorschlag' => $gleiche->count() === 1 ? (string) $gleiche->first()->id : null];
    }

    /**
     * Schritt für ein Kontaktdatum der Anmeldung (Schlüssel aus KONTAKTE) bei der gewählten
     * Person (null = neue Person).
     *
     * @return array{ergebnis: string, angabe: ?string, text: string, treffer: array<string, string>, vorschlag: ?string}
     */
    public function kontakt(string $art, ?Person $person): array
    {
        $angabe = $this->angabe($art);
        if ($angabe === null) {
            return ['ergebnis' => self::LEER, 'angabe' => null, 'text' => 'Keine Angabe.', 'treffer' => [], 'vorschlag' => null];
        }
        $gleiche = $this->gleiche($art)->limit(self::TREFFER_MAX)->get();
        if ($person !== null && $gleiche->contains(fn (Kontaktdatum $k): bool => $this->gehoertZu($k, $person))) {
            return ['ergebnis' => self::VORHANDEN, 'angabe' => $angabe, 'text' => 'Bei der Person schon gespeichert.', 'treffer' => [], 'vorschlag' => null];
        }
        if ($gleiche->count() === 1) {
            $k = $gleiche->first();

            return ['ergebnis' => self::ZUORDNEN, 'angabe' => $angabe, 'text' => 'Gleicher Eintrag gefunden'.$this->inhabertext($k).': wird zugeordnet.',
                'treffer' => [(string) $k->id => $this->treffertext($k)], 'vorschlag' => (string) $k->id];
        }
        if ($gleiche->count() > 1) {
            return ['ergebnis' => self::WAHL, 'angabe' => $angabe, 'text' => 'Mehrere gleiche Einträge gefunden. Bitte den zutreffenden wählen.',
                'treffer' => $this->trefferliste($gleiche), 'vorschlag' => null];
        }
        $aehnliche = $this->aehnliche($art)->limit(self::TREFFER_MAX)->get();
        if ($aehnliche->isEmpty()) {
            return ['ergebnis' => self::NEU, 'angabe' => $angabe, 'text' => 'Kein gleicher oder ähnlicher Eintrag gefunden: wird neu angelegt.',
                'treffer' => [], 'vorschlag' => 'neu'];
        }

        return ['ergebnis' => self::WAHL, 'angabe' => $angabe,
            'text' => 'Kein gleicher, aber '.($aehnliche->count() === 1 ? 'ein ähnlicher Eintrag' : $aehnliche->count().' ähnliche Einträge').' gefunden. Bitte übernehmen oder neu anlegen.',
            'treffer' => $this->trefferliste($aehnliche), 'vorschlag' => null];
    }

    /**
     * Bisherige aktuelle Adressen der Person, die nicht zur angegebenen passen (Umzug).
     *
     * @return Collection<int, Adresse>
     */
    public function bisherigeAdressen(?Person $person, ?string $gewaehlt): Collection
    {
        if ($person === null || $this->angabe('adresse') === null) {
            return new Collection;
        }

        return $person->adressen()->wherePivot('inaktuell', false)->get()
            ->reject(fn (Adresse $a): bool => (string) $a->id === $gewaehlt || $this->gleiche('adresse')->whereKey($a->id)->exists())
            ->values();
    }

    /**
     * Hindernisse: Die Übernahme ist nicht möglich.
     *
     * @return list<string>
     */
    public function hindernisse(?Person $person): array
    {
        $h = [];
        $freizeit = $this->eingang->freizeit;
        if ($freizeit === null) {
            $h[] = 'Die Freizeit (Nummer '.$this->eingang->online_freizeit_id.') gibt es in Munus nicht (mehr). Die Anmeldung lässt sich nur verwerfen.';
        }
        if ($person?->freizeitsperre) {
            $h[] = 'Für '.$person->name().' ist eine Freizeitsperre eingetragen. Näheres steht im Hinweis bei der Person.';
        }
        if ($person !== null && $freizeit !== null && $freizeit->anmeldungen()->where('person_id', $person->id)->gueltig()->exists()) {
            $h[] = $person->name().' ist bei dieser Freizeit schon angemeldet. Die Onlineanmeldung lässt sich verwerfen.';
        }

        return $h;
    }

    /**
     * Warnungen, die man vor der Übernahme bestätigen muss.
     *
     * @return list<string>
     */
    public function warnungen(?Person $person): array
    {
        $w = [];
        $freizeit = $this->eingang->freizeit;
        if ($freizeit !== null && ! $this->eingang->istMitarbeiter()) {
            $probe = $person ?? new Person(['geburtsdatum' => $this->eingang->geburtsdatum, 'geschlecht' => $this->eingang->geschlecht]);
            if ($probe->geburtsdatum === null) {
                $w[] = 'Ein Geburtsdatum fehlt, daher ist keine Altersprüfung möglich.';
            } elseif ($freizeit->passtAlter($probe) === false) {
                $w[] = 'Das Alter passt nicht zur Freizeit: zu Beginn '.$freizeit->alterBeiBeginn($probe).' Jahre (Freizeit: '.$freizeit->alter().').';
            }
        }
        if ($person !== null && $freizeit !== null && $this->eingang->istMitarbeiter()
            && auth()->user()?->can('viewAny', Fuehrungszeugnis::class)
            && $person->fuehrungszeugnisse()->get()->contains(fn (Fuehrungszeugnis $f): bool => $f->verurteilung === true)) {
            $w[] = 'Achtung: Im Führungszeugnis von '.$person->name().' ist ein relevanter Eintrag vermerkt (§ 72a SGB VIII).';
        }

        return $w;
    }

    /**
     * Hinweise ohne Entscheidung, z. B. Warteliste, Gruppe, Optionen.
     *
     * @return list<string>
     */
    public function hinweise(?Person $person): array
    {
        $h = [];
        $e = $this->eingang;
        $freizeit = $e->freizeit;
        if ($freizeit !== null && ! $e->istMitarbeiter() && ! $freizeit->hatPlatzFuer($person->geschlecht ?? $e->geschlecht)) {
            $h[] = 'Die Freizeit ist voll: Die Anmeldung kommt auf die Warteliste.';
        }
        if ($freizeit !== null && $e->istMitarbeiter() && $freizeit->fuehrungszeugnis_erforderlich
            && auth()->user()?->can('viewAny', Fuehrungszeugnis::class)) {
            $stand = $person?->fuehrungszeugnisse()->first()?->stand($freizeit->beginn && $freizeit->beginn->isFuture() ? $freizeit->beginn->copy()->startOfDay() : today()) ?? 'fehlt';
            if ($stand !== 'gueltig') {
                $h[] = 'Für diese Freizeit ist ein Führungszeugnis nötig ('.(Fuehrungszeugnis::STAENDE[$stand][0] ?? $stand).'). Nach der Übernahme lässt es sich bei der Person anfordern.';
            }
        }
        if ($freizeit !== null && (filled($e->gruppe) || filled($e->gruppe_code) || $e->gruppe_ressource_id)) {
            $gruppen = Ressource::query()->where('freizeit_id', $freizeit->id)->where('kategorie', Ressource::KATEGORIE_GRUPPE);
            $gruppe = $e->gruppe_ressource_id ? (clone $gruppen)->find($e->gruppe_ressource_id) : null;
            $gruppe ??= filled($e->gruppe_code) ? (clone $gruppen)->where('zugangscode', $e->gruppe_code)->first() : null;
            $h[] = match (true) {
                $gruppe !== null => 'Gruppe „'.$gruppe->titel.'“: wird zugeordnet'.($e->gruppenleiter ? ', als Gruppenleiter.' : '.'),
                $e->gruppenleiter => 'Gruppe „'.($e->gruppe ?? 'Gruppe').'“: wird angelegt, mit dieser Person als Gruppenleiter.',
                default => 'Gruppe „'.($e->gruppe ?? 'Gruppe').'“ gibt es noch nicht (Gruppenleiter noch nicht übernommen?): wird angelegt und später mit dem Gruppenleiter verbunden.',
            };
        }
        foreach ($e->optionen ?? [] as $o) {
            if ($freizeit === null || ! Ressource::query()->where('freizeit_id', $freizeit->id)->where('kategorie', Ressource::KATEGORIE_AUSWAHL)->whereKey($o['ressource_id'])->exists()) {
                $h[] = '„'.$o['option'].': '.$o['ressource'].'“ gibt es bei der Freizeit nicht mehr und wird nicht übernommen.';
            }
        }

        return $h;
    }

    /** Läuft die Übernahme ohne jede Entscheidung durch? (für „Eindeutige übernehmen“) */
    public function eindeutig(): bool
    {
        $person = $this->person();
        if ($person['ergebnis'] === self::WAHL) {
            return false;
        }
        $gewaehlt = $person['ergebnis'] === self::ZUORDNEN ? Person::query()->find($person['vorschlag']) : null;
        foreach (array_keys(self::KONTAKTE) as $art) {
            if ($this->kontakt($art, $gewaehlt)['ergebnis'] === self::WAHL) {
                return false;
            }
        }

        return $this->hindernisse($gewaehlt) === [] && $this->warnungen($gewaehlt) === [];
    }

    /** Die Angabe der Anmeldung als Text, null ohne Angabe */
    public function angabe(string $art): ?string
    {
        $e = $this->eingang;
        if ($art === 'adresse') {
            if (blank($e->strasse) || blank($e->plz) || blank($e->ort)) {
                return null;
            }
            $nummer = $e->hausnummer_von.($e->hausnummer_bis ? '–'.$e->hausnummer_bis : '').$e->hausnummer_zusatz;

            return trim($e->strasse.' '.$nummer).', '.$e->plz.' '.$e->ort;
        }
        if ($art === 'emailadresse') {
            return blank($e->emailadresse) ? null : trim((string) $e->emailadresse);
        }
        if (blank($e->{$art.'_rufnummer'})) {
            return null;
        }

        return trim(implode(' ', array_filter([$e->{$art.'_landesvorwahl'}, $e->{$art.'_vorwahl'}, $e->{$art.'_rufnummer'}])));
    }

    /** Werte für ein neu anzulegendes Kontaktdatum @return array<string, mixed> */
    public function werte(string $art): array
    {
        $e = $this->eingang;

        return match ($art) {
            'adresse' => ['strasse' => self::strassenname($e->strasse), 'hausnummer_von' => $e->hausnummer_von, 'hausnummer_bis' => $e->hausnummer_bis,
                'hausnummer_zusatz' => $e->hausnummer_zusatz, 'plz' => $e->plz, 'ort' => $e->ort, 'zusatz' => $e->adresszusatz],
            'emailadresse' => ['adresse' => trim((string) $e->emailadresse), 'privat' => true],
            'telefon' => [...$this->rufnummernwerte($art), 'privat' => true],
            'handy' => [...$this->rufnummernwerte($art), 'mobil' => true, 'privat' => true],
            'fax' => [...$this->rufnummernwerte($art), 'fax' => true, 'privat' => true],
        };
    }

    /** @return class-string<Kontaktdatum> */
    public static function klasse(string $art): string
    {
        return match ($art) {
            'adresse' => Adresse::class,
            'emailadresse' => Emailadresse::class,
            default => Rufnummer::class,
        };
    }

    /** Abkürzungen am Ende eines Straßennamens ausschreiben (Munus 1: Straßenbereinigung). */
    public static function strassenname(?string $strasse): ?string
    {
        if ($strasse === null) {
            return null;
        }
        $strasse = trim($strasse);

        return preg_replace(['/str\.?$/u', '/Str\.?$/u', '/pl\.$/u', '/Pl\.$/u'], ['straße', 'Straße', 'platz', 'Platz'], $strasse) ?? $strasse;
    }

    /** @return array<string, ?string> */
    private function rufnummernwerte(string $art): array
    {
        $e = $this->eingang;

        return ['landesvorwahl' => $e->{$art.'_landesvorwahl'}, 'vorwahl' => $e->{$art.'_vorwahl'}, 'rufnummer' => $e->{$art.'_rufnummer'}];
    }

    /** Gleiche aktuelle Kontaktdaten */
    private function gleiche(string $art): Builder
    {
        $e = $this->eingang;
        $klasse = self::klasse($art);
        $suche = $klasse::query()->where('aktuell', true)->orderBy('id');
        if ($art === 'adresse') {
            $suche->where('strasse', self::strassenname($e->strasse))->where('plz', $e->plz)->where('ort', $e->ort);
            foreach (['hausnummer_von', 'hausnummer_bis', 'hausnummer_zusatz'] as $feld) {
                $wert = $e->{$feld};
                blank($wert) ? $suche->where(fn (Builder $q) => $q->whereNull($feld)->orWhere($feld, $feld === 'hausnummer_zusatz' ? '' : 0))
                    : $suche->where($feld, $wert);
            }

            return $suche;
        }
        if ($art === 'emailadresse') {
            return $suche->where('adresse', trim((string) $e->emailadresse));
        }
        $vorwahl = $e->{$art.'_vorwahl'};

        return $suche->where('rufnummer', $e->{$art.'_rufnummer'})
            ->where(fn (Builder $q) => blank($vorwahl) ? $q->whereNull('vorwahl')->orWhere('vorwahl', '') : $q->where('vorwahl', $vorwahl));
    }

    /**
     * Ähnliche aktuelle Kontaktdaten (Munus 1: Alternativsuche in Prod_Suche_Adresse,
     * Prod_Suche_Email und Prod_Suche_Rufnummer).
     */
    private function aehnliche(string $art): Builder
    {
        $e = $this->eingang;
        $klasse = self::klasse($art);
        $suche = $klasse::query()->where('aktuell', true)->orderBy('id');
        $enthaelt = fn (?string $wert): string => '%'.str_replace(['\\', '%', '_'], ['\\\\', '\%', '\_'], trim((string) $wert)).'%';

        if ($art === 'emailadresse') {
            return $suche->where('adresse', 'like', $enthaelt($e->emailadresse));
        }
        if ($art !== 'adresse') {
            $vorwahl = $e->{$art.'_vorwahl'};

            return $suche->where('rufnummer', 'like', $enthaelt($e->{$art.'_rufnummer'}))
                ->when(filled($vorwahl), fn (Builder $q) => $q->where('vorwahl', 'like', $enthaelt($vorwahl)));
        }

        $strasse = (string) self::strassenname($e->strasse);
        $stamm = self::strassenstamm($strasse);
        $nummer = $e->hausnummer_von;

        return $suche->where(function (Builder $q) use ($e, $strasse, $stamm, $nummer): void {
            // gleiche Straße im selben Ort, andere Hausnummer
            $q->where(fn (Builder $w) => $w->where('strasse', $strasse)->where('plz', $e->plz)->where('ort', $e->ort))
                // Straße und Ort vertauscht
                ->orWhere(fn (Builder $w) => $w->where('strasse', $e->ort)->where('ort', $strasse)->where('plz', $e->plz));
            if ($nummer !== null) {
                // gleiche Straße und Nummer, andere PLZ oder anderer Ort
                $q->orWhere(fn (Builder $w) => $w->where('strasse', $strasse)->where('hausnummer_von', $nummer)->where('ort', $e->ort))
                    ->orWhere(fn (Builder $w) => $w->where('strasse', $strasse)->where('hausnummer_von', $nummer)->where('plz', $e->plz));
                // andere Schreibweise der Straße (ohne „straße“, „weg“ usw.) bei gleicher Nummer und PLZ
                if (mb_strlen($stamm) >= 4) {
                    $q->orWhere(fn (Builder $w) => $w->where('strasse', 'like', str_replace(['%', '_'], ['\%', '\_'], $stamm).'%')
                        ->where('hausnummer_von', $nummer)->where('plz', $e->plz));
                }
            }
        })->whereKeyNot($this->gleiche('adresse')->pluck('id')->all());
    }

    /** Straßenname ohne Bezeichnung am Ende, z. B. „Garten“ aus „Gartenweg“ */
    private static function strassenstamm(string $strasse): string
    {
        $klein = mb_strtolower($strasse);
        foreach (self::STRASSENENDUNGEN as $endung) {
            if (str_ends_with($klein, $endung) && mb_strlen($klein) > mb_strlen($endung)) {
                return rtrim(mb_substr($strasse, 0, mb_strlen($strasse) - mb_strlen($endung)), ' -');
            }
        }

        return $strasse;
    }

    private function gehoertZu(Kontaktdatum $kontakt, Person $person): bool
    {
        return $kontakt->personen()->whereKey($person->id)->wherePivot('inaktuell', false)->exists();
    }

    /** @param  Collection<int, Kontaktdatum>  $liste  @return array<string, string> */
    private function trefferliste(Collection $liste): array
    {
        return $liste->mapWithKeys(fn (Kontaktdatum $k): array => [(string) $k->id => $this->treffertext($k)])->all();
    }

    private function treffertext(Kontaktdatum $k): string
    {
        return $k->bezeichnung().$this->inhabertext($k);
    }

    /** „ (bei Erika Mustermann, Max Mustermann)“ */
    private function inhabertext(Kontaktdatum $k): string
    {
        $namen = $k->personen()->wherePivot('inaktuell', false)->orderBy('nachname')->orderBy('vorname')->limit(3)->get()
            ->map(fn (Person $p): string => $p->name());

        return $namen->isEmpty() ? '' : ' (bei '.$namen->implode(', ').')';
    }
}
