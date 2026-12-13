<?php

namespace App\Filament\Resources\Freizeiten\Beziehungen;

use App\Filament\Stammdaten\Bausteine;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Ressource;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;

/**
 * Optionen einer Freizeit mit ihren Auswahlmöglichkeiten (Munus 1: Freizeitoptionen und
 * Ressourcen der Kategorie 200), z. B. „Zimmerwunsch“ mit „Einzelzimmer“ und „Doppelzimmer“.
 */
class OptionenRelationManager extends RelationManager
{
    protected static string $relationship = 'optionen';

    protected static ?string $title = 'Optionen';

    protected static ?string $modelLabel = 'Option';

    protected static ?string $pluralModelLabel = 'Optionen';

    public function form(Schema $schema): Schema
    {
        return $schema->columns(4)->components([
            TextInput::make('titel')->label('Titel')->required()->maxLength(255)->columnSpan(2)
                ->placeholder('z. B. Zimmerwunsch'),
            TextInput::make('anzahl_pro_person')->label('Auswahl je Person')->integer()->required()
                ->minValue(1)->maxValue(20)->default(1)
                ->helperText('Wie viele Möglichkeiten eine Person wählen darf.'),
            Toggle::make('vorlage')->label('Als Vorlage anbieten')->inline(false)
                ->helperText('Lässt sich in andere Freizeiten übernehmen.'),
            TextInput::make('beschreibung')->label('Beschreibung')->maxLength(255)->columnSpan(3),
            Toggle::make('aktuell')->label('Aktuell')->default(true)->inline(false),
            Toggle::make('online')->label('Im Anmeldeformular')->default(true)->inline(false)
                ->helperText('Das Formular bietet je Option eine Auswahlliste.'),
            Toggle::make('oberste_auswahl_standard')->label('Erste Auswahl vorbelegen')->inline(false),
            Repeater::make('ressourcen')->label('Auswahlmöglichkeiten')->relationship()
                ->orderColumn('sortierung')->reorderable()->collapsible()
                ->itemLabel(fn (array $state): ?string => $state['titel'] ?? null)
                ->addActionLabel('Auswahlmöglichkeit hinzufügen')->defaultItems(1)->minItems(1)
                ->columns(4)->columnSpanFull()
                ->mutateRelationshipDataBeforeCreateUsing(fn (array $data): array => [...$data, 'kategorie' => Ressource::KATEGORIE_AUSWAHL])
                ->schema(self::ressourcenfelder()),
        ]);
    }

    /** Felder einer Auswahlmöglichkeit. @return array<int, mixed> */
    public static function ressourcenfelder(): array
    {
        return [
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(250)->columnSpan(2),
            TextInput::make('max_gesamt')->label('Plätze')->integer()->minValue(1)->helperText('Leer = unbegrenzt'),
            TextInput::make('aufpreis')->label('Aufpreis')->numeric()->minValue(-99999)->maxValue(99999)->default(0)->suffix('€')
                ->helperText('Negativ = Rabatt'),
            Bausteine::katalogfeld('zielgruppe', 'Für', Ressource::KATALOG_ZIELGRUPPE)->default(7)->required(),
            TextInput::make('beschreibung')->label('Beschreibung')->maxLength(255)->columnSpan(2),
            Toggle::make('aktuell')->label('Aktuell')->default(true)->inline(false),
            Toggle::make('online_gesperrt')->label('Nicht online anbieten')->inline(false),
        ];
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with('ressourcen'))
            ->columns([
                TextColumn::make('titel')->label('Option')->weight('medium')->description(fn (Freizeitoption $record): ?string => $record->beschreibung),
                TextColumn::make('auswahl')->label('Auswahlmöglichkeiten')->badge()->color('gray')
                    ->state(fn (Freizeitoption $record): array => $record->ressourcen->where('aktuell', true)
                        ->map(fn (Ressource $r): string => $r->titel.' ('.$r->belegungstext().')')->values()->all()),
                TextColumn::make('anzahl_pro_person')->label('Je Person'),
                IconColumn::make('vorlage')->label('Vorlage')->boolean()->trueIcon(Heroicon::OutlinedDocumentDuplicate)->falseIcon('')->trueColor('gray'),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->headerActions([
                CreateAction::make()->label('Neu')->modalHeading('Option anlegen')->modalSubmitActionLabel('Speichern')->createAnother(false),
                Action::make('vorlage')->label('Aus Vorlage übernehmen')->icon(Heroicon::OutlinedDocumentDuplicate)->color('gray')
                    ->authorize(fn (): bool => (bool) auth()->user()?->can('create', Freizeitoption::class))
                    ->modalHeading('Option aus einer Vorlage übernehmen')->modalSubmitActionLabel('Übernehmen')
                    ->schema([
                        Select::make('vorlage')->label('Vorlage')->required()->searchable()
                            ->options(fn (): array => Freizeitoption::query()->where('vorlage', true)
                                ->where('freizeit_id', '!=', $this->getOwnerRecord()->getKey())->with('freizeit')->get()
                                ->mapWithKeys(fn (Freizeitoption $o): array => [$o->id => $o->titel.' ('.($o->freizeit?->bezeichnung() ?? '?').')'])->all()),
                    ])
                    ->action(function (array $data): void {
                        /** @var Freizeit $freizeit */
                        $freizeit = $this->getOwnerRecord();
                        $kopie = Freizeitoption::query()->findOrFail($data['vorlage'])->kopierenNach($freizeit);
                        Notification::make()->success()->title('Übernommen')->body('Die Option „'.$kopie->titel.'“ ist angelegt.')->send();
                    }),
            ])
            ->recordActions([
                ViewAction::make()->iconButton()->hidden(fn (Freizeitoption $record): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $record)),
                EditAction::make()->iconButton()->modalHeading('Option bearbeiten'),
                DeleteAction::make()->iconButton()->modalHeading('Option löschen')
                    ->modalDescription(fn (Freizeitoption $record): string => 'Die Option wird mit ihren Auswahlmöglichkeiten gelöscht'
                        .(($n = $record->ressourcen()->withCount('zuordnungen')->get()->sum('zuordnungen_count')) > 0
                            ? ", dazu {$n} Zuordnungen von Teilnehmern. Was nicht mehr angeboten wird, besser auf „nicht aktuell“ setzen." : '.')),
            ])
            ->emptyStateHeading('Noch keine Optionen')
            ->emptyStateDescription('Optionen sind z. B. Zimmerwunsch, T-Shirt-Größe oder Busfahrt.')
            ->paginated(false);
    }
}
