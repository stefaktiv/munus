<?php

namespace App\Online;

use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Onlineanmeldung;
use App\Models\Person;
use App\Models\Ressource;
use Illuminate\Database\Eloquent\Relations\MorphToMany;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Übernimmt eine Onlineanmeldung aus dem Eingangskorb (Stufe A3, Munus 1: Importmenü). Die Person
 * wird zugeordnet oder neu angelegt, Adresse, Mailadresse und Rufnummern werden zugeordnet oder
 * ergänzt, dann entsteht die Anmeldung mit Gruppe und Optionen. Danach wird der Eintrag im
 * Eingangskorb gelöscht.
 */
class Uebernehmen
{
    /** Quelle der Zuordnung von Kontaktdaten */
    public const QUELLE = 'Onlineanmeldung';

    /** @var list<string> Hinweise für die Meldung nach der Übernahme */
    public array $meldungen = [];

    public function __construct(private Verbindung $verbindung = new Verbindung) {}

    /**
     * @param  int|null  $personId  vorhandene Person; null legt eine neue an
     * @param  array<string, mixed>  $entscheidungen  je Kontaktdatum (Schlüssel aus Uebernahmepruefung::KONTAKTE) die
     *                                                gewählte ID oder „neu“, dazu „umzug“: bisherige Adressen nicht mehr aktuell
     */
    public function uebernehmen(Onlineanmeldung $eingang, ?int $personId, array $entscheidungen = []): Anmeldung
    {
        $this->meldungen = [];
        $freizeit = $eingang->freizeit;
        if ($freizeit === null) {
            throw ValidationException::withMessages(['freizeit' => 'Die Freizeit dieser Anmeldung gibt es in Munus nicht (mehr). Die Anmeldung lässt sich nur verwerfen.']);
        }
        $person = $personId === null ? null : Person::query()->find($personId);
        if ($personId !== null && $person === null) {
            throw ValidationException::withMessages(['person_id' => 'Die gewählte Person gibt es nicht (mehr).']);
        }
        if ($person !== null && $freizeit->anmeldungen()->where('person_id', $person->id)->gueltig()->exists()) {
            throw ValidationException::withMessages(['person_id' => $person->name().' ist bei dieser Freizeit schon angemeldet. Die Onlineanmeldung lässt sich verwerfen.']);
        }

        $pruefung = new Uebernahmepruefung($eingang);
        if ($person?->freizeitsperre) {
            throw ValidationException::withMessages(['person_id' => 'Für '.$person->name().' ist eine Freizeitsperre eingetragen.']);
        }
        $schritte = [];
        foreach (array_keys(Uebernahmepruefung::KONTAKTE) as $art) {
            $schritt = $pruefung->kontakt($art, $person);
            $wahl = $entscheidungen[$art] ?? null;
            if ($schritt['ergebnis'] === Uebernahmepruefung::WAHL && ! (filled($wahl) && ($wahl === 'neu' || array_key_exists((string) $wahl, $schritt['treffer'])))) {
                throw ValidationException::withMessages([$art => 'Bitte bei „'.Uebernahmepruefung::KONTAKTE[$art].'“ wählen, ob ein Treffer übernommen oder neu angelegt wird.']);
            }
            $schritte[$art] = [$schritt, $wahl];
        }

        [$anmeldung, $gruppe] = DB::transaction(function () use ($eingang, $freizeit, $person, $pruefung, $schritte, $entscheidungen): array {
            $neuePerson = $person === null;
            $person = $this->person($eingang, $person);
            $this->meldungen[] = $neuePerson ? 'Person neu angelegt.' : 'Person zugeordnet: '.$person->name().'.';
            $this->kontaktdaten($pruefung, $person, $schritte, (bool) ($entscheidungen['umzug'] ?? false));

            $teilnehmer = $eingang->status < Anmeldung::STATUS_MITARBEITER;
            $warteliste = $teilnehmer && ! $freizeit->hatPlatzFuer($person->geschlecht);
            if ($warteliste) {
                $this->meldungen[] = 'Die Freizeit ist voll: Die Anmeldung steht auf der Warteliste.';
            }
            $anmeldung = Anmeldung::query()->create([
                'person_id' => $person->id,
                'freizeit_id' => $freizeit->id,
                'status' => $eingang->status,
                'angemeldet_am' => $eingang->angemeldet_am ?? now(),
                'warteliste' => $warteliste,
                'aufmerksam' => $eingang->aufmerksam,
                'quelle' => Str::limit(trim(self::QUELLE.' '.($eingang->quelle ? '('.$eingang->quelle.')' : '')), 255, ''),
                'hinweistext' => $this->hinweistext($eingang),
                'gruppenanmeldung' => filled($eingang->gruppe) && ! $eingang->gruppenleiter,
            ]);

            $gruppe = $this->gruppe($eingang, $anmeldung, $person);
            $this->optionen($eingang, $anmeldung);
            $eingang->delete();

            return [$anmeldung, $gruppe];
        });

        // Die online angelegte Gruppe erhält die Nummer der Verwaltung; beim nächsten Hochladen
        // der Freizeit ersetzt die Gruppe aus Munus sie.
        if ($gruppe !== null && $eingang->gruppenleiter && $eingang->gruppe_online_id) {
            try {
                $this->verbindung->sendenOderFehler('ressourcen_update.php',
                    ['Res_ID' => $gruppe->id, 'Res_ID_intern' => $eingang->gruppe_online_id], 'Gruppe online zuordnen');
            } catch (OnlineFehler $f) {
                $this->meldungen[] = 'Die Gruppe ließ sich online nicht zuordnen: '.$f->getMessage();
            }
        }

        return $anmeldung;
    }

