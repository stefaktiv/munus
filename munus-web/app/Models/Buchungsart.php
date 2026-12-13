<?php

namespace App\Models;

use App\Buchhaltung\Teilnehmerkonto;

/**
 * Buchungsart (Munus 1: Buchungsart). Die Nummern sind fest, weil die Programmlogik an ihnen
 * hängt (z. B. 11 Teilnehmergebühren Geldeingang, 51 Teilnehmergebühren, 101 Ausgabe).
 * Angelegt werden Buchungsarten nur per Migration; ändern lassen sich Bezeichnung und
 * Vorgabewert.
 *
 * „euer“ trennt echte Einnahmen und Ausgaben von Forderungen (z. B. Teilnehmergebühren) und
 * Planwerten (Kostenrahmen, Kostenvoranschlag).
 *
 * @property int $id
 * @property string $titel
 * @property string $wert
 * @property bool $bei_anmeldung
 * @property bool $bei_anmeldung_manuell
 * @property bool $bei_storno
 * @property int $zielgruppe
 * @property bool $je_anmeldung
 * @property bool $titel_uebernehmen
 * @property bool $bei_freizeit
 * @property bool $bei_jugendring
 * @property bool $mit_person
 * @property bool $person_pflicht
 * @property bool $euer
 * @property bool $spendenquittung
 * @property bool $kostenvoranschlag
 */
class Buchungsart extends Modell
{
    public const EINNAHME = 1;

    public const TEILNEHMERGEBUEHREN_GELDEINGANG = 11;

    public const STORNOGEBUEHREN_GELDEINGANG = 13;

    /** Munus 1: Spende und Spende mit Verzicht auf Aufwendungsersatz (Zuwendungsbestätigung) */
    public const SPENDE = 21;

    public const SPENDE_VERZICHT_AUFWENDUNGSERSATZ = 22;

    public const TEILNEHMERGEBUEHREN = 51;

    public const TEILNEHMERGEBUEHREN_EXTRAKOSTEN = 52;

    public const STORNOGEBUEHREN = 53;

    public const MITARBEITERGEBUEHREN = 54;

    public const MITARBEITERGEBUEHREN_EXTRAKOSTEN = 55;

    public const KOSTENRAHMEN = 100;

    public const AUSGABE = 101;

    public const TEILNEHMERGEBUEHREN_RUECKZAHLUNG = 111;

    public const KOSTENVORANSCHLAG = 135;

    public const RABATT_TEILNEHMERGEBUEHREN = 151;

    public const FRUEHBUCHERRABATT = 153;

    public const RABATT_MITARBEITERGEBUEHREN = 155;

    public const MERKMALE = [
        'bei_anmeldung' => 'Anmeldung',
        'bei_anmeldung_manuell' => 'Bei der Anmeldung von Hand',
        'bei_storno' => 'Storno',
        'je_anmeldung' => 'Planwert je Anmeldung',
        'titel_uebernehmen' => 'Titel wird Buchungstext',
        'bei_freizeit' => 'Freizeit',
        'bei_jugendring' => 'Jugendring',
        'mit_person' => 'Person zuordenbar',
        'person_pflicht' => 'Person Pflicht',
        'euer' => 'EÜR',
        'spendenquittung' => 'Spende',
        'kostenvoranschlag' => 'Planung',
    ];

    /** Zielgruppen (Summe, z. B. 3 Teilnehmer und Begleitpersonen, 7 alle). */
    public const ZIELGRUPPE_TEILNEHMER = 1;

    public const ZIELGRUPPE_BEGLEITPERSON = 2;

    public const ZIELGRUPPE_MITARBEITER = 4;

    public const ZIELGRUPPE_ALLE = 7;

    /**
     * Wofür gebucht wird; danach richtet sich die Auswahl (Munus 1: Prod_Aufruf_Buchungsart).
     * „konto“: auf ein Buchungskonto, „person“: auf ein Buchungskonto mit Person, „freizeit“:
     * auf eine Freizeit oder Anmeldung, „planung“: Planwert der Kalkulation.
     */
    public const ZWECKE = ['konto', 'person', 'freizeit', 'planung'];

    public $incrementing = false;

    protected $table = 'buchungsarten';

    protected $fillable = ['titel', 'wert'];

    protected function casts(): array
    {
        return [
            'wert' => 'decimal:2', 'zielgruppe' => 'integer',
            ...array_fill_keys(array_keys(self::MERKMALE), 'boolean'),
        ];
    }

