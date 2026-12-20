<?php

namespace App\Freizeiten;

use App\Buchhaltung\Teilnehmerkonto;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Einstellung;
use Carbon\CarbonInterface;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Statuswechsel einer Anmeldung mit den Buchungen dazu, wie in Munus 1
 * (Prod_Update_PersFZ_Statusänderung und Anmeldemenü):
 *
 * - Stornieren (durch die Person): Gebühren und Rabatte fallen weg, dafür wird eine
 *   Stornogebühr nach der Stornostaffel gebucht (Art 53).
 * - Absage (durch den Veranstalter) und Warteliste: Gebühren, Rabatte und Stornogebühren fallen
 *   weg. Geldeingänge bleiben; ein Guthaben wird zurückgezahlt.
 * - Nachrücken und Wiederaufnahme: Gebühren, Frühbucherrabatt und Aufpreise werden neu gebucht.
 * - Wechsel zwischen Teilnehmer und Mitarbeiter: Gebühren nach dem neuen Status.
 *
 * Geldeingänge werden nicht umgebucht: Das Teilnehmerkonto rechnet sie ohnehin gegen die
 * Stornogebühr. Buchungen, die sich nicht mehr ändern lassen, werden storniert statt gelöscht.
 */
class Statuswechsel
{
    public const EINSTELLUNG_STAFFEL = 'anmeldung.stornostaffel';

    /**
     * Stornostaffel aus Munus 1: ab so vielen Tagen vor Beginn so viel Prozent des Preises.
     * Absteigend nach Tagen; der letzte Eintrag gilt bis zum Beginn.
     */
    public const STAFFEL = [['tage' => 60, 'prozent' => 10], ['tage' => 30, 'prozent' => 20], ['tage' => 15, 'prozent' => 40],
        ['tage' => 8, 'prozent' => 60], ['tage' => 0, 'prozent' => 80]];

    /** @return list<array{tage: int, prozent: float}> */
    public static function staffel(): array
    {
        $staffel = Einstellung::wert(self::EINSTELLUNG_STAFFEL);
        $staffel = is_array($staffel) && $staffel !== [] ? $staffel : self::STAFFEL;
        $staffel = array_map(fn (array $s): array => ['tage' => max(0, (int) $s['tage']), 'prozent' => (float) $s['prozent']], $staffel);
        usort($staffel, fn (array $a, array $b): int => $b['tage'] <=> $a['tage']);

        return $staffel;
    }

    /** Prozentsatz der Stornogebühr bei so vielen Tagen bis zum Beginn. */
    public static function prozent(int $tageBisBeginn): float
    {
        $staffel = self::staffel();
        foreach ($staffel as $stufe) {
            if ($tageBisBeginn >= $stufe['tage']) {
                return $stufe['prozent'];
            }
        }

        // Nach dem Beginn gilt die letzte Stufe.
        return $staffel === [] ? 0.0 : $staffel[array_key_last($staffel)]['prozent'];
    }

    /** Vorschlag für die Stornogebühr nach der Staffel; 0 ohne Preis oder Beginn. */
    public static function stornogebuehr(Anmeldung $anmeldung, CarbonInterface $storniertAm): float
    {
        $freizeit = $anmeldung->freizeit;
        $preis = (float) ($anmeldung->istMitarbeiter() ? $freizeit?->mitarbeiterpreis : $freizeit?->preis);
        if ($preis <= 0 || $freizeit?->beginn === null) {
            return 0.0;
        }
        $tage = (int) Carbon::parse($storniertAm)->startOfDay()->diffInDays($freizeit->beginn->copy()->startOfDay(), false);

        return round($preis * self::prozent($tage) / 100, 2);
    }

    /** Text zum Vorschlag, z. B. „40 % von 290,00 € (20 Tage vor Beginn)“. */
    public static function stornohinweis(Anmeldung $anmeldung, CarbonInterface $storniertAm): string
    {
        $freizeit = $anmeldung->freizeit;
        $preis = (float) ($anmeldung->istMitarbeiter() ? $freizeit?->mitarbeiterpreis : $freizeit?->preis);
        if ($preis <= 0 || $freizeit?->beginn === null) {
            return 'Die Freizeit hat keinen Preis, daher keine Stornogebühr.';
        }
        $tage = (int) Carbon::parse($storniertAm)->startOfDay()->diffInDays($freizeit->beginn->copy()->startOfDay(), false);
        $prozent = self::prozent($tage);

        return 'Nach der Stornostaffel '.str_replace('.', ',', (string) round($prozent, 2)).' % von '.Buchung::euro($preis)
            .' ('.($tage > 0 ? $tage.' Tage vor Beginn' : 'nach Beginn').').';
    }

    /** Stornieren auf Wunsch der Person, mit Stornogebühr (null: nach der Staffel). */
    public static function stornieren(Anmeldung $anmeldung, CarbonInterface $am, ?float $gebuehr = null): void
    {
        DB::transaction(function () use ($anmeldung, $am, $gebuehr): void {
            $anmeldung->update(['stornierung' => true, 'stornierung_am' => $am, 'absage' => false, 'warteliste' => false]);
            Teilnehmerkonto::forderungenEntfernen($anmeldung, 'Anmeldung storniert', mitStorno: true);
            self::stornogebuehrBuchen($anmeldung, $gebuehr ?? self::stornogebuehr($anmeldung, $am));
        });
    }

