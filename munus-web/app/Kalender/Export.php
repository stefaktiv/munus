<?php

namespace App\Kalender;

use App\Models\KalenderAusnahme;
use App\Models\Kalendereintrag;
use App\Models\Katalogwert;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Sabre\VObject\Component\VCalendar;

/**
 * Kalendereinträge als ICS-Datei, z. B. für Outlook, Google oder das Handy. Serien werden als
 * Regel (RRULE) mit ihren Ausnahmen (EXDATE) ausgegeben, herausgelöste Termine als eigene
 * Termine. Uhrzeiten gelten als Ortszeit (ohne Zeitzone), damit Serien auch nach der Umstellung
 * auf Sommer- oder Winterzeit zur selben Uhrzeit stattfinden. Personen werden nicht ausgegeben.
 */
final class Export
{
    private const TAGE = [1 => 'SU', 2 => 'MO', 4 => 'TU', 8 => 'WE', 16 => 'TH', 32 => 'FR', 64 => 'SA'];

    /** @param  Collection<int, Kalendereintrag>  $eintraege */
    public static function ics(Collection $eintraege): string
    {
        $kalender = new VCalendar(['PRODID' => '-//Munus//Kalender//DE', 'CALSCALE' => 'GREGORIAN']);
        $kalender->add('X-WR-CALNAME', 'Munus');
        foreach ($eintraege as $e) {
            $e->loadMissing('ausnahmen');
            $ganztaegig = $e->ganztaegig || $e->beginn_zeit === null;
            $beginn = CarbonImmutable::parse($e->beginn_datum->toDateString().($ganztaegig ? '' : ' '.$e->beginn_zeit));
            $endeTag = CarbonImmutable::parse(($e->ende_datum ?? $e->beginn_datum)->toDateString());
            $ende = $ganztaegig ? $endeTag->addDay() : CarbonImmutable::parse($endeTag->toDateString().' '.($e->ende_zeit ?? $e->beginn_zeit));
            if (! $ganztaegig && $ende->lessThanOrEqualTo($beginn)) {
                $ende = $beginn->addHour();
            }

            $termin = $kalender->add('VEVENT', [
                'UID' => $e->uid ?? 'munus-kalender-'.$e->id,
                'DTSTAMP' => CarbonImmutable::parse($e->geaendert_am ?? 'now')->utc(),
                'SUMMARY' => $e->titel,
            ]);
            self::zeit($termin->add('DTSTART', $beginn), $ganztaegig);
            self::zeit($termin->add('DTEND', $ende), $ganztaegig);
            foreach (['LOCATION' => $e->ort, 'DESCRIPTION' => $e->beschreibung,
                'CATEGORIES' => $e->typ === null ? null : Katalogwert::klartext(Kalendereintrag::KATALOG_TYP, $e->typ)] as $feld => $wert) {
                if (filled($wert)) {
                    $termin->add($feld, $wert);
                }
            }
            if ($e->serie && ($regel = self::regel($e, $ganztaegig)) !== null) {
                $termin->add('RRULE', $regel);
                foreach ($e->ausnahmen as $a) {
                    /** @var KalenderAusnahme $a */
                    $tag = CarbonImmutable::parse($a->datum->toDateString().($ganztaegig ? '' : ' '.$e->beginn_zeit));
                    self::zeit($termin->add('EXDATE', $tag), $ganztaegig);
                }
            }
        }

        return $kalender->serialize();
    }

    /** Regel (RRULE) aus den Serienfeldern */
    public static function regel(Kalendereintrag $e, bool $ganztaegig = true): ?string
    {
        $teile = ['FREQ' => match ($e->serienmuster) {
            Serie::TAEGLICH => 'DAILY',
            Serie::WOECHENTLICH => 'WEEKLY',
            Serie::MONATLICH_TAG, Serie::MONATLICH_WOCHENTAG => 'MONTHLY',
            Serie::JAEHRLICH_TAG, Serie::JAEHRLICH_WOCHENTAG => 'YEARLY',
            default => null,
        }];
        if ($teile['FREQ'] === null) {
            return null;
        }
        if ((int) $e->serie_intervall > 1) {
            $teile['INTERVAL'] = (int) $e->serie_intervall;
        }
        $tage = array_values(array_filter(self::TAGE, fn (int $bit): bool => ((int) $e->serie_wochentage & $bit) !== 0, ARRAY_FILTER_USE_KEY));
        $instanz = (int) $e->serie_instanz >= 1 && (int) $e->serie_instanz <= 4 ? (string) $e->serie_instanz : '-1';
        match ($e->serienmuster) {
            Serie::WOECHENTLICH => $teile += ['BYDAY' => implode(',', $tage), 'WKST' => 'MO'],
            Serie::MONATLICH_TAG => $teile['BYMONTHDAY'] = (int) $e->serie_tag,
            Serie::MONATLICH_WOCHENTAG => $teile['BYDAY'] = $instanz.($tage[0] ?? 'MO'),
            Serie::JAEHRLICH_TAG => $teile += ['BYMONTH' => (int) $e->serie_monat, 'BYMONTHDAY' => (int) $e->serie_tag],
            default => $teile += ['BYMONTH' => (int) $e->serie_monat, 'BYDAY' => $instanz.($tage[0] ?? 'MO')],
        };
        if ((int) $e->serie_anzahl > 0) {
            $teile['COUNT'] = (int) $e->serie_anzahl;
        } elseif ($e->serie_ende !== null) {
            $teile['UNTIL'] = $e->serie_ende->format('Ymd').($ganztaegig ? '' : 'T235959');
        }

        return implode(';', array_map(fn (string $k, int|string $v): string => $k.'='.$v, array_keys($teile), $teile));
    }

    private static function zeit(mixed $eigenschaft, bool $ganztaegig): void
    {
        unset($eigenschaft['TZID']);
        if ($ganztaegig) {
            $eigenschaft['VALUE'] = 'DATE';
            $eigenschaft->setValue($eigenschaft->getDateTime()->format('Ymd'));
        } else {
            $eigenschaft->setValue($eigenschaft->getDateTime()->format('Ymd\THis'));
        }
    }
}