    /** Gehört zur Anmeldung, ist aber nicht für die Buchung von Hand vorgesehen (z. B. 51, 53, 154). */
    public function nurAutomatisch(): bool
    {
        return $this->bei_anmeldung && ! $this->bei_anmeldung_manuell;
    }

    /**
     * Passt die Art zum Zweck? Beim Verbuchen eines Umsatzes (Geldbewegung) entfallen Planwerte
     * und Forderungen (Munus 1: Merkmal Kostenvoranschlag).
     */
    public function passtZu(string $zweck, bool $umsatz = false): bool
    {
        if ($umsatz && $this->kostenvoranschlag) {
            return false;
        }

        return match ($zweck) {
            'konto' => ! $this->bei_anmeldung && ! $this->je_anmeldung,
            'person' => $this->mit_person && ! $this->bei_anmeldung,
            'freizeit' => $this->bei_freizeit || $this->bei_anmeldung,
            'planung' => $this->bei_freizeit && $this->kostenvoranschlag && ! $this->bei_anmeldung,
            default => false,
        };
    }

    /**
     * Wählbare Arten für einen Zweck; die Art einer bestehenden Buchung bleibt immer wählbar.
     *
     * @return list<int>
     */
    public static function erlaubt(string $zweck, bool $umsatz = false, ?int $aktuell = null): array
    {
        return self::query()->orderBy('id')->get()
            ->filter(fn (self $a): bool => $a->id === $aktuell || $a->passtZu($zweck, $umsatz))
            ->pluck('id')->values()->all();
    }

    /**
     * Auswahlliste für einen Zweck. Bei Freizeiten gegliedert wie in Munus 1: zuerst die Arten
     * der Freizeit, dann die üblichen der Anmeldung (Merkmal „Bei der Anmeldung von Hand“),
     * dann die übrigen der Anmeldung (sonst meist automatisch gebucht, z. B. 51, 53, 154).
     *
     * @return array<int|string, string|array<int, string>>
     */
    public static function auswahl(string $zweck, bool $umsatz = false, ?int $aktuell = null): array
    {
        $arten = self::query()->whereIn('id', self::erlaubt($zweck, $umsatz, $aktuell))->orderBy('id')->get();
        $text = fn (self $a): string => $a->id.' '.$a->titel;
        if ($zweck !== 'freizeit') {
            return $arten->mapWithKeys(fn (self $a): array => [$a->id => $text($a)])->all();
        }

        return collect([
            'Freizeit' => $arten->filter(fn (self $a): bool => ! $a->bei_anmeldung),
            'Anmeldung' => $arten->filter(fn (self $a): bool => $a->bei_anmeldung_manuell),
            'Anmeldung, seltener' => $arten->filter(fn (self $a): bool => $a->nurAutomatisch()),
        ])->filter(fn ($gruppe): bool => $gruppe->isNotEmpty())
            ->map(fn ($gruppe): array => $gruppe->mapWithKeys(fn (self $a): array => [$a->id => $text($a)])->all())->all();
    }

    /**
     * Passt die Art zur Anmeldung? Die Zielgruppe muss stimmen. Arten mit Bezug zum Storno
     * (Merkmal Storno, z. B. 13, und die Stornogebühren 53) nur bei abgesagten oder stornierten
     * Anmeldungen; dort sonst nur Arten für alle (11, 111).
     */
    public function passtZuAnmeldung(Anmeldung $anmeldung): bool
    {
        $gruppe = match (true) {
            $anmeldung->status >= Anmeldung::STATUS_MITARBEITER => self::ZIELGRUPPE_MITARBEITER,
            $anmeldung->status >= Anmeldung::STATUS_BEGLEITPERSON => self::ZIELGRUPPE_BEGLEITPERSON,
            default => self::ZIELGRUPPE_TEILNEHMER,
        };
        if (($this->zielgruppe & $gruppe) === 0) {
            return false;
        }
        $stornobezug = $this->bei_storno || in_array($this->id, Teilnehmerkonto::STORNOGEBUEHREN, true);
        $storniert = $anmeldung->absage || $anmeldung->stornierung;

        return $storniert ? ($stornobezug || $this->zielgruppe === self::ZIELGRUPPE_ALLE) : ! $stornobezug;
    }

    /** Vorzeichen des Betrags: unter 100 Einnahmen (+1), über 100 Ausgaben (-1), 100 beides (0). */
    public function vorzeichen(): int
    {
        return 100 <=> $this->id;
    }

    public function protokollhinweis(): string
    {
        return 'Buchungsart '.$this->id.' '.$this->titel;
    }
}
