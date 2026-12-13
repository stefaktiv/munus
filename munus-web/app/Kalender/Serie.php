<?php

namespace App\Kalender;

use App\Models\Kalendereintrag;
use Carbon\CarbonImmutable;
use Generator;

/**
 * Serien im Kalender (Munus 1: Kalender_Serienmuster_Termine, Kalender_Serie_Text und
 * Prod_Update_Kalender_Serienende). Muster nach Katalog 46, angelehnt an Outlook:
 *
 * - 10 täglich: alle <Intervall> Tage
 * - 20 wöchentlich: alle <Intervall> Wochen an den gewählten Wochentagen (Wochen beginnen am Montag)
 * - 30 monatlich am Tag: alle <Intervall> Monate am <Tag>. (zu groß: letzter Tag des Monats)
 * - 31 monatlich am Wochentag: alle <Intervall> Monate am <Instanz>. <Wochentag> (5 = letzter)
 * - 40 jährlich am Tag: alle <Intervall> Jahre am <Tag>.<Monat>.
 * - 41 jährlich am Wochentag: alle <Intervall> Jahre am <Instanz>. <Wochentag> im <Monat>
 *
 * Wochentage wie in Outlook als Summe: So 1, Mo 2, Di 4, Mi 8, Do 16, Fr 32, Sa 64.
 */
final class Serie
{
    public const TAEGLICH = 10;

    public const WOECHENTLICH = 20;

    public const MONATLICH_TAG = 30;

    public const MONATLICH_WOCHENTAG = 31;

    public const JAEHRLICH_TAG = 40;

    public const JAEHRLICH_WOCHENTAG = 41;

    public const MUSTER = [self::TAEGLICH, self::WOECHENTLICH, self::MONATLICH_TAG, self::MONATLICH_WOCHENTAG,
        self::JAEHRLICH_TAG, self::JAEHRLICH_WOCHENTAG];

    /** Wochentage als Bit => Kurzform, in der Reihenfolge Montag bis Sonntag */
    public const WOCHENTAGE = [2 => 'Mo', 4 => 'Di', 8 => 'Mi', 16 => 'Do', 32 => 'Fr', 64 => 'Sa', 1 => 'So'];

    public const WOCHENTAGE_LANG = [2 => 'Montag', 4 => 'Dienstag', 8 => 'Mittwoch', 16 => 'Donnerstag', 32 => 'Freitag',
        64 => 'Samstag', 1 => 'Sonntag'];

    public const INSTANZEN = [1 => 'ersten', 2 => 'zweiten', 3 => 'dritten', 4 => 'vierten', 5 => 'letzten'];

    public const MONATE = [1 => 'Januar', 2 => 'Februar', 3 => 'März', 4 => 'April', 5 => 'Mai', 6 => 'Juni', 7 => 'Juli',
        8 => 'August', 9 => 'September', 10 => 'Oktober', 11 => 'November', 12 => 'Dezember'];

    /** Höchstzahl der Perioden, die durchlaufen werden (wie in Munus 1) */
    private const HOECHSTENS = 100000;

    /** Bit des Wochentags (So 1 … Sa 64) */
    public static function bit(CarbonImmutable $tag): int
    {
        return 1 << $tag->dayOfWeek;
    }

    /** Die wievielte Woche im Monat (1 bis 4, sonst 5 = letzte) */
    public static function instanz(CarbonImmutable $tag): int
    {
        return min(5, intdiv($tag->day - 1, 7) + 1);
    }

    /**
     * Beginntage der Termine nach dem Muster, aufsteigend, ab $von (Termine, die vor $von
     * beginnen und hineinreichen, eingeschlossen) bis $bis. Serienende und Ausnahmen bleiben
     * hier unberücksichtigt.
     *
     * @return Generator<int, CarbonImmutable>
     */
    public static function muster(Kalendereintrag $e, ?CarbonImmutable $von = null, ?CarbonImmutable $bis = null): Generator
    {
        if (! $e->serie || ! in_array($e->serienmuster, self::MUSTER, true)) {
            return;
        }
        $beginn = CarbonImmutable::parse($e->beginn_datum)->startOfDay();
        $dauer = self::dauer($e);
        $fenster = ($von ?? $beginn)->startOfDay()->subDays($dauer);
        $bis = ($bis ?? CarbonImmutable::create(9999, 12, 31))->startOfDay();
        $intervall = max(1, (int) $e->serie_intervall);
        $tage = (int) $e->serie_wochentage;
        $muster = $e->serienmuster;

        if (in_array($muster, [self::TAEGLICH, self::WOECHENTLICH], true)) {
            $bezug = $muster === self::TAEGLICH ? $beginn : $beginn->startOfWeek(CarbonImmutable::MONDAY);
            $schritt = $muster === self::TAEGLICH ? $intervall : 7 * $intervall;
            $p = max(0, intdiv((int) $bezug->diffInDays($fenster, false), $schritt));
        } else {
            $monat = in_array($muster, [self::JAEHRLICH_TAG, self::JAEHRLICH_WOCHENTAG], true)
                ? self::zahl($e->serie_monat, 1, 12) ?? $beginn->month : $beginn->month;
            $bezug = CarbonImmutable::create($beginn->year, $monat, 1);
            $schritt = in_array($muster, [self::MONATLICH_TAG, self::MONATLICH_WOCHENTAG], true) ? $intervall : 12 * $intervall;
            $p = max(0, intdiv((int) $bezug->diffInMonths($fenster, false), $schritt) - 1);
        }

        for ($ende = $p + self::HOECHSTENS; $p < $ende; $p++) {
            $kandidaten = match ($muster) {
                self::TAEGLICH => [$bezug->addDays($p * $schritt)],
                self::WOECHENTLICH => self::wochentage($bezug->addDays($p * $schritt), $tage),
                self::MONATLICH_TAG, self::JAEHRLICH_TAG => [self::amTag($bezug->addMonths($p * $schritt), (int) ($e->serie_tag ?? $beginn->day))],
                default => array_filter([self::amWochentag($bezug->addMonths($p * $schritt), (int) ($e->serie_instanz ?? 1), $tage)]),
            };
            $periode = $muster === self::WOECHENTLICH || $muster === self::TAEGLICH ? $bezug->addDays($p * $schritt) : $bezug->addMonths($p * $schritt);
            if ($periode->greaterThan($bis) || $periode->year > 9999) {
                return;
            }
            foreach ($kandidaten as $tag) {
                if ($tag->greaterThan($bis)) {
                    return;
                }
                if ($tag->greaterThanOrEqualTo($beginn) && $tag->greaterThanOrEqualTo($fenster)) {
                    yield $tag;
                }
            }
        }
    }

