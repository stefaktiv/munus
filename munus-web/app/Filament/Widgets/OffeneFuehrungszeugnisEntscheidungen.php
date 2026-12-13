<?php

namespace App\Filament\Widgets;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Models\Freizeit;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Database\Eloquent\Builder;

/**
 * Auf der Übersicht für Benutzer mit „fuehrungszeugnisse.schreiben“: kommende Freizeiten, bei
 * denen noch nicht entschieden ist, ob Mitarbeiter ein Führungszeugnis brauchen.
 */
class OffeneFuehrungszeugnisEntscheidungen extends TableWidget
{
    protected static bool $isLazy = false;

    protected static ?int $sort = 3;

    protected int|string|array $columnSpan = 'full';

    protected static ?string $heading = 'Führungszeugnis: Entscheidung offen';

    public static function canView(): bool
    {
        return FreizeitResource::darfUeberFuehrungszeugnisEntscheiden() && static::abfrage()->exists();
    }

    /** @return Builder<Freizeit> */
    public static function abfrage(): Builder
    {
        return Freizeit::query()->whereNull('fuehrungszeugnis_erforderlich')
            ->where('status', '!=', Freizeit::STATUS_ABGESAGT)
            ->where(fn (Builder $q) => $q->whereNull('ende')->orWhere('ende', '>=', today()));
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(fn (): Builder => static::abfrage()->orderBy('beginn'))
            ->description('Bitte bei diesen Freizeiten festlegen, ob die Mitarbeiter ein Führungszeugnis vorlegen müssen.')
            ->columns([
                TextColumn::make('titel')->label('Freizeit')->formatStateUsing(fn (Freizeit $record): string => $record->bezeichnung()),
                TextColumn::make('beginn')->label('Zeitraum')->formatStateUsing(fn (Freizeit $record): ?string => $record->zeitraum()),
                TextColumn::make('angelegt_von')->label('Angelegt von')
                    ->formatStateUsing(fn (Freizeit $record): ?string => $record->angelegtVon?->name()),
            ])
            ->recordUrl(fn (Freizeit $record): string => FreizeitResource::getUrl('edit', ['record' => $record]))
            ->paginated(false);
    }
}
