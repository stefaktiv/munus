<?php

namespace App\Filament\Resources\Anmeldungen\Seiten;

use App\Filament\Anmeldungen\Anmeldungsaktionen;
use App\Filament\Buchhaltung\Loeschsperre;
use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Versand\Bestaetigungsaktion;
use App\Models\Anmeldung;
use App\Models\Katalogwert;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;
use Filament\Support\Icons\Heroicon;
use Illuminate\Contracts\Support\Htmlable;
use Livewire\Attributes\On;

/**
 * Seite einer Anmeldung. Oben die Aktionen (Bestätigung, Statuswechsel, Entfernen), darunter die
 * Bereiche aus AnmeldungResource::form(). Nach einem Statuswechsel lädt die Seite neu.
 *
 * @property Anmeldung $record
 */
class AnmeldungBearbeiten extends EditRecord
{
    protected static string $resource = AnmeldungResource::class;

    /** Speichern bleibt am unteren Rand sichtbar, auch wenn Teilnehmerkonto und Verlauf darunter folgen. */
    public static bool $formActionsAreSticky = true;

    public function getTitle(): string|Htmlable
    {
        return $this->record->person->name();
    }

    public function getSubheading(): string|Htmlable|null
    {
        return Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $this->record->status).' bei '.$this->record->freizeit->bezeichnung();
    }

    /** @return array<string, string> */
    public function getBreadcrumbs(): array
    {
        $freizeit = $this->record->freizeit;

        return [
            FreizeitResource::getUrl('index') => 'Freizeiten',
            FreizeitResource::getUrl(auth()->user()?->can('update', $freizeit) ? 'edit' : 'view', ['record' => $freizeit]) => $freizeit->titel,
            'Anmeldung',
        ];
    }

    protected function getHeaderActions(): array
    {
        return [
            Bestaetigungsaktion::einzeln(),
            ActionGroup::make(Anmeldungsaktionen::statusaktionen())->label('Status')->button()->icon(Heroicon::OutlinedAdjustmentsHorizontal)
                ->color('gray'),
            ActionGroup::make([
                Action::make('person')->label('Zur Person')->icon(Heroicon::OutlinedUser)
                    ->url(fn (): string => PersonResource::getUrl(auth()->user()?->can('update', $this->record->person) ? 'edit' : 'view', ['record' => $this->record->person])),
                Action::make('freizeit')->label('Zur Freizeit')->icon(Heroicon::OutlinedSun)
                    ->url(fn (): string => FreizeitResource::getUrl(auth()->user()?->can('update', $this->record->freizeit) ? 'edit' : 'view', ['record' => $this->record->freizeit])),
                DeleteAction::make()->label('Entfernen')
                    ->modalHeading('Anmeldung entfernen')
                    ->modalDescription('Die Anmeldung wird gelöscht. Wer nicht mitfährt, wird besser abgesagt oder storniert; dann bleibt es nachvollziehbar.')
                    ->before(fn (DeleteAction $action, Anmeldung $record) => Loeschsperre::pruefen($action, $record))
                    ->successRedirectUrl(fn (Anmeldung $record): string => FreizeitResource::getUrl('edit', ['record' => $record->freizeit_id])),
            ])->tooltip('Weitere Aktionen'),
        ];
    }

    /** Nach Statuswechsel, Auswahl oder Buchung: Stand und Bereiche neu laden. */
    #[On('anmeldung-geaendert')]
    public function neuLaden(): void
    {
        $this->record->refresh();
        $this->fillForm();
    }

    /** Nach einer Buchung im Teilnehmerkonto: Überblick (offener Betrag) neu, Eingaben bleiben. */
    #[On('teilnehmerkonto-geaendert')]
    public function kontoNeuLaden(): void
    {
        $this->record->refresh();
    }

    protected function getSavedNotificationTitle(): ?string
    {
        return 'Gespeichert';
    }
}
