<?php

namespace App\Filament\Resources\Buchungsarten;

use App\Filament\Resources\Buchungsarten\Seiten\BuchungsartenVerwalten;
use App\Models\Buchungsart;
use App\Models\Katalogwert;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;
use UnitEnum;

/**
 * Buchungsarten mit ihren festen Merkmalen. Bezeichnung und Vorgabewert lassen sich ändern;
 * Nummern und Merkmale sind fest, weil die Programmlogik daran hängt.
 */
class BuchungsartResource extends Resource
{
    protected static ?string $model = Buchungsart::class;

    protected static ?string $modelLabel = 'Buchungsart';

    protected static ?string $pluralModelLabel = 'Buchungsarten';

    protected static ?string $slug = 'buchungsarten';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 80;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedAdjustmentsHorizontal;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(100),
            TextInput::make('wert')->label('Vorgabebetrag')->numeric()->suffix('€')->required()->minValue(0),
        ]);
    }

    public static function table(Table $table): Table
    {
        $merkmal = fn (string $feld): IconColumn => IconColumn::make($feld)->label(Buchungsart::MERKMALE[$feld])
            ->getStateUsing(fn (Model $record): ?bool => $record->{$feld} ? true : null)
            ->icon(Heroicon::OutlinedCheck)->color('gray');

        return $table
            ->defaultSort('id')
            ->paginated(false)
            ->columns([
                TextColumn::make('id')->label('Nr.'),
                TextColumn::make('titel')->label('Bezeichnung')->searchable(),
                TextColumn::make('wert')->label('Vorgabe')
                    ->formatStateUsing(fn (string $state): string => (float) $state === 0.0 ? '' : number_format((float) $state, 2, ',', '.').' €'),
                $merkmal('euer'),
                TextColumn::make('zielgruppe')->label('Zielgruppe')
                    ->formatStateUsing(fn (int $state): string => $state === 0 ? '' : (Katalogwert::klartext(4, $state) ?? (string) $state)),
                ...array_map($merkmal, ['bei_anmeldung', 'spendenquittung', 'kostenvoranschlag']),
                ...array_map(fn (string $feld): IconColumn => $merkmal($feld)->toggleable(isToggledHiddenByDefault: true),
                    ['bei_anmeldung_manuell', 'bei_storno', 'je_anmeldung', 'bei_freizeit', 'mit_person', 'person_pflicht',
                        'titel_uebernehmen', 'bei_jugendring']),
            ])
            ->filters([
                TernaryFilter::make('euer')->label('Geht in die EÜR ein'),
                TernaryFilter::make('bei_anmeldung')->label('Gehört zu einer Anmeldung'),
            ])
            ->recordActions([EditAction::make()->iconButton()]);
    }

    public static function getPages(): array
    {
        return ['index' => BuchungsartenVerwalten::route('/')];
    }
}