    /** Verwirft eine Onlineanmeldung (Testanmeldung, doppelt): sie wird gelöscht. */
    public static function verwerfen(Onlineanmeldung $eingang): void
    {
        $eingang->delete();
    }

    private function person(Onlineanmeldung $e, ?Person $person): Person
    {
        if ($person === null) {
            return Person::query()->create(['nachname' => $e->nachname, 'vorname' => $e->vorname,
                'geburtsdatum' => $e->geburtsdatum, 'geschlecht' => $e->geschlecht, 'religion' => $e->religion]);
        }
        // Bei einer vorhandenen Person nur fehlende Angaben ergänzen
        $ergaenzen = array_filter([
            'geburtsdatum' => $person->geburtsdatum === null ? $e->geburtsdatum : null,
            'geschlecht' => $person->geschlecht === null ? $e->geschlecht : null,
            'religion' => blank($person->religion) ? $e->religion : null,
        ], fn ($w) => $w !== null);
        if ($ergaenzen !== []) {
            $person->update($ergaenzen);
        }

        return $person;
    }

    /**
     * Adresse, Mailadresse und Rufnummern nach den Prüfschritten: schon vorhanden, zuordnen, neu
     * anlegen oder nach Wahl (Munus 1: Reiter 3 bis 6 des Importmenüs).
     *
     * @param  array<string, array{0: array<string, mixed>, 1: mixed}>  $schritte
     */
    private function kontaktdaten(Uebernahmepruefung $pruefung, Person $person, array $schritte, bool $umzug): void
    {
        $beziehungen = ['adresse' => 'adressen', 'emailadresse' => 'emailadressen', 'telefon' => 'rufnummern', 'handy' => 'rufnummern', 'fax' => 'rufnummern'];
        $neueAdresse = null;
        foreach ($schritte as $art => [$schritt, $wahl]) {
            $name = Uebernahmepruefung::KONTAKTE[$art];
            $klasse = Uebernahmepruefung::klasse($art);
            $ziel = match ($schritt['ergebnis']) {
                Uebernahmepruefung::ZUORDNEN => $schritt['vorschlag'],
                Uebernahmepruefung::NEU => 'neu',
                Uebernahmepruefung::WAHL => (string) $wahl,
                default => null,
            };
            if ($ziel === null) {
                if ($schritt['ergebnis'] === Uebernahmepruefung::VORHANDEN) {
                    $this->meldungen[] = $name.' war schon gespeichert.';
                }

                continue;
            }
            if ($ziel === 'neu') {
                $kontakt = $klasse::query()->create([...$pruefung->werte($art), ...($art === 'adresse' ? ['quelle' => self::QUELLE] : [])]);
                $this->meldungen[] = $name.' neu angelegt.';
            } else {
                $kontakt = $klasse::query()->findOrFail((int) $ziel);
                $this->meldungen[] = $name.' zugeordnet: '.$kontakt->bezeichnung().'.';
            }
            /** @var MorphToMany $beziehung */
            $beziehung = $person->{$beziehungen[$art]}();
            if (! $beziehung->whereKey($kontakt->getKey())->exists()) {
                $person->{$beziehungen[$art]}()->attach($kontakt, ['zuordnung_quelle' => self::QUELLE]);
            } else {
                $person->{$beziehungen[$art]}()->updateExistingPivot($kontakt->getKey(), ['inaktuell' => false, 'inaktuell_seit' => null]);
            }
            if ($art === 'adresse') {
                $neueAdresse = $kontakt;
            }
        }
        if ($umzug && $neueAdresse !== null) {
            foreach ($person->adressen()->wherePivot('inaktuell', false)->get() as $alt) {
                if ($alt->getKey() !== $neueAdresse->getKey()) {
                    $person->adressen()->updateExistingPivot($alt->getKey(), ['inaktuell' => true, 'inaktuell_seit' => now()]);
                    $this->meldungen[] = 'Bisherige Adresse nicht mehr aktuell: '.$alt->bezeichnung().'.';
                }
            }
        }
    }

