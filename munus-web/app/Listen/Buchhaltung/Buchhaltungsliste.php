<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Liste;
use App\Models\Benutzer;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;

/**
 * Liste der Buchhaltung für ein Jahr (Munus 1: Prod_Bericht_Buchhaltung_Listen), wahlweise mit
 * einer Auswahl wie Buchungskonto, Schlagwort oder Finanzkonto.
 */
abstract class Buchhaltungsliste extends Liste
{
    use MitBuchhaltung;

    /** Gruppen der Auswahl auf der Seite „Listen“ der Buchhaltung. */
    public const GRUPPEN = ['euer' => 'Einnahmen-Überschuss-Rechnung', 'listen' => 'Listen', 'pruefung' => 'Prüflisten'];

    /** @var list<class-string<Buchhaltungsliste>> */
    public const ARTEN = [
        Euer::class,
        EuerKostenrahmen::class,
        EuerEinzelposten::class,
        AusserhalbEuer::class,
        BuchungskontoBuchungen::class,
        SchlagwortBuchungen::class,
        SchlagworteUebersicht::class,
        Umsatzliste::class,
        Finanzkontenuebersicht::class,
        GeloeschteBuchungen::class,
        Zuwendungsregister::class,
        OffeneUmsaetze::class,
        FehlendeBelege::class,
        OffeneTeilnehmerbetraege::class,
        Jahreswechsel::class,
        OffeneZuwendungen::class,
        SpenderOhneAnschrift::class,
        SpendenOhneSpender::class,
    ];

    public function __construct(public readonly int $jahr, public readonly ?int $auswahl = null) {}

    public static function gruppe(): string
    {
        return 'listen';
    }

    /** Auswahl, die die Liste verlangt: Bezeichnung und Werte. @return array{bezeichnung: string, optionen: array<int, string>}|null */
    public static function auswahlfeld(): ?array
    {
        return null;
    }

    public static function schluessel(): string
    {
        return Str::kebab(class_basename(static::class));
    }

    /** @return class-string<Buchhaltungsliste>|null */
    public static function klasse(string $schluessel): ?string
    {
        foreach (self::ARTEN as $klasse) {
            if ($klasse::schluessel() === $schluessel) {
                return $klasse;
            }
        }

        return null;
    }

    /** [Gruppe => [Schlüssel => Titel]] @return array<string, array<string, string>> */
    public static function auswahlliste(?Benutzer $benutzer): array
    {
        $liste = [];
        foreach (self::ARTEN as $klasse) {
            if ($klasse::erlaubt($benutzer)) {
                $liste[self::GRUPPEN[$klasse::gruppe()]][$klasse::schluessel()] = ($klasse::nummer() ? $klasse::nummer().' ' : '').$klasse::titel();
            }
        }

        return $liste;
    }

    public static function nummer(): ?int
    {
        return null;
    }

    public function beginn(): Carbon
    {
        return Carbon::create($this->jahr)->startOfYear();
    }

    public function ende(): Carbon
    {
        return Carbon::create($this->jahr)->endOfYear();
    }

    /** Untertitel unter der Überschrift. */
    public function untertitel(): string
    {
        return 'Jahr '.$this->jahr.' (01.01.'.$this->jahr.' bis 31.12.'.$this->jahr.')';
    }

    public function kopfdaten(): array
    {
        return [
            'verband' => self::veranstalter(),
            'ueberschrift' => $this->ueberschrift(),
            'freizeit' => $this->untertitel(),
            'id' => null,
            'erstellt' => self::erstellt(),
        ];
    }

    public function dateiname(string $endung): string
    {
        return self::dateinameAus($this->ueberschrift().' '.$this->jahr, $endung);
    }
}