    /** Dauer eines Termins in Tagen (0 = endet am selben Tag) */
    public static function dauer(Kalendereintrag $e): int
    {
        if ($e->ende_datum === null) {
            return 0;
        }

        return max(0, (int) CarbonImmutable::parse($e->beginn_datum)->startOfDay()->diffInDays(CarbonImmutable::parse($e->ende_datum)->startOfDay(), false));
    }

    /** Letzter Termin einer Serie, die nach einer Anzahl von Terminen endet (Ausnahmen zählen mit) */
    public static function letzterTermin(Kalendereintrag $e): ?CarbonImmutable
    {
        $anzahl = (int) $e->serie_anzahl;
        if ($anzahl < 1) {
            return null;
        }
        $n = 0;
        foreach (self::muster($e) as $tag) {
            if (++$n === $anzahl) {
                return $tag;
            }
        }

        return null;
    }

    /** Die Serie in Worten, z. B. „alle 2 Wochen am Mo, Do, ab 05.01.2027, 10 Termine“ */
    public static function text(Kalendereintrag $e): ?string
    {
        if (! $e->serie || ! in_array($e->serienmuster, self::MUSTER, true)) {
            return null;
        }
        $n = max(1, (int) $e->serie_intervall);
        $tage = (int) $e->serie_wochentage;
        $kurz = implode(', ', array_values(array_filter(self::WOCHENTAGE, fn (int $bit): bool => ($tage & $bit) !== 0, ARRAY_FILTER_USE_KEY))) ?: '?';
        $wochentag = self::WOCHENTAGE_LANG[$tage] ?? '?';
        $instanz = ((int) $e->serie_instanz >= 1 && (int) $e->serie_instanz <= 4) ? $e->serie_instanz.'.' : 'letzten';
        $beginn = CarbonImmutable::parse($e->beginn_datum);
        $tag = (int) ($e->serie_tag ?? $beginn->day);
        $monat = self::zahl($e->serie_monat, 1, 12) ?? $beginn->month;

        $text = match ($e->serienmuster) {
            self::TAEGLICH => $n === 1 ? 'täglich' : 'alle '.$n.' Tage',
            self::WOECHENTLICH => ($n === 1 ? 'wöchentlich' : 'alle '.$n.' Wochen').' am '.$kurz,
            self::MONATLICH_TAG => ($n === 1 ? 'monatlich' : 'alle '.$n.' Monate').' am '.$tag.'.',
            self::MONATLICH_WOCHENTAG => ($n === 1 ? 'monatlich' : 'alle '.$n.' Monate').' am '.$instanz.' '.$wochentag,
            self::JAEHRLICH_TAG => ($n === 1 ? 'jährlich' : 'alle '.$n.' Jahre').' am '.sprintf('%02d.%02d.', $tag, $monat),
            default => ($n === 1 ? 'jährlich' : 'alle '.$n.' Jahre').' am '.$instanz.' '.$wochentag.' im '.self::MONATE[$monat],
        };
        $text .= ', ab '.$beginn->format('d.m.Y');
        if ((int) $e->serie_anzahl > 0) {
            $text .= ', '.$e->serie_anzahl.' Termine';
        } elseif ($e->serie_ende !== null) {
            $text .= ', bis '.CarbonImmutable::parse($e->serie_ende)->format('d.m.Y');
        }

        return $text;
    }

    /** @return list<CarbonImmutable> */
    private static function wochentage(CarbonImmutable $montag, int $tage): array
    {
        $liste = [];
        for ($k = 0; $k < 7; $k++) {
            if (($tage & (1 << (($k + 1) % 7))) !== 0) {
                $liste[] = $montag->addDays($k);
            }
        }

        return $liste;
    }

    private static function amTag(CarbonImmutable $monatsanfang, int $tag): CarbonImmutable
    {
        return $monatsanfang->addDays(max(1, min($tag, $monatsanfang->daysInMonth)) - 1);
    }

    private static function amWochentag(CarbonImmutable $monatsanfang, int $instanz, int $tage): ?CarbonImmutable
    {
        $ziel = array_search($tage, [1, 2, 4, 8, 16, 32, 64], true);
        if ($ziel === false) {
            return null;
        }
        if ($instanz >= 1 && $instanz <= 4) {
            return $monatsanfang->addDays(($ziel - $monatsanfang->dayOfWeek + 7) % 7 + 7 * ($instanz - 1));
        }
        $letzter = $monatsanfang->endOfMonth()->startOfDay();

        return $letzter->subDays(($letzter->dayOfWeek - $ziel + 7) % 7);
    }

    private static function zahl(mixed $wert, int $min, int $max): ?int
    {
        return is_numeric($wert) && (int) $wert >= $min && (int) $wert <= $max ? (int) $wert : null;
    }
}
