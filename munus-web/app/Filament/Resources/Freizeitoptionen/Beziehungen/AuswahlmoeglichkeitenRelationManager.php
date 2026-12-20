<?php

namespace App\Filament\Resources\Freizeitoptionen\Beziehungen;

use App\Filament\Resources\Freizeiten\Beziehungen\GruppenRelationManager;
use App\Filament\Stammdaten\Bausteine;
use App\Models\Buchung;
use App\Models\Freizeitoption;
use App\Models\Ressource;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Livewire\Attributes\On;

/**
 * Auswahlmöglichkeiten einer Option (Munus 1: Liste der Auswahlmöglichkeiten im Reiter
 * „Optionen“ der Freizeit) mit Plätzen, Belegung nach Geschlecht und freien Plätzen.
 */
class AuswahlmoeglichkeitenRelationManager extends RelationManager
{
    protected static string $relationship = 'ressourcen';

    protected static ?string $title = 'Auswahlmöglichkeiten';

    protected static ?string $modelLabel = 'Auswahlmöglichkeit';

    protected static ?string $pluralModelLabel = 'Auswahlmöglichkeiten';

    /** Belegung nach einer Zuteilung im Reiter „Personen“ neu zeigen. */
    #[On('anmeldung-geaendert')]
    public function neuLaden(): void
    {
        $this->resetTable();
    }

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(250),
            Bausteine::katalogfeld('zielgruppe', 'Zielgruppe', Ressource::KATALOG_ZIELGRUPPE)->default(7)->required(),
            GruppenRelationManager::platzfelder(),
            TextInput::make('aufpreis')->label('Buchungsbetrag')->numeric()->minValue(-99999)->maxValue(99999)->default(0)->suffix('€')
                ->helperText('Wird bei der Zuteilung im Teilnehmerkonto gebucht; negativ = Rabatt, 0 = keine Buchung.'),
            Toggle::make('online_gesperrt')->label('Nicht im Anmeldeformular anbieten')->inline(false),
            TextInput::make('beschreibung')->label('Beschreibung')->maxLength(255)->columnSpanFull(),
            Toggle::make('aktuell')->label('Aktuell')->default(true)->inline(false),
        ]);
    }

    public function table(Table $table): Table
    {
        $belegung = [];
        $b = function (Ressource $r) use (&$belegung): array {
            return $belegung[$r->id] ??= $r->belegung();
        };

        return $table
            ->reorderable('sortierung')
            ->defaultSort('sortierung')
            ->columns([
                TextColumn::make('titel')->label('Bezeichnung')->weight('medium')->description(fn (Ressource $record): ?string => $record->beschreibung),
                TextColumn::make('max_gesamt')->label('Plätze ges.')->placeholder('–')->alignCenter(),
                TextColumn::make('belegt')->label('Belegt ges.')->alignCenter()->state(fn (Ressource $record): int => $b($record)['gesamt']),
                TextColumn::make('belegt_m')->label('davon ♂')->alignCenter()->state(fn (Ressource $record): int => $b($record)['maennlich']),
                TextColumn::make('belegt_w')->label('davon ♀')->alignCenter()->state(fn (Ressource $record): int => $b($record)['weiblich']),
                TextColumn::make('frei')->label('Freie Plätze')->alignCenter()->placeholder('–')
                    ->state(fn (Ressource $record): ?string => ($f = $record->frei($b($record)))['gesamt'] === null && $record->geschlecht_egal ? null
                        : ($record->geschlecht_egal ? (string) $f['gesamt'] : ($f['gesamt'] ?? '–').' (♂ '.($f['maennlich'] ?? '–').', ♀ '.($f['weiblich'] ?? '–').')'))
                    ->color(fn (Ressource $record): ?string => ($record->frei($b($record))['gesamt'] ?? 1) < 1 ? 'danger' : null),
                TextColumn::make('aufpreis')->label('Betrag')->alignEnd()
                    ->formatStateUsing(fn ($state): string => (float) $state == 0 ? '–' : Buchung::euro((float) $state)),
                Bausteine::katalogspalte('zielgruppe', 'Zielgruppe', Ressource::KATALOG_ZIELGRUPPE)->toggleable(isToggledHiddenByDefault: true),
                IconColumn::make('online_gesperrt')->label('Online gesperrt')->boolean()->trueColor('warning')->falseIcon('')->alignCenter(),
                IconColumn::make('aktuell')->label('Aktuell')->boolean()->alignCenter(),
            ])
            ->headerActions([
                CreateAction::make()->label('Neue Auswahlmöglichkeit')->modalHeading('Auswahlmöglichkeit anlegen')
                    ->modalSubmitActionLabel('Speichern')->createAnother(false)
                    ->mutateDataUsing(function (array $data): array {
                        /** @var Freizeitoption $option */
                        $option = $this->getOwnerRecord();

                        return [...$data, 'kategorie' => Ressource::KATEGORIE_AUSWAHL, 'freizeit_id' => $option->freizeit_id,
                            'sortierung' => (int) $option->ressourcen()->max('sortierung') + 1];
                    }),
            ])
            ->recordActions([
                PersonenRelationManager::listenaktion(true)->iconButton()->tooltip('Liste der Personen'),
                ViewAction::make()->iconButton()->hidden(fn (Ressource $record): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $record)),
                EditAction::make()->iconButton()->modalHeading('Auswahlmöglichkeit bearbeiten'),
                DeleteAction::make()->iconButton()->modalHeading('Auswahlmöglichkeit löschen')
                    ->modalDescription(fn (Ressource $record): string => ($n = $record->zuordnungen()->count()) > 0
                        ? "Die Auswahlmöglichkeit und die Zuteilung von {$n} Personen werden gelöscht. Was nicht mehr angeboten wird, besser auf „nicht aktuell“ setzen."
                        : 'Die Auswahlmöglichkeit wird gelöscht.'),
            ])
            ->emptyStateHeading('Noch keine Auswahlmöglichkeiten')
            ->emptyStateDescription('z. B. bei „T-Shirt-Größe“ die Größen S, M und L.')
            ->paginated(false);
    }
}
