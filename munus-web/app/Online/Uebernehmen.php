<?php

namespace App\Online;

use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Emailadresse;
use App\Models\Onlineanmeldung;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rufnummer;
use Illuminate\Database\Eloquent\Builder;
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
     */
    public function uebernehmen(Onlineanmeldung $eingang, ?int $personId): Anmeldung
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

        [$anmeldung, $gruppe] = DB::transaction(function () use ($eingang, $freizeit, $person): array {
            $person = $this->person($eingang, $person);
            $this->kontaktdaten($eingang, $person);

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

    /** Adresse, Mailadresse und Rufnummern: vorhandene gleiche zuordnen, sonst neu anlegen (Munus 1: IDs_ergänzen). */
    private function kontaktdaten(Onlineanmeldung $e, Person $person): void
    {
        if (filled($e->strasse) && filled($e->plz) && filled($e->ort)) {
            $werte = ['strasse' => $e->strasse, 'hausnummer_von' => $e->hausnummer_von, 'hausnummer_bis' => $e->hausnummer_bis,
                'hausnummer_zusatz' => $e->hausnummer_zusatz, 'plz' => $e->plz, 'ort' => $e->ort];
            $suche = Adresse::query()->where('aktuell', true);
            foreach ($werte as $feld => $wert) {
                $wert === null ? $suche->where(fn (Builder $q) => $q->whereNull($feld)->orWhere($feld, in_array($feld, ['hausnummer_von', 'hausnummer_bis'], true) ? 0 : ''))
                    : $suche->where($feld, $wert);
            }
            $this->zuordnen($person->adressen(), $suche, fn () => Adresse::query()->create([...$werte, 'zusatz' => $e->adresszusatz, 'quelle' => self::QUELLE]));
        }
        if (filled($e->emailadresse)) {
            $suche = Emailadresse::query()->where('aktuell', true)->where('adresse', $e->emailadresse);
            $this->zuordnen($person->emailadressen(), $suche, fn () => Emailadresse::query()->create(['adresse' => $e->emailadresse, 'privat' => true]));
        }
        foreach (['telefon' => ['privat' => true], 'handy' => ['mobil' => true, 'privat' => true], 'fax' => ['fax' => true, 'privat' => true]] as $art => $merkmale) {
            if (blank($e->{$art.'_rufnummer'})) {
                continue;
            }
            $werte = ['landesvorwahl' => $e->{$art.'_landesvorwahl'}, 'vorwahl' => $e->{$art.'_vorwahl'}, 'rufnummer' => $e->{$art.'_rufnummer'}];
            $suche = Rufnummer::query()->where('aktuell', true)->where('rufnummer', $werte['rufnummer'])
                ->where(fn (Builder $q) => $werte['vorwahl'] === null ? $q->whereNull('vorwahl')->orWhere('vorwahl', '') : $q->where('vorwahl', $werte['vorwahl']));
            $this->zuordnen($person->rufnummern(), $suche, fn () => Rufnummer::query()->create([...$werte, ...$merkmale]));
        }
    }

    /**
     * Hat die Person das Kontaktdatum schon, bleibt alles; gibt es genau ein gleiches bei anderen,
     * wird es zugeordnet (z. B. Adresse der Geschwister); sonst wird es neu angelegt.
     */
    private function zuordnen(MorphToMany $beziehung, Builder $suche, callable $anlegen): void
    {
        $tabelle = $suche->getModel()->getTable();
        if ((clone $suche)->whereIn($tabelle.'.id', $beziehung->pluck($tabelle.'.id')->all())->exists()) {
            return;
        }
        $treffer = (clone $suche)->limit(2)->get();
        $kontakt = $treffer->count() === 1 ? $treffer->first() : $anlegen();
        $beziehung->attach($kontakt, ['zuordnung_quelle' => self::QUELLE]);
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
