<?php

namespace App\Filament\Resources\Buchungsjahre;

use App\Filament\Resources\Buchungsjahre\Seiten\BuchungsjahreVerwalten;
use App\Models\Buchungsjahr;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Textarea;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Buchungsjahre: abschließen und mit Begründung wieder öffnen (Recht
 * „buchhaltung.jahresabschluss“). Jeder Wechsel steht im Protokoll.
 */
class BuchungsjahrResource extends Resource
{
    protected static ?string $model = Buchungsjahr::class;

    protected static ?string $modelLabel = 'Buchungsjahr';

    protected static ?string $pluralModelLabel = 'Buchungsjahre';

    protected static ?string $slug = 'buchungsjahre';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 90;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedLockClosed;

    protected static ?string $recordTitleAttribute = 'jahr';

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('jahr', 'desc')
            ->paginated(false)
            ->emptyStateHeading('Noch kein Buchungsjahr abgeschlossen')
            ->emptyStateDescription('Jahre ohne Eintrag sind offen und lassen sich bebuchen.')
            ->columns([
                TextColumn::make('jahr')->label('Jahr'),
                TextColumn::make('gesperrt')->label('Stand')->badge()
                    ->formatStateUsing(fn (bool $state): string => $state ? 'Abgeschlossen' : 'Wieder geöffnet')
                    ->color(fn (bool $state): string => $state ? 'success' : 'warning'),
                TextColumn::make('begruendung')->label('Begründung')->wrap()->placeholder('–'),
                TextColumn::make('geaendert_am')->label('Zuletzt geändert')->dateTime('d.m.Y H:i'),
                TextColumn::make('geaendertVon.nachname')->label('Durch')->placeholder('–')
                    ->formatStateUsing(fn (Buchungsjahr $record): string => $record->geaendertVon?->name() ?? '–'),
            ])
            ->recordActions([
                Action::make('oeffnen')->label('Wieder öffnen')->icon(Heroicon::OutlinedLockOpen)->color('warning')
                    ->visible(fn (Buchungsjahr $record): bool => $record->gesperrt)
                    ->authorize(fn (Buchungsjahr $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->modalHeading(fn (Buchungsjahr $record): string => "Buchungsjahr {$record->jahr} wieder öffnen")
                    ->modalDescription('Buchungen dieses Jahres lassen sich danach wieder ändern. Der Vorgang wird mit der Begründung protokolliert.')
                    ->schema([Textarea::make('begruendung')->label('Begründung')->required()->maxLength(255)])
                    ->modalSubmitActionLabel('Wieder öffnen')
                    ->action(function (Buchungsjahr $record, array $data): void {
                        $record->entsperren($data['begruendung']);
                        Notification::make()->success()->title("Buchungsjahr {$record->jahr} wieder geöffnet")->send();
                    }),
                Action::make('abschliessen')->label('Abschließen')->icon(Heroicon::OutlinedLockClosed)
                    ->visible(fn (Buchungsjahr $record): bool => ! $record->gesperrt && $record->jahr < (int) today()->year)
                    ->authorize(fn (Buchungsjahr $record): bool => (bool) auth()->user()?->can('update', $record))
                    ->modalHeading(fn (Buchungsjahr $record): string => "Buchungsjahr {$record->jahr} abschließen")
                    ->modalDescription('Buchungen dieses Jahres lassen sich danach nicht mehr ändern, nur noch stornieren.')
                    ->schema([Textarea::make('begruendung')->label('Begründung (freiwillig)')->maxLength(255)])
                    ->modalSubmitActionLabel('Abschließen')
                    ->action(function (Buchungsjahr $record, array $data): void {
                        Buchungsjahr::sperren($record->jahr, $data['begruendung'] ?? null);
                        Notification::make()->success()->title("Buchungsjahr {$record->jahr} abgeschlossen")->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => BuchungsjahreVerwalten::route('/')];
    }
}
