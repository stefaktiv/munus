<?php

namespace App\Listen;

use App\Models\Adresse;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Emailadresse;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Ressource;
use App\Models\Rufnummer;
use Illuminate\Database\Eloquent\Relations\MorphToMany;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;

/**
 * Grundlage der Listen zu einer Freizeit. Aufbau, Spalten und Auswahl folgen den Berichten von
 * Munus 1 (Nummern wie dort). Eine Liste liefert Datensätze mit allen Angaben (für den
 * Rohdatenexport) und die Spalten für PDF, Excel und Word; die Ausgabe übernimmt Ausgabe.
 */
abstract class Freizeitliste extends Liste
{
    /** Gruppen der Auswahl wie im Freizeitmenü von Munus 1. */
    public const GRUPPEN = ['teilnehmer' => 'Teilnehmerlisten', 'mitarbeiter' => 'Mitarbeiterlisten', 'gesamt' => 'Gesamtlisten',
        'statistik' => 'Statistik', 'buchhaltung' => 'Buchhaltung', 'weitere' => 'Weitere Listen'];

    /** Farben wie in Munus 1: Freizeitleiter rot, in einigen Listen lila. */
    public const ROT = 'C00000';

    public const LILA = '7030A0';

    /** @var list<class-string<Freizeitliste>> */
    public const ARTEN = [
        Teilnehmerliste::class,
        TeilnehmerlisteEmail::class,
        TeilnehmerlisteJugendring::class,
        TeilnehmerlisteWohnortkreis::class,
        TeilnehmerlisteAnmeldedatum::class,
        Warteliste::class,
        TeilnehmerlisteZusatzoptionen::class,
        Gruppenleiterliste::class,
        TeilnehmerlisteGruppenanmeldung::class,
        TeilnehmerlisteAlleAngaben::class,
        TeilnehmerlisteVorOrt::class,
        TeilnehmerlisteReduziert::class,
        Mitarbeiterliste::class,
        MitarbeiterlisteEmail::class,
        MitarbeiterlisteJugendring::class,
        MitarbeiterlisteErweitert::class,
        MitarbeiterSchulungsliste::class,
        MitarbeiterlisteZusatzoptionen::class,
        MitarbeiterlisteQualifikation::class,
        MitarbeiterlisteAlleAngaben::class,
        MitarbeiterlisteFuehrungszeugnisse::class,
        GesamtlisteEmail::class,
        GesamtlisteAlleAngaben::class,
        Freizeitstatistik::class,
        FreizeitstatistikVerband::class,
        Geburtstagsliste::class,
        Krankheitenliste::class,
        Notfallkontakte::class,
        BelegungAuswahl::class,
        TeilnehmerJeAuswahl::class,
        Teilnehmerlistenanforderung::class,
        Buchhaltung\TeilnehmerlisteBezahldaten::class,
        Buchhaltung\MitarbeiterlisteBezahldaten::class,
        Buchhaltung\Finanzuebersicht::class,
        Buchhaltung\BuchungslisteEuerFreizeit::class,
    ];

    /** @var array<int, array<string, mixed>> */
    private array $personendaten = [];

    /** @param  string|null  $wert  Angabe zur Liste, falls wertfeld() eine verlangt (z. B. Qualifikationsart). */
    public function __construct(public readonly Freizeit $freizeit, public readonly ?string $wert = null) {}

    /** Schlüssel für Auswahl und Dateinamen. */
    public static function schluessel(): string
    {
        return Str::kebab(class_basename(static::class));
    }

    public static function gruppe(): string
    {
        return 'teilnehmer';
    }

    /**
     * Zusätzliche Angabe vor dem Erstellen, wie die Auswahlfelder im Freizeitmenü von Munus 1:
     * Bezeichnung, Auswahlwerte (null = freier Text) und ob die Angabe nötig ist.
     *
     * @return array{bezeichnung: string, optionen: array<string, string>|null, pflicht: bool}|null
     */
    public static function wertfeld(): ?array
    {
        return null;
    }

    /**
     * Prüft die Angabe zu einer Liste: null, wenn keine nötig oder keine gemacht ist, sonst der
     * Wert; false, wenn sie fehlt oder nicht zu den Auswahlwerten passt.
     *
     * @param  class-string<Freizeitliste>  $klasse
     */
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
        if ($feld['optionen'] !== null && ! array_key_exists($wert, $feld['optionen'])) {
            return false;
        }

