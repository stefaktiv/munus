<?php

namespace App\Filament\Resources\Freizeiten\Beziehungen;

use App\Filament\Resources\Freizeitoptionen\FreizeitoptionResource;
use App\Models\Freizeit;
use App\Models\Freizeitoption;
use App\Models\Ressource;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Forms\Components\Select;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;

/**
 * Optionen einer Freizeit (Munus 1: Reiter „Optionen“), z. B. „Zimmerwunsch“ mit den
 * Auswahlmöglichkeiten „Einzelzimmer“ und „Doppelzimmer“. Ein Klick öffnet die Seite der Option
 * mit ihren Auswahlmöglichkeiten, Plätzen und Belegung.
 */
class OptionenRelationManager extends RelationManager
{
    protected static string $relationship = 'optionen';

    protected static ?string $title = 'Optionen';

    protected static ?string $modelLabel = 'Option';

    protected static ?string $pluralModelLabel = 'Optionen';

    public function form(Schema $schema): Schema
    {
        return $schema->columns(4)->components(FreizeitoptionResource::felder());
    }

    private static function seite(Freizeitoption $option): string
    {
        return FreizeitoptionResource::getUrl('bearbeiten', ['record' => $option]);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with('ressourcen'))
            ->recordUrl(fn (Freizeitoption $record): string => self::seite($record))
            ->columns([
                TextColumn::make('titel')->label('Option')->weight('medium')->description(fn (Freizeitoption $record): ?string => $record->beschreibung),
                TextColumn::make('auswahl')->label('Auswahlmöglichkeiten')->badge()->color('gray')
                    ->state(fn (Freizeitoption $record): array => $record->ressourcen->where('aktuell', true)
                        ->map(fn (Ressource $r): string => $r->titel.' ('.$r->belegungstext().')')->values()->all()),
                IconColumn::make('online')->label('Online')->boolean()->alignCenter(),
                IconColumn::make('vorlage')->label('Vorlage')->boolean()->trueIcon(Heroicon::OutlinedDocumentDuplicate)->falseIcon('')->trueColor('gray'),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->headerActions([
                CreateAction::make()->label('Neu')->modalHeading('Option anlegen')->modalSubmitActionLabel('Weiter zu den Auswahlmöglichkeiten')
                    ->createAnother(false)->successRedirectUrl(fn (Freizeitoption $record): string => self::seite($record)),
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
                        $this->redirect(self::seite($kopie));
                    }),
            ])
            ->recordActions([
                Action::make('oeffnen')->label('Öffnen')->tooltip('Option mit Auswahlmöglichkeiten öffnen')->iconButton()
                    ->icon(Heroicon::OutlinedArrowTopRightOnSquare)->url(fn (Freizeitoption $record): string => self::seite($record)),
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
