<?php

namespace App\Listen\Stammdaten;

use App\Listen\Kontaktangaben;
use App\Listen\Liste;
use App\Models\Benutzer;
use App\Models\Gemeinde;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Verband;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/**
 * Listen zu einer Gemeinde, einem Verband, einer Organisation oder einer Person (Munus 1:
 * Listen im Gemeinde-, Verbands-, Organisations- und Personenmenü). Jede Liste gehört zu
 * einer Art von Datensatz (fuer()) und erscheint in der Aktion „Listen“ seiner Seite.
 */
abstract class Stammdatenliste extends Liste
{
    /** @var list<class-string<Stammdatenliste>> */
    public const ARTEN = [
        GemeindeMitarbeiter::class,
        GemeindeMitglieder::class,
        GemeindeMitarbeiterKurz::class,
        GemeindeMitarbeiterPersonen::class,
        VerbandAdressliste::class,
        OrganisationPersonen::class,
        PersonUebersicht::class,
        PersonFreizeiten::class,
    ];

    public function __construct(public readonly Model $datensatz, public readonly ?string $wert = null) {}

    /** Modellklasse, zu der die Liste gehört. @return class-string<Model> */
    abstract public static function fuer(): string;

    public static function schluessel(): string
    {
        return Str::kebab(class_basename(static::class));
    }

    /**
     * Zusätzliche Angabe vor dem Erstellen: Bezeichnung, Auswahlwerte und ob sie nötig ist.
     *
     * @return array{bezeichnung: string, optionen: array<string, string>, pflicht: bool}|null
     */
    public static function wertfeld(): ?array
    {
        return null;
    }

    /** Prüft die Angabe: null ohne Angabe, false wenn sie fehlt oder nicht passt, sonst der Wert. */
    public static function wertPruefen(string $klasse, mixed $wert): string|false|null
    {
        $feld = $klasse::wertfeld();
        $wert = is_scalar($wert) && trim((string) $wert) !== '' ? trim((string) $wert) : null;
        if ($feld === null) {
            return null;
        }
        if ($wert === null) {
            return $feld['pflicht'] ? false : null;
        }

        return array_key_exists($wert, $feld['optionen']) ? $wert : false;
    }

    /** Listen für eine Art von Datensatz: [Schlüssel => Titel]. @param  class-string<Model>  $modell @return array<string, string> */
    public static function auswahl(string $modell, ?Benutzer $benutzer): array
    {
        $auswahl = [];
        foreach (self::ARTEN as $klasse) {
            if ($klasse::fuer() === $modell && $klasse::erlaubt($benutzer)) {
                $auswahl[$klasse::schluessel()] = ($klasse::nummer() ? $klasse::nummer().' ' : '').$klasse::titel();
            }
        }

        return $auswahl;
    }

    /** @param  class-string<Model>  $modell @return class-string<Stammdatenliste>|null */
    public static function klasse(string $modell, string $schluessel): ?string
    {
        foreach (self::ARTEN as $klasse) {
            if ($klasse::fuer() === $modell && $klasse::schluessel() === $schluessel) {
                return $klasse;
            }
        }

        return null;
    }

    public function bezeichnung(): string
    {
        $d = $this->datensatz;

        return match (true) {
            $d instanceof Person => $d->name(),
            $d instanceof Gemeinde => $d->bezeichnung(),
            $d instanceof Verband, $d instanceof Organisation => (string) $d->name,
            default => (string) $d->getKey(),
        };
    }

    public function kopfdaten(): array
    {
        return [
            'verband' => $this->datensatz instanceof Verband ? $this->datensatz->name : self::veranstalter(),
            'ueberschrift' => $this->ueberschrift(),
            'freizeit' => $this->bezeichnung(),
            'id' => null,
            'erstellt' => self::erstellt(),
        ];
    }

    public function dateiname(string $endung): string
    {
        return self::dateinameAus($this->ueberschrift().' '.$this->bezeichnung(), $endung);
    }

    /** Angaben zu einer Person wie in den Adresslisten von Munus 1. @return array<string, mixed> */
    protected static function personenangaben(Person $person): array
    {
        $adresse = Kontaktangaben::adresse($person);

        return [
            'Person-ID' => $person->id, 'Nachname' => $person->nachname, 'Vorname' => $person->vorname,
            'Name' => trim($person->nachname.', '.$person->vorname, ', '),
            'Geburtsdatum' => $person->geburtsdatum?->format('d.m.Y'),
            'Straße, Nr.' => Kontaktangaben::strasseNr($adresse), 'PLZ, Ort' => Kontaktangaben::plzOrt($adresse),
            'Anschrift' => trim(Kontaktangaben::strasseNr($adresse)."\n".Kontaktangaben::plzOrt($adresse)) ?: null,
            'Telefon' => Kontaktangaben::telefon(Kontaktangaben::rufnummer($person)),
            'E-Mail' => Kontaktangaben::mail($person)?->adresse,
        ];
    }

    /**
     * @param  list<array<string, mixed>>  $zeilen
     * @param  list<string>  $felder
     * @return list<array<string, mixed>>
     */
    protected static function sortiert(array $zeilen, array $felder): array
    {
        $sortierung = new \Collator('de_DE');
        usort($zeilen, function (array $a, array $b) use ($felder, $sortierung): int {
            foreach ($felder as $feld) {
                if (($e = $sortierung->compare((string) ($a[$feld] ?? ''), (string) ($b[$feld] ?? ''))) !== 0) {
                    return $e;
                }
            }

            return 0;
        });

        return $zeilen;
    }
}
