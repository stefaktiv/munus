<?php

namespace App\Filament\Versand;

use App\Versand\Empfaenger;
use App\Versand\Empfaengerauswahl;
use Closure;
use Filament\Forms\Components\Field;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\Utilities\Get;
use Illuminate\Support\Collection;

/** Formularfelder der Empfängerauswahl, gemeinsam für „Drucken“ und „Serienmail“. */
class Empfaengerfelder
{
    public const FELDER = ['kreis', 'freizeit_id', 'funktionen', 'verband_id', 'monat', 'personen', 'newsletter_id', 'newslettersperre'];

    /**
     * @param  bool  $mitNewsletter  Abonnenten eines Newsletters als Empfängerkreis (nur Serienmail)
     * @return list<Component|Field>
     */
    public static function felder(string $sperreText = 'Adressen mit Newslettersperre auslassen', bool $mitNewsletter = false): array
    {
        $kreis = fn (string ...$kreise): Closure => fn (Get $get): bool => in_array($get('kreis'), $kreise, true);

        return [
            Select::make('kreis')->label('Empfängerkreis')->required()->native(false)->live()
                ->options(fn (Get $get): array => array_filter(Empfaengerauswahl::KREISE,
                    fn (string $k): bool => ($k !== 'personen' || (array) $get('personen') !== []) && ($k !== 'newsletter' || $mitNewsletter),
                    ARRAY_FILTER_USE_KEY)),
            Select::make('newsletter_id')->label('Newsletter')->native(false)->live()
                ->options(fn (): array => Empfaengerauswahl::newsletter())
                ->visible($kreis('newsletter'))->required($kreis('newsletter')),
            Select::make('freizeit_id')->label('Freizeit')->native(false)->searchable()->live()
                ->options(fn (): array => Empfaengerauswahl::freizeiten())
                ->visible($kreis('teilnehmer', 'mitarbeiter'))->required($kreis('teilnehmer', 'mitarbeiter')),
            Select::make('funktionen')->label('Funktionen')->multiple()->native(false)->searchable()->live()
                ->placeholder('Alle Funktionen')->options(fn (): array => Empfaengerauswahl::funktionen())
                ->visible($kreis('gemeindemitarbeiter')),
            Select::make('verband_id')->label('Verband')->native(false)->live()->placeholder('Alle Verbände')
                ->options(fn (): array => Empfaengerauswahl::verbaende())->visible($kreis('verbandsmitarbeiter')),
            Select::make('monat')->label('Monat')->native(false)->live()->required($kreis('geburtstage'))
                ->options(array_combine(range(1, 12), ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli',
                    'August', 'September', 'Oktober', 'November', 'Dezember']))
                ->visible($kreis('geburtstage')),
            Toggle::make('newslettersperre')->label($sperreText)->live()->columnSpanFull()
                ->hidden($kreis('newsletter'))
                ->helperText($mitNewsletter ? 'An Abonnenten eines Newsletters geht die Mail immer als Newsletter.' : null),
        ];
    }

    /** @return array<string, mixed> */
    public static function daten(Get $get): array
    {
        $daten = [];
        foreach (self::FELDER as $feld) {
            $daten[$feld] = $get($feld);
        }

        return $daten;
    }

    /** @return Collection<int, Empfaenger> */
    public static function liste(Get $get): Collection
    {
        return blank($get('kreis')) ? collect() : Empfaengerauswahl::empfaenger(self::daten($get));
    }
}
