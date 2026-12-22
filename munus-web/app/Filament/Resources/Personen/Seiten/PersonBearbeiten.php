<?php

namespace App\Filament\Resources\Personen\Seiten;

use App\Briefe\Schreiben;
use App\Datenschutz\Datenauskunft;
use App\Filament\Aktionen\Stammdatenlisten;
use App\Filament\Aktionen\Vorlagenaktionen;
use App\Filament\Buchhaltung\Loeschsperre;
use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Pages\Datenschutz;
use App\Filament\Resources\Personen\PersonResource;
use App\Models\Person;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Resources\Pages\EditRecord;
use Filament\Support\Icons\Heroicon;
use Symfony\Component\HttpFoundation\StreamedResponse;

class PersonBearbeiten extends EditRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = PersonResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Stammdatenlisten::aktion(Person::class),
            Vorlagenaktionen::person(),
            ActionGroup::make([
                Action::make('auskunftPdf')->label('Datenauskunft als PDF')->icon(Heroicon::OutlinedDocumentArrowDown)
                    ->action(fn (Person $record): StreamedResponse => Datenschutz::pdfAntwort(collect([$record]), Schreiben::AUSKUNFT)),
                Action::make('auskunftZip')->label('Datenauskunft als CSV-Dateien (ZIP)')->icon(Heroicon::OutlinedArchiveBoxArrowDown)
                    ->action(function (Person $record): StreamedResponse {
                        $inhalt = Datenauskunft::zip($record);

                        return response()->streamDownload(fn () => print ($inhalt), Datenauskunft::zipDateiname($record), ['Content-Type' => 'application/zip']);
                    }),
                Datenschutz::anonymisierenAktion()->after(fn () => $this->redirect(Person::query()->whereKey($this->getRecord()->getKey())->exists()
                    ? PersonResource::getUrl('edit', ['record' => $this->getRecord()]) : PersonResource::getUrl('index'))),
            ])->label('Datenschutz')->icon(Heroicon::OutlinedShieldCheck)->button()->color('gray')
                ->visible(fn (): bool => (bool) auth()->user()?->darf('datenschutz')),
            DeleteAction::make()->before(fn (DeleteAction $action, Person $record) => Loeschsperre::pruefen($action, $record)),
            RestoreAction::make(),
        ];
    }

    protected function mutateFormDataBeforeSave(array $data): array
    {
        return PersonResource::reiterSpeichern($data);
    }
}