    /** Stornodatum ändern: Stornogebühr neu berechnen (null: nach der Staffel). */
    public static function stornodatumAendern(Anmeldung $anmeldung, CarbonInterface $am, ?float $gebuehr = null): void
    {
        DB::transaction(function () use ($anmeldung, $am, $gebuehr): void {
            $anmeldung->update(['stornierung_am' => $am]);
            Teilnehmerkonto::stornogebuehrenEntfernen($anmeldung, 'Stornodatum geändert');
            self::stornogebuehrBuchen($anmeldung, $gebuehr ?? self::stornogebuehr($anmeldung, $am));
        });
    }

    /** Absage durch den Veranstalter: keine Gebühren, keine Stornogebühr. */
    public static function absagen(Anmeldung $anmeldung, CarbonInterface $am, ?string $grund = null): void
    {
        DB::transaction(function () use ($anmeldung, $am, $grund): void {
            $anmeldung->update(['absage' => true, 'absage_am' => $am, 'absage_grund' => $grund, 'stornierung' => false, 'warteliste' => false]);
            Teilnehmerkonto::forderungenEntfernen($anmeldung, 'Anmeldung abgesagt', mitStorno: true);
        });
    }

    /** Von Hand auf die Warteliste: keine Gebühren, solange die Person dort steht. */
    public static function aufWarteliste(Anmeldung $anmeldung): void
    {
        DB::transaction(function () use ($anmeldung): void {
            $anmeldung->update(['warteliste' => true, 'absage' => false, 'stornierung' => false]);
            Teilnehmerkonto::forderungenEntfernen($anmeldung, 'Auf die Warteliste gesetzt', mitStorno: true);
        });
    }

    /** Von der Warteliste nachrücken: Gebühren buchen. */
    public static function nachruecken(Anmeldung $anmeldung): void
    {
        DB::transaction(function () use ($anmeldung): void {
            $anmeldung->update(['warteliste' => false]);
            self::neuBuchen($anmeldung, 'Von der Warteliste nachgerückt');
        });
    }

    /**
     * Absage oder Stornierung zurücknehmen. Ist für einen Teilnehmer kein Platz frei, kommt er auf
     * die Warteliste (ohne Gebühren). @return bool true, wenn die Person auf der Warteliste steht
     */
    public static function wiederaufnehmen(Anmeldung $anmeldung): bool
    {
        return DB::transaction(function () use ($anmeldung): bool {
            $warteliste = ! $anmeldung->istMitarbeiter()
                && ($anmeldung->warteliste || ! $anmeldung->freizeit->hatPlatzFuer($anmeldung->person?->geschlecht));
            $anmeldung->update(['absage' => false, 'stornierung' => false, 'warteliste' => $warteliste]);
            if ($warteliste) {
                Teilnehmerkonto::forderungenEntfernen($anmeldung, 'Wieder aufgenommen, auf der Warteliste', mitStorno: true);
            } else {
                self::neuBuchen($anmeldung, 'Wieder aufgenommen');
            }

            return $warteliste;
        });
    }

    /**
     * Status ändern (Teilnehmer, Begleitperson, Mitarbeiter, Referent). Mitarbeiter stehen nie auf
     * der Warteliste, Teilnehmer haben keine Aufgaben. Kommt ein Teilnehmer neu dazu und ist kein
     * Platz frei, steht er auf der Warteliste. @return bool true, wenn die Person auf der Warteliste steht
     */
    public static function statusAendern(Anmeldung $anmeldung, int $status): bool
    {
        return DB::transaction(function () use ($anmeldung, $status): bool {
            $vorher = $anmeldung->istMitarbeiter();
            $anmeldung->status = $status;
            $mitarbeiter = $anmeldung->istMitarbeiter();
            if ($mitarbeiter) {
                $anmeldung->warteliste = false;
            } else {
                $anmeldung->aufgaben = null;
                if ($vorher && ! $anmeldung->absage && ! $anmeldung->stornierung) {
                    $anmeldung->warteliste = ! $anmeldung->freizeit->hatPlatzFuer($anmeldung->person?->geschlecht);
                }
            }
            $anmeldung->save();

            if ($anmeldung->absage || $anmeldung->stornierung) {
                return false;
            }
            if ($anmeldung->warteliste) {
                Teilnehmerkonto::forderungenEntfernen($anmeldung, 'Status geändert, auf der Warteliste');
            } elseif ($vorher !== $mitarbeiter) {
                self::neuBuchen($anmeldung, 'Status geändert');
            }

            return $anmeldung->warteliste;
        });
    }

    /** Gebühren und Rabatte zurücknehmen und nach dem aktuellen Stand neu buchen. */
    private static function neuBuchen(Anmeldung $anmeldung, string $hinweis): void
    {
        Teilnehmerkonto::forderungenEntfernen($anmeldung, $hinweis, mitStorno: true);
        Teilnehmerkonto::forderungenBuchen($anmeldung->refresh());
    }

    private static function stornogebuehrBuchen(Anmeldung $anmeldung, float $betrag): void
    {
        $betrag = round($betrag, 2);
        if ($betrag <= 0) {
            return;
        }
        Buchung::automatisch(fn (): Buchung => Buchung::query()->create(['datum' => today()->toDateString(), 'betrag' => $betrag,
            'buchungsart_id' => Buchungsart::STORNOGEBUEHREN, 'anmeldung_id' => $anmeldung->id, 'text' => 'Stornogebühren']));
    }
}
