<?php

namespace App\Filament\Buchhaltung;

use App\Filament\Resources\Buchungen\BuchungResource;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Umsatz;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Reiter „Buchungen“ bei einer Freizeit, einer Person oder einem Umsatz; nur mit einem
 * Buchhaltungsrecht. Beim Umsatz ist die neue Buchung mit dem Vorschlag vorbelegt.
 * Formular, Spalten und Aktionen kommen aus BuchungResource.
 */
class BuchungenRelationManager extends RelationManager
{
    protected static string $relationship = 'buchungen';

    protected static ?string $title = 'Buchungen';

    protected static ?string $modelLabel = 'Buchung';

    protected static ?string $pluralModelLabel = 'Buchungen';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return (bool) auth()->user()?->can('viewAny', Buchung::class);
    }

    public function isReadOnly(): bool
    {
        return false;
    }

    public function form(Schema $schema): Schema
    {
        $besitzer = $this->getOwnerRecord();

        return $schema->components(BuchungResource::felder(
            $besitzer instanceof Freizeit ? $besitzer : null,
            $besitzer instanceof Person ? $besitzer : null,
            umsatz: $besitzer instanceof Umsatz,
        ));
    }

    public function table(Table $table): Table
    {
        $besitzer = $this->getOwnerRecord();
        $beiFreizeit = $besitzer instanceof Freizeit;
        $anlegen = BuchungResource::anlegenAktion(
            fn (array $data, RelationManager $livewire): Model => $livewire->getOwnerRecord()->buchungen()->create($data));
        if ($besitzer instanceof Umsatz) {
            $anlegen->label('Verbuchen')->fillForm(fn (): array => $besitzer->refresh()->vorschlag())
                ->visible(fn (): bool => $besitzer->restbetrag() !== 0.0 && ! $besitzer->trashed());
        }

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->withTrashed()
                ->with(['buchungsart', 'buchungskonto.kategorie', 'freizeit', 'person', 'buchungsschlagwort', 'storno']))
            ->columns(BuchungResource::spalten(! $beiFreizeit, true))
            ->defaultSort('datum', 'desc')
            ->filters(BuchungResource::filter(! $beiFreizeit))
            ->headerActions([$anlegen])
            ->recordActions(BuchungResource::zeilenaktionen())
            ->emptyStateHeading('Noch keine Buchungen');
    }
}
