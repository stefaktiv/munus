<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Umsatz;

/** Prüfliste: Umsätze des Jahres, die nicht oder nur teilweise verbucht sind. */
class OffeneUmsaetze extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Nicht oder teilweise verbuchte Umsätze';
    }

    public static function gruppe(): string
    {
        return 'pruefung';
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Datum', 1100, 'Datum'),
            new Spalte('Finanzkonto', 2800, 'Finanzkonto'),
            new Spalte('Gegenkonto', 2600, 'Gegenkonto'),
            new Spalte('Verwendungszweck', 3600, 'Verwendungszweck'),
            new Spalte('Betrag', 1300, 'Betrag', 'rechts'),
            new Spalte('Nicht verbucht', 1400, 'Nicht verbucht', 'rechts'),
        ];
    }

    public function datensaetze(): array
    {
        return Umsatz::query()->with('konto')
            ->whereBetween('buchungstag', [$this->beginn()->toDateString(), $this->ende()->toDateString()])
            ->where('anfangsbestand', false)
            ->whereRaw('umsaetze.betrag <> '.Umsatz::verbuchtSql())
            ->orderBy('buchungstag')->orderBy('id')->get()
            ->map(fn (Umsatz $u): array => ['Umsatz-ID' => $u->id, 'Datum' => $u->buchungstag->format('d.m.Y'),
                'Finanzkonto' => $u->konto ? Umsatz::kontobezeichnung($u->konto) : null, 'Gegenkonto' => $u->gegenkonto_name,
                'Verwendungszweck' => $u->verwendungszweck, 'Betrag' => self::euro($u->betrag), 'Nicht verbucht' => self::euro($u->restbetrag())])
            ->all();
    }
}
