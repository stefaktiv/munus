<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Datenschutz\Dubletten;
use App\Filament\Resources\Personen\PersonResource;
use App\Models\Person;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\CreateRecord;

class PersonAnlegen extends CreateRecord
{
    protected static string $resource = PersonResource::class;

    /** Gleiche Person schon vorhanden: Beim zweiten Klick auf „Anlegen“ wird trotzdem angelegt. */
    public ?string $dublettenHinweis = null;

    /** @param  array<string, mixed>  $daten */
    private function dublettenPruefen(array $daten): void
    {
        $gleiche = Dubletten::gleichePersonen($daten['nachname'] ?? null, $daten['vorname'] ?? null, $daten['geburtsdatum'] ?? null);
        $schluessel = md5(json_encode([$daten['nachname'] ?? null, $daten['vorname'] ?? null, $daten['geburtsdatum'] ?? null]));
        if ($gleiche === [] || $this->dublettenHinweis === $schluessel) {
            return;
        }
        $this->dublettenHinweis = $schluessel;
        Notification::make()->warning()->persistent()->title('Diese Person gibt es vielleicht schon')
            ->body('Gleicher Name und gleiches Geburtsdatum: '.collect($gleiche)->map(fn (Person $p): string => $p->auswahltext().', Nr. '.$p->id)->implode('; ')
                .'. Wenn es trotzdem eine andere Person ist, bitte noch einmal auf „Anlegen“ klicken.')
            ->actions(collect($gleiche)->take(3)->map(fn (Person $p) => Action::make('oeffnen'.$p->id)
                ->label('Nr. '.$p->id.' öffnen')->url(PersonResource::getUrl('edit', ['record' => $p])))->all())
            ->send();
        $this->halt();
    }

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }

    protected function mutateFormDataBeforeCreate(array $data): array
    {
        $this->dublettenPruefen($data);

        return PersonResource::reiterSpeichern($data);
    }
}
