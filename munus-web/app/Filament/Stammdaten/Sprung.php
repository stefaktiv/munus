<?php

namespace App\Filament\Stammdaten;

use App\Filament\Resources\Personen\PersonResource;
use App\Models\Adresse;
use App\Models\Einstellung;
use App\Models\Person;
use Closure;
use Filament\Actions\Action;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Model;

/**
 * Kleine Symbole für den direkten Sprung (wie in Munus 1): zur Person und zur Adresse auf einer
 * Karte. Der Kartendienst steht unter „Einstellungen“; die Adresse geht erst beim Klick an ihn.
 */
final class Sprung
{
    public const EINSTELLUNG_KARTE = 'karte.dienst';

    public const EINSTELLUNG_KARTE_ADRESSE = 'karte.adresse';

    /** Kartendienste: Schlüssel => [Bezeichnung, Adresse mit {adresse}] */
    public const KARTENDIENSTE = [
        'osm' => ['OpenStreetMap', 'https://www.openstreetmap.org/search?query={adresse}'],
        'google' => ['Google Maps', 'https://www.google.com/maps/search/?api=1&query={adresse}'],
        'eigene' => ['Eigene Adresse', null],
    ];

    /**
     * Zeilenaktion „Zur Person“. Ohne $person wird die Beziehung „person“ des Datensatzes genommen.
     *
     * @param  (Closure(Model): ?Person)|null  $person
     */
    public static function zurPerson(?Closure $person = null, string $name = 'zurPerson'): Action
    {
        $finden = $person ?? fn (Model $record): ?Person => $record->getAttribute('person') instanceof Person ? $record->getAttribute('person') : null;

        return Action::make($name)->label('Zur Person')->tooltip('Zur Person')->iconButton()
            ->icon(Heroicon::OutlinedUserCircle)->color('gray')
            ->url(fn (Model $record): ?string => self::personUrl($finden($record)))
            // bei der Person selbst (z. B. ihre Buchungen) ohne Symbol
            ->hidden(fn (Model $record, mixed $livewire): bool => self::personUrl($p = $finden($record)) === null
                || ($livewire instanceof RelationManager && $livewire->getOwnerRecord() instanceof Person && $livewire->getOwnerRecord()->is($p)));
    }

    public static function personUrl(?Person $person): ?string
    {
        $benutzer = auth()->user();
        if ($person === null || $person->trashed() || ! $benutzer?->can('view', $person)) {
            return null;
        }

        return PersonResource::getUrl($benutzer->can('update', $person) ? 'edit' : 'view', ['record' => $person]);
    }

    /** Zeilenaktion „Auf der Karte zeigen“ für Adressen (neues Fenster) */
    public static function zurKarte(): Action
    {
        return Action::make('karte')->label('Auf der Karte zeigen')->tooltip('Auf der Karte zeigen')->iconButton()
            ->icon(Heroicon::OutlinedMapPin)->color('gray')
            ->url(fn (Adresse $record): ?string => self::kartenUrl($record), shouldOpenInNewTab: true)
            ->hidden(fn (Adresse $record): bool => self::kartenUrl($record) === null);
    }

    public static function kartenUrl(Adresse $adresse): ?string
    {
        // ortszeile(): PLZ, Ort und im Ausland das Land
        $text = implode(', ', array_filter([trim($adresse->strasseUndNummer()), trim($adresse->ortszeile())]));
        $vorlage = self::kartenvorlage();
        if ($vorlage === null || trim((string) $adresse->ort) === '') {
            return null;
        }

        return str_replace('{adresse}', rawurlencode($text), $vorlage);
    }

    /** Adresse des gewählten Dienstes mit dem Platzhalter {adresse}; null, wenn keine passt */
    public static function kartenvorlage(): ?string
    {
        $dienst = (string) (Einstellung::wert(self::EINSTELLUNG_KARTE) ?? 'osm');
        if ($dienst === 'eigene') {
            $eigene = trim((string) Einstellung::wert(self::EINSTELLUNG_KARTE_ADRESSE));

            return str_starts_with($eigene, 'https://') && str_contains($eigene, '{adresse}') ? $eigene : null;
        }

        return (self::KARTENDIENSTE[$dienst] ?? self::KARTENDIENSTE['osm'])[1];
    }
}
