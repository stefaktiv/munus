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

    /** Sitzung: Ort oder PLZ aus der Personensuche als Vorschlag für die erste Adresse */
    public const ADRESSVORSCHLAG = 'personen.adressvorschlag';

    /** Gleiche Person schon vorhanden: Beim zweiten Klick auf „Anlegen“ wird trotzdem angelegt. */
    public ?string $dublettenHinweis = null;

    /** Ort oder PLZ aus der Personensuche */
    public ?string $ortVorschlag = null;

    /** Vorbelegung aus der Personensuche („Person erstellen“) */
    protected function fillForm(): void
    {
        $vorgabe = array_intersect_key(request()->query(), array_flip(['vorname', 'nachname', 'geburtsdatum', 'geschlecht']));
        $vorgabe = array_filter(array_map(fn ($w): string => is_string($w) ? trim($w) : '', $vorgabe), fn (string $w): bool => $w !== '');
        if (isset($vorgabe['geschlecht'])) {
            $vorgabe['geschlecht'] = (int) $vorgabe['geschlecht'];
        }
        $this->ortVorschlag = is_string($ort = request()->query('ort')) && trim($ort) !== '' ? trim($ort) : null;

        $this->callHook('beforeFill');
        $this->form->fill();
        $this->data = [...($this->data ?? []), ...$vorgabe];
        $this->callHook('afterFill');
    }

    protected function afterCreate(): void
    {
        if ($this->ortVorschlag !== null) {
            session([self::ADRESSVORSCHLAG => ['person_id' => $this->getRecord()->getKey(), 'ort' => $this->ortVorschlag]]);
        }
    }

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
