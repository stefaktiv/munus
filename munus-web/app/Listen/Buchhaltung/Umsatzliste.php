<?php

namespace App\Listen\Buchhaltung;

use App\Listen\Spalte;
use App\Models\Konto;
use App\Models\Umsatz;

/** Munus 1: „Umsatzliste“ eines Finanzkontos für ein Jahr mit laufendem Stand und Stand der Verbuchung. */
class Umsatzliste extends Buchhaltungsliste
{
    public static function titel(): string
    {
        return 'Umsätze eines Finanzkontos';
    }

    public static function auswahlfeld(): ?array
    {
        return ['bezeichnung' => 'Finanzkonto', 'optionen' => Umsatz::finanzkonten()->get()
            ->mapWithKeys(fn (Konto $k): array => [$k->id => Umsatz::kontobezeichnung($k)])->all()];
    }

    public function ueberschrift(): string
    {
        $konto = Konto::query()->find($this->auswahl);

        return 'Umsätze '.($konto ? Umsatz::kontobezeichnung($konto) : '?');
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(),
            new Spalte('Datum', 1100, 'Datum'),
            new Spalte('Gegenkonto', 3000, 'Gegenkonto'),
            new Spalte('Verwendungszweck', 4800, 'Verwendungszweck'),
            new Spalte('Betrag', 1400, 'Betrag', 'rechts'),
            new Spalte('Stand', 1400, 'Stand', 'rechts'),
            new Spalte('Verbucht', 1100, 'Verbucht'),
        ];
    }

    public function datensaetze(): array
    {
        $konto = Konto::query()->find($this->auswahl);
        if ($konto === null) {
            return [];
        }
        $stand = Umsatz::kassenstand($konto, $this->beginn()->copy()->subDay());
        $zeilen = [['_fett' => true, 'Gegenkonto' => 'Stand am 01.01.'.$this->jahr, 'Stand' => self::euro($stand)]];
        $umsaetze = Umsatz::query()->where('konto_id', $konto->id)
            ->whereBetween('buchungstag', [$this->beginn()->toDateString(), $this->ende()->toDateString()])
            ->orderBy('buchungstag')->orderBy('id')->get();
        foreach ($umsaetze as $u) {
            $stand += (float) $u->betrag;
            $zeilen[] = ['Umsatz-ID' => $u->id, 'Datum' => $u->buchungstag->format('d.m.Y'), 'Gegenkonto' => $u->gegenkonto_name,
                'Verwendungszweck' => $u->verwendungszweck, 'Betrag' => self::euro($u->betrag), 'Stand' => self::euro($stand),
                'Verbucht' => $u->anfangsbestand ? 'Anfangsbestand' : $u->stand()];
        }
        $zeilen[] = ['_fett' => true, 'Gegenkonto' => 'Stand am 31.12.'.$this->jahr, 'Betrag' => self::euro($umsaetze->sum('betrag')), 'Stand' => self::euro($stand)];

        return $zeilen;
    }
}
