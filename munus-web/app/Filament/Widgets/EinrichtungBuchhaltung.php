<?php

namespace App\Filament\Widgets;

use App\Buchhaltung\Zuwendungen;
use App\Filament\Resources\Buchungskategorien\BuchungskategorieResource;
use App\Filament\Resources\Umsaetze\UmsatzResource;
use App\Filament\Resources\Zuwendungsbestaetigungen\ZuwendungsbestaetigungResource;
use App\Models\Buchung;
use App\Models\Buchungskategorie;
use App\Models\Konto;
use App\Models\Umsatz;
use Filament\Widgets\Widget;

/**
 * Auf der Übersicht für Benutzer mit Buchhaltungsrecht: was vor dem Start mit der Buchhaltung
 * noch einzurichten ist. Verschwindet, sobald alles erledigt ist.
 */
class EinrichtungBuchhaltung extends Widget
{
    protected static bool $isLazy = false;

    protected static ?int $sort = 2;

    protected int|string|array $columnSpan = 'full';

    protected string $view = 'widgets.einrichtung-buchhaltung';

    public static function canView(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Buchung::class) && static::offen() !== [];
    }

    /** Offene Punkte: [Text, Ziel] @return list<array{string, string}> */
    public static function offen(): array
    {
        $punkte = [];
        if (! Buchungskategorie::query()->exists()) {
            $punkte[] = ['Kontenrahmen anlegen (Buchungskategorien und Buchungskonten), z. B. mit „Vorlage übernehmen“.', BuchungskategorieResource::getUrl()];
        }
        $konten = Umsatz::finanzkonten()->get();
        if ($konten->isEmpty()) {
            $punkte[] = ['Finanzkonten anlegen: Konto mit „Onlinebanking“ oder als „Barkonto“, z. B. beim eigenen Verband im Bereich „Konten“.', UmsatzResource::getUrl()];
        }
        foreach ($konten as $konto) {
            /** @var Konto $konto */
            if (Umsatz::anfangsbestandVon($konto->id) === null && ! $konto->umsaetze()->exists()) {
                $punkte[] = ['Anfangsbestand erfassen: '.Umsatz::kontobezeichnung($konto).' (oder den ersten Kontoauszug einlesen).', UmsatzResource::getUrl()];
            }
        }
        if (Zuwendungen::maengel() !== []) {
            $punkte[] = ['Einstellungen der Zuwendungsbestätigungen ergänzen (Aussteller, Finanzamt, Unterzeichner).', ZuwendungsbestaetigungResource::getUrl()];
        }

        return $punkte;
    }
}