        return mb_substr($wert, 0, 100);
    }

    /** Auswahl nach Gruppen: [Gruppe => [Schlüssel => Titel]]. @return array<string, array<string, string>> */
    public static function auswahl(?Benutzer $benutzer): array
    {
        $auswahl = [];
        foreach (self::ARTEN as $klasse) {
            if ($klasse::erlaubt($benutzer)) {
                $auswahl[self::GRUPPEN[$klasse::gruppe()]][$klasse::schluessel()] = $klasse::titel();
            }
        }

        return $auswahl;
    }

    /** @return class-string<Freizeitliste>|null */
    public static function klasse(string $schluessel): ?string
    {
        foreach (self::ARTEN as $klasse) {
            if ($klasse::schluessel() === $schluessel) {
                return $klasse;
            }
        }

        return null;
    }

    public static function erstellen(string $schluessel, Freizeit $freizeit): self
    {
        $klasse = self::klasse($schluessel) ?? throw new \InvalidArgumentException("Unbekannte Liste: {$schluessel}");

        return new $klasse($freizeit);
    }

    /** Datensätze mit allen Angaben, schon sortiert. @return list<array<string, mixed>> */
    public function datensaetze(): array
    {
        return $this->sortieren($this->anmeldungen()->map(fn (Anmeldung $a): array => $this->personendaten($a))->all());
    }

    public function kopf(): string
    {
        return self::KOPF_BREIT;
    }

    /** Angaben für den Kopf wie in den Berichtsköpfen von Munus 1. @return array<string, mixed> */
    public function kopfdaten(): array
    {
        $f = $this->freizeit;
        $belegung = $f->belegung();

        return [
            'verband' => $f->verband?->name ?? config('app.name'),
            'ueberschrift' => $this->ueberschrift(),
            'freizeit' => trim($f->bezeichnung().($f->ort ? ' in '.$f->ort : '')
                .($f->beginn ? ' vom '.$f->beginn->format('d.m.Y') : '').($f->ende ? ' bis '.$f->ende->format('d.m.Y') : '')),
            'titel' => $f->bezeichnung(),
            'ort' => $f->ort,
            'beginn' => $f->beginn?->format('d.m.Y'),
            'ende' => $f->ende?->format('d.m.Y'),
            'id' => $f->id,
            'teilnehmerzahl' => $belegung['teilnehmer'],
            'teilnehmer_min' => $f->teilnehmer_min,
            'teilnehmer_max' => $f->teilnehmer_max,
            'erstellt' => self::erstellt(),
        ];
    }

    /** Vertrauliche Freizeitlisten werden im Protokoll der Freizeit vermerkt. @return array<string, mixed>|null */
    public function protokolleintrag(string $format): ?array
    {
        if (! $this->vertraulich()) {
            return null;
        }

        return [
            'tabelle' => $this->freizeit->getTable(),
            'datensatz_id' => $this->freizeit->getKey(),
            'hinweis' => static::titel().' ('.$format.'): '.$this->freizeit->protokollhinweis(),
        ];
    }

    public function dateiname(string $endung): string
    {
        return Str::slug($this->ueberschrift().' '.$this->freizeit->titel.' '.$this->freizeit->beginn?->year, '-', 'de').'.'.$endung;
    }

    // ------------------------------------------------------------ Auswahl der Personen

    /** Angemeldete Teilnehmer und Begleitpersonen (Munus 1: Status 100 und 200). @return Collection<int, Anmeldung> */
    protected function anmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->angemeldet()->teilnehmer()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }

    /**
     * Sortiert wie in Munus 1 nach Nachname, Vorname (oder den angegebenen Feldern).
     *
     * @param  list<array<string, mixed>>  $datensaetze
     * @param  list<string>  $felder
     * @return list<array<string, mixed>>
     */
    protected function sortieren(array $datensaetze, array $felder = ['Nachname', 'Vorname']): array
    {
        $sortierung = new \Collator('de_DE');
        usort($datensaetze, function (array $a, array $b) use ($felder, $sortierung): int {
            foreach ($felder as $feld) {
                $ergebnis = is_string($a[$feld] ?? null) || is_string($b[$feld] ?? null)
                    ? $sortierung->compare((string) ($a[$feld] ?? ''), (string) ($b[$feld] ?? ''))
                    : ($a[$feld] ?? 0) <=> ($b[$feld] ?? 0);
                if ($ergebnis !== 0) {
                    return $ergebnis;
                }
            }

            return 0;
        });

        return $datensaetze;
    }

    /** Angemeldete Mitarbeiter (Munus 1: Status ab 300, ohne Warteliste, Absage, Stornierung). @return Collection<int, Anmeldung> */
    protected function mitarbeiteranmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->angemeldet()->mitarbeiter()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }

    /** Alle angemeldeten Personen: Teilnehmer, Begleitpersonen und Mitarbeiter. @return Collection<int, Anmeldung> */
    protected function alleAnmeldungen(): Collection
    {
        return $this->freizeit->anmeldungen()->angemeldet()->with(['person', 'ressourcen'])->get()
            ->filter(fn (Anmeldung $a): bool => $a->person !== null)->values();
    }

    /** Freizeitleiter in der Farbe der Liste. @param  array<string, mixed>  $datensatz */
    protected function leiterfarbe(array $datensatz, string $farbe = self::ROT): ?string
    {
        return ($datensatz['Freizeitleiter'] ?? null) === 'ja' ? $farbe : null;
    }

    // ------------------------------------------------------------ Angaben zur Person

    /**
     * Alle Angaben zu einer Anmeldung, wie sie die Berichte von Munus 1 verwenden. Adresse,
     * Rufnummer (ohne Fax) und E-Mail-Adresse sind jeweils die zuletzt zugeordneten aktuellen.
     *
     * @return array<string, mixed>
     */
    protected function personendaten(Anmeldung $anmeldung): array
    {
        return $this->personendaten[$anmeldung->id] ??= $this->ermitteln($anmeldung);
    }

    /** @return array<string, mixed> */
    private function ermitteln(Anmeldung $anmeldung): array
    {
        $person = $anmeldung->person;
        $adresse = $this->aktuell($person->adressen(), 'adressen');
        $rufnummer = $this->aktuell($person->rufnummern()->where('rufnummern.fax', false), 'rufnummern');
        $mail = $this->aktuell($person->emailadressen(), 'emailadressen');
        $geschlecht = Katalogwert::klartext(Person::KATALOG_GESCHLECHT, $person->geschlecht);
        $gruppe = $anmeldung->ressourcen->firstWhere('kategorie', Ressource::KATEGORIE_GRUPPE);
        $beginn = $this->freizeit->beginn?->copy()->startOfDay();

        return [
            'Anmeldung-ID' => $anmeldung->id,
            'Person-ID' => $person->id,
            'Nachname' => $person->nachname,
            'Vorname' => $person->vorname,
            'Rufname' => $person->rufname,
            'Geburtsdatum' => $person->geburtsdatum?->format('d.m.Y'),
            'Alter' => $this->freizeit->alterBeiBeginn($person),
            'Geschlecht' => $geschlecht,
            'G' => $geschlecht !== null ? mb_strtoupper(mb_substr($geschlecht, 0, 1)) : null,
            'Status' => Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $anmeldung->status),
            'Aufgaben' => implode(', ', $anmeldung->aufgabentexte()) ?: null,
            'Begleitperson' => $anmeldung->status === Anmeldung::STATUS_BEGLEITPERSON ? 'J' : null,
            'Freizeitleiter' => in_array(Anmeldung::AUFGABE_FREIZEITLEITER, $anmeldung->aufgaben ?? [], false) ? 'ja' : null,
            'Straße' => $adresse?->strasse,
            'Hausnummer' => $adresse ? $this->hausnummer($adresse) : null,
            'Buchstabe' => $adresse?->hausnummer_zusatz,
            'PLZ' => $adresse?->plz,
            'Ort' => $adresse?->ort,
            'Bezirk' => $adresse?->regierungsbezirk,
            'Kreis' => $adresse?->kreis,
            'Bundesland' => $adresse?->bundesland,
            'Gemeindeschlüssel' => $adresse?->kommune_schluessel,
            'Vorwahl' => $rufnummer?->vorwahl,
            'Rufnummer' => $rufnummer ? trim($rufnummer->rufnummer.($rufnummer->durchwahl ? '-'.$rufnummer->durchwahl : '')) : null,
            'Telefon' => $rufnummer ? trim(($rufnummer->vorwahl ? '('.$rufnummer->vorwahl.') ' : '').$rufnummer->rufnummer.($rufnummer->durchwahl ? '-'.$rufnummer->durchwahl : '')) : null,
            'E-Mail' => $mail?->adresse,
            'Anmeldedatum' => $anmeldung->angemeldet_am?->format('d.m.Y'),
            'Tage vor Freizeit' => $anmeldung->angemeldet_am && $beginn ? (int) $anmeldung->angemeldet_am->copy()->startOfDay()->diffInDays($beginn, false) : null,
            'Elternbestätigung' => $anmeldung->elternbestaetigung ? 'ja' : 'nein',
            'Gruppe' => $gruppe?->titel,
            'Gruppen-ID' => $gruppe?->id,
            'Offener Betrag' => null,
            'Hinweistext' => $anmeldung->hinweistext,
            // Zusammengesetzte Angaben wie in den Berichten
            'Name' => $person->name(),
            'Straße, Nr.' => $adresse ? trim($adresse->strasse.' '.$this->hausnummer($adresse).($adresse->hausnummer_zusatz ?? '')) ?: null : null,
            'PLZ, Ort' => $adresse ? trim($adresse->plz.' '.$adresse->ort) ?: null : null,
        ];
    }

    private function hausnummer(Adresse $adresse): ?string
    {
        return Kontaktangaben::hausnummer($adresse);
    }

    /** @template T of Adresse|Rufnummer|Emailadresse */
    private function aktuell(MorphToMany $beziehung, string $tabelle): Adresse|Rufnummer|Emailadresse|null
    {
        return Kontaktangaben::aktuell($beziehung, $tabelle);
    }
}
