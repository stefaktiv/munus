<?php

namespace App\Filament\Resources\Buchungskonten;

use App\Filament\Resources\Buchungskonten\Seiten\BuchungskontenVerwalten;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Buchungskategorie;
use App\Models\Buchungskonto;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Grouping\Group;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Validation\Rules\Unique;
use UnitEnum;

/** Kontenrahmen: alle Buchungskonten mit vierstelliger Nummer, gruppiert nach Kategorie. */
class BuchungskontoResource extends Resource
{
    protected static ?string $model = Buchungskonto::class;

    protected static ?string $modelLabel = 'Buchungskonto';

    protected static ?string $pluralModelLabel = 'Kontenrahmen';

    protected static ?string $navigationLabel = 'Kontenrahmen';

    protected static ?string $slug = 'kontenrahmen';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 50;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedListBullet;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('buchungskategorie_id')->label('Kategorie')->required()->live()
                ->options(fn (): array => Buchungskategorie::query()->orderBy('nummer')->get()
                    ->mapWithKeys(fn (Buchungskategorie $k): array => [$k->id => $k->bezeichnung()])->all()),
            TextInput::make('nummer')->label('Nummer')->integer()->required()->minValue(1)->maxValue(99)
                ->helperText('Zweistellig; mit der Kategorie ergibt sich die vierstellige Kontonummer.')
                ->unique(ignoreRecord: true, modifyRuleUsing: fn (Unique $rule, Get $get): Unique => $rule->where('buchungskategorie_id', $get('buchungskategorie_id')))
                ->validationMessages(['unique' => 'Diese Nummer ist in der Kategorie schon vergeben.']),
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(150)->columnSpanFull(),
            TextInput::make('zusatztext')->label('Zusatztext')->maxLength(255)->columnSpanFull(),
            Toggle::make('ausserhalb_euer')->label('Außerhalb der EÜR (z. B. externes Buchungskonto)'),
            Toggle::make('aktuell')->label('Aktuell (wird zur Auswahl angeboten)')->default(true),
        ]);
    }

    /** Ergänzt je Konto die Summe des Kostenrahmens und der EÜR-Buchungen eines Jahres. */
    public static function mitKostenrahmen(Builder $query, int $jahr): Builder
    {
        $zeitraum = [$jahr.'-01-01', $jahr.'-12-31'];
        $summe = fn (string $bedingung): string => '(select sum(b.betrag) from buchungen b join buchungsarten a on a.id = b.buchungsart_id'
            .' where b.buchungskonto_id = buchungskonten.id and b.geloescht_am is null and b.datum between ? and ? and '.$bedingung.')';

        return $query
            ->selectRaw($summe('a.id = '.Buchungsart::KOSTENRAHMEN).' as kostenrahmen', $zeitraum)
            ->selectRaw($summe('a.euer = 1 and a.kostenvoranschlag = 0').' as ist', $zeitraum);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query, $livewire) => self::mitKostenrahmen($query, (int) ($livewire->tableFilters['jahr']['value'] ?? today()->year))->with('kategorie')
                ->join('buchungskategorien', 'buchungskategorien.id', '=', 'buchungskonten.buchungskategorie_id')
                ->addSelect('buchungskonten.*')
                ->orderBy('buchungskategorien.nummer')->orderBy('buchungskonten.nummer'))
            ->paginated(false)
            ->defaultGroup(Group::make('kategorie.nummer')->label('Kategorie')
                ->getTitleFromRecordUsing(fn (Buchungskonto $record): string => $record->kategorie->bezeichnung())
                ->collapsible())
            ->columns([
                TextColumn::make('kontonummer')->label('Konto')->fontFamily('mono')
                    ->state(fn (Buchungskonto $record): string => $record->kontonummer()),
                TextColumn::make('titel')->label('Bezeichnung')->searchable(),
                TextColumn::make('zusatztext')->label('Zusatztext')->limit(60)->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('kostenrahmen')->label('Kostenrahmen')->alignEnd()
                    ->formatStateUsing(fn ($state): string => Buchung::euro((float) $state))->placeholder('–'),
                TextColumn::make('ist')->label('Ist (EÜR)')->alignEnd()
                    ->formatStateUsing(fn ($state): string => Buchung::euro((float) $state))->placeholder('–'),
                TextColumn::make('abweichung')->label('Abweichung')->alignEnd()
                    ->state(fn (Buchungskonto $record): ?float => $record->kostenrahmen === null ? null
                        : round((float) $record->ist - (float) $record->kostenrahmen, 2))
                    ->formatStateUsing(fn ($state): string => Buchung::euro((float) $state))
                    ->color(fn ($state): ?string => $state === null ? null : ((float) $state < 0 ? 'danger' : 'success'))
                    ->tooltip('Ist abzüglich Kostenrahmen; negativ heißt: mehr ausgegeben oder weniger eingenommen als geplant'),
                IconColumn::make('ausserhalb_euer')->label('Außerhalb der EÜR')
                    ->getStateUsing(fn (Buchungskonto $record): ?bool => $record->ausserhalbEuer() ? true : null)
                    ->icon(Heroicon::OutlinedCheck)->color('gray'),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->filters([
                SelectFilter::make('buchungskategorie_id')->label('Kategorie')
                    ->options(fn (): array => Buchungskategorie::query()->orderBy('nummer')->get()
                        ->mapWithKeys(fn (Buchungskategorie $k): array => [$k->id => $k->bezeichnung()])->all()),
                TernaryFilter::make('aktuell')->label('Aktuell'),
                // Kostenrahmen (Art 100) und Ist der EÜR je Konto für ein Jahr, wie in Munus 1
                SelectFilter::make('jahr')->label('Kostenrahmen und Ist für das Jahr')
                    ->options(fn (): array => collect(range((int) today()->year + 1, (int) today()->year - 10))
                        ->mapWithKeys(fn (int $j): array => [$j => (string) $j])->all())
                    ->default((string) today()->year)->selectablePlaceholder(false)
                    // Die Summen ergänzt die Abfrage der Tabelle (modifyQueryUsing).
                    ->query(fn (Builder $query): Builder => $query)
                    ->indicateUsing(fn (array $data): ?string => filled($data['value'] ?? null) ? 'Jahr '.$data['value'] : null),
            ])
            ->recordActions([
                EditAction::make()->iconButton(),
                DeleteAction::make()->iconButton(),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => BuchungskontenVerwalten::route('/')];
    }
}