    private function hinweistext(Onlineanmeldung $e): ?string
    {
        $teile = [];
        if (filled($e->hinweis)) {
            $teile[] = $e->hinweis;
        }
        foreach ($e->optionsfelder ?? [] as $feld) {
            $teile[] = $feld['beschreibung'].': '.$feld['wert'];
        }
        if ($e->geschwisterrabatt) {
            $teile[] = 'Geschwisterrabatt beantragt';
        }

        return $teile === [] ? null : Str::limit(implode('; ', $teile), 255);
    }

    /** Gruppe suchen (Nummer der Verwaltung, sonst Zugangscode) oder anlegen und zuordnen. */
    private function gruppe(Onlineanmeldung $e, Anmeldung $anmeldung, Person $person): ?Ressource
    {
        if (blank($e->gruppe) && blank($e->gruppe_code) && ! $e->gruppe_ressource_id) {
            return null;
        }
        $gruppen = Ressource::query()->where('freizeit_id', $anmeldung->freizeit_id)->where('kategorie', Ressource::KATEGORIE_GRUPPE);
        $gruppe = $e->gruppe_ressource_id ? (clone $gruppen)->find($e->gruppe_ressource_id) : null;
        if ($gruppe === null && filled($e->gruppe_code)) {
            $gruppe = (clone $gruppen)->where('zugangscode', $e->gruppe_code)->first();
        }
        if ($gruppe === null) {
            $gruppe = Ressource::query()->create(['freizeit_id' => $anmeldung->freizeit_id, 'kategorie' => Ressource::KATEGORIE_GRUPPE,
                'titel' => $e->gruppe ?? 'Gruppe', 'zugangscode' => $e->gruppe_code,
                'person_id' => $e->gruppenleiter ? $person->id : null]);
            $this->meldungen[] = 'Die Gruppe „'.$gruppe->titel.'“ wurde angelegt.';
        } elseif ($e->gruppenleiter && $gruppe->person_id === null) {
            $gruppe->update(['person_id' => $person->id]);
        }
        if ($gruppe->person_id !== null && ! $e->gruppenleiter) {
            $anmeldung->update(['gruppenanmeldung_durch' => Str::limit(trim(($l = Person::query()->find($gruppe->person_id))?->vorname.' '.$l?->nachname), 255, '')]);
        }
        AnmeldungRessource::query()->firstOrCreate(['anmeldung_id' => $anmeldung->id, 'ressource_id' => $gruppe->id]);

        return $gruppe;
    }

    /** Gewählte Auswahlmöglichkeiten zuordnen, soweit es sie bei der Freizeit noch gibt. */
    private function optionen(Onlineanmeldung $e, Anmeldung $anmeldung): void
    {
        foreach ($e->optionen ?? [] as $o) {
            $ressource = Ressource::query()->where('freizeit_id', $anmeldung->freizeit_id)
                ->where('kategorie', Ressource::KATEGORIE_AUSWAHL)->find($o['ressource_id']);
            if ($ressource === null) {
                $this->meldungen[] = '„'.$o['option'].': '.$o['ressource'].'“ gibt es bei der Freizeit nicht mehr und wurde nicht übernommen.';

                continue;
            }
            AnmeldungRessource::query()->firstOrCreate(['anmeldung_id' => $anmeldung->id, 'ressource_id' => $ressource->id]);
        }
    }
}
