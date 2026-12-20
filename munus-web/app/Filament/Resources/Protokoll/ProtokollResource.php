<?php

namespace App\Filament\Resources\Protokoll;

use App\Filament\Resources\Protokoll\Seiten\ProtokollListe;
use App\Models\Protokolleintrag;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\KeyValueEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Änderungsprotokoll (nur lesen).
 */
class ProtokollResource extends Resource
{
    protected static ?string $model = Protokolleintrag::class;

    protected static ?string $modelLabel = 'Protokolleintrag';

    protected static ?string $pluralModelLabel = 'Protokoll';

    protected static ?string $slug = 'protokoll';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 90;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClock;

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('zeitpunkt')->label('Zeitpunkt')->dateTime('d.m.Y H:i:s'),
            TextEntry::make('benutzer')->label('Benutzer')
                ->state(fn (Protokolleintrag $record): string => $record->benutzer?->name() ?? 'System'),
            TextEntry::make('aktion')->label('Aktion'),
            TextEntry::make('tabelle')->label('Tabelle'),
            TextEntry::make('datensatz_id')->label('Datensatz'),
            TextEntry::make('hinweis')->label('Hinweis'),
            KeyValueEntry::make('aenderungen')->label('Änderungen')->columnSpanFull()
                ->keyLabel('Feld')->valueLabel('Wert')
                ->state(fn (Protokolleintrag $record): array => collect($record->aenderungen ?? [])
                    ->map(fn (mixed $wert): string => is_array($wert)
                        ? (array_key_exists('alt', $wert) && array_key_exists('neu', $wert)
                            ? self::text($wert['alt']).' → '.self::text($wert['neu'])
                            : self::text($wert['neu'] ?? $wert['alt'] ?? null))
                        : self::text($wert))
                    ->all()),
        ]);
    }

    private static function text(mixed $wert): string
    {
        return match (true) {
            $wert === null => '–',
            is_bool($wert) => $wert ? 'ja' : 'nein',
            is_scalar($wert) => (string) $wert,
            default => (string) json_encode($wert, JSON_UNESCAPED_UNICODE),
        };
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('zeitpunkt')->label('Zeitpunkt')->dateTime('d.m.Y H:i:s')->sortable(),
                TextColumn::make('benutzer')->label('Benutzer')
                    ->state(fn (Protokolleintrag $record): string => $record->benutzer?->name() ?? 'System'),
                TextColumn::make('aktion')->label('Aktion')->badge(),
                TextColumn::make('tabelle')->label('Tabelle')->searchable(),
                TextColumn::make('datensatz_id')->label('Datensatz'),
                TextColumn::make('hinweis')->label('Hinweis')->searchable(),
            ])
            ->filters([
                SelectFilter::make('tabelle')->label('Tabelle')
                    ->options(fn (): array => Protokolleintrag::query()->distinct()->orderBy('tabelle')->pluck('tabelle', 'tabelle')->all()),
                SelectFilter::make('aktion')->label('Aktion')->options([
                    Protokolleintrag::ANGELEGT => 'angelegt', Protokolleintrag::GEAENDERT => 'geändert',
                    Protokolleintrag::GELOESCHT => 'gelöscht', Protokolleintrag::ZUGEORDNET => 'zugeordnet',
                    Protokolleintrag::ENTFERNT => 'entfernt', Protokolleintrag::AUSGEGEBEN => 'Liste ausgegeben', Protokolleintrag::ANGEMELDET => 'angemeldet',
                ]),
            ])
            ->recordActions([ViewAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ProtokollListe::route('/'),
        ];
    }
}
