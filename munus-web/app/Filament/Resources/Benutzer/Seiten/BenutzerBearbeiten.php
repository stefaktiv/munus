<?php

namespace App\Filament\Resources\Benutzer\Seiten;

use App\Filament\Concerns\MitAussperrschutz;
use App\Filament\Resources\Benutzer\BenutzerResource;
use App\Models\Benutzer;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\EditRecord;
use Filament\Support\Icons\Heroicon;

class BenutzerBearbeiten extends EditRecord
{
    use MitAussperrschutz;

    protected static string $resource = BenutzerResource::class;

    protected function getHeaderActions(): array
    {
        return [self::passkeysEntfernenAktion()];
    }

    /** Alle Passkeys des Benutzers entfernen, z. B. wenn ein Gerät verloren ging */
    public static function passkeysEntfernenAktion(): Action
    {
        return Action::make('passkeysEntfernen')->icon(Heroicon::OutlinedFingerPrint)->color('danger')
            ->label(fn (Benutzer $record): string => 'Passkeys entfernen ('.$record->zugangsschluessel()->count().')')
            ->visible(fn (Benutzer $record): bool => $record->zugangsschluessel()->exists())
            ->requiresConfirmation()->modalHeading('Alle Passkeys des Benutzers entfernen')
            ->modalDescription(fn (Benutzer $record): string => 'Hinterlegt: '.$record->zugangsschluessel()->pluck('bezeichnung')->implode(', ')
                .'. Danach kann sich der Benutzer nur noch mit Kennwort anmelden und im Profil neue Passkeys hinzufügen.')
            ->action(function (Benutzer $record): void {
                $anzahl = $record->zugangsschluessel()->get()->each->delete()->count();
                Notification::make()->success()->title($anzahl === 1 ? 'Ein Passkey entfernt' : $anzahl.' Passkeys entfernt')->send();
            });
    }
}
