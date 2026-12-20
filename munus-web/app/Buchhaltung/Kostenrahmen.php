<?php

namespace App\Buchhaltung;

use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungsjahr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Munus 1: „Kostenrahmen übernehmen“. Der Kostenrahmen eines Jahres entsteht aus einem früheren
 * Jahr, entweder aus dessen tatsächlichen Werten (Ist der EÜR je Buchungskonto) oder aus dessen
 * Kostenrahmen (Soll). Übernommen werden nur Konten mit einem Wert; ein vorhandener Kostenrahmen
 * dieser Konten im Zieljahr wird überschrieben, andere Konten bleiben unverändert.
 */
class Kostenrahmen
{
    public const IST = 'ist';

    public const SOLL = 'soll';

    public const BASEN = [self::IST => 'Aus dem Ist (tatsächliche Werte)', self::SOLL => 'Aus dem Kostenrahmen (Soll)'];

    /** Summen je Buchungskonto im Jahr @return array<int, float> */
    public static function summen(int $jahr, string $basis): array
    {
        $abfrage = Buchung::query()->join('buchungsarten', 'buchungsarten.id', '=', 'buchungen.buchungsart_id')
            ->whereNotNull('buchungen.buchungskonto_id')
            ->whereBetween('buchungen.datum', [$jahr.'-01-01', $jahr.'-12-31']);
        $basis === self::SOLL
            ? $abfrage->where('buchungsarten.id', Buchungsart::KOSTENRAHMEN)
            : $abfrage->where('buchungsarten.euer', true)->where('buchungsarten.kostenvoranschlag', false);

        return $abfrage->groupBy('buchungen.buchungskonto_id')
            ->selectRaw('buchungen.buchungskonto_id as konto, sum(buchungen.betrag) as summe')
            ->pluck('summe', 'konto')->map(fn ($s): float => round((float) $s, 2))
            ->filter(fn (float $s): bool => $s !== 0.0)->all();
    }

    /** Übernimmt den Kostenrahmen; liefert die Zahl der Konten. */
    public static function uebernehmen(int $quelljahr, int $zieljahr, string $basis): int
    {
        if ($quelljahr === $zieljahr) {
            throw ValidationException::withMessages(['quelljahr' => 'Bitte ein anderes Jahr als das Zieljahr wählen.']);
        }
        if (Buchungsjahr::istGesperrt($zieljahr)) {
            throw ValidationException::withMessages(['zieljahr' => "Das Buchungsjahr {$zieljahr} ist abgeschlossen."]);
        }
        $summen = self::summen($quelljahr, $basis);
        if ($summen === []) {
            throw ValidationException::withMessages(['quelljahr' => $basis === self::SOLL
                ? "Im Jahr {$quelljahr} gibt es keinen Kostenrahmen, der sich übernehmen lässt."
                : "Im Jahr {$quelljahr} gibt es keine Buchungen auf Buchungskonten, die sich übernehmen lassen."]);
        }

        DB::transaction(function () use ($summen, $zieljahr): void {
            foreach ($summen as $konto => $betrag) {
                $vorhanden = Buchung::query()->where('buchungsart_id', Buchungsart::KOSTENRAHMEN)->where('buchungskonto_id', $konto)
                    ->whereBetween('datum', [$zieljahr.'-01-01', $zieljahr.'-12-31'])->orderBy('datum')->orderBy('id')->get();
                $erste = $vorhanden->shift();
                $vorhanden->each->delete();
                if ($erste !== null) {
                    $erste->update(['betrag' => $betrag]);
                } else {
                    Buchung::query()->create(['datum' => $zieljahr.'-01-01', 'betrag' => $betrag, 'buchungsart_id' => Buchungsart::KOSTENRAHMEN,
                        'buchungskonto_id' => $konto, 'text' => 'Kostenrahmen']);
                }
            }
        });

        return count($summen);
    }
}
