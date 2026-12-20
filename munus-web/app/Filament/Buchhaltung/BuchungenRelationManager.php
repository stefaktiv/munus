<?php

namespace App\Filament\Buchhaltung;

use App\Filament\Resources\Buchungen\BuchungResource;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Listen\Buchhaltung\Finanzuebersicht;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Umsatz;
use Filament\Actions\Action;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\View;
use Filament\Schemas\Schema;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Grouping\Group;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Reiter „Buchungen“ bei einer Freizeit, einer Person, einer Gemeinde, einer Organisation oder
 * einem Umsatz; nur mit einem
 * Buchhaltungsrecht. Beim Umsatz ist die neue Buchung mit dem Vorschlag vorbelegt.
 *
 * Bei einer Freizeit wie in Munus 1: Über der Liste stehen die Eckdaten (Buchungskonten, Soll und
 * Ist); neu gebucht wird nur auf die Freizeit, Buchungen auf eine Anmeldung gehören zur Anmeldung.
 * Die Liste zeigt zunächst nur die Buchungen der Freizeit; die der Anmeldungen blendet ein
 * Filter ein, nach Anmeldung gruppiert.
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

    public function content(Schema $schema): Schema
    {
        $besitzer = $this->getOwnerRecord();

        return $besitzer instanceof Freizeit
            ? $schema->components([self::eckdaten($besitzer), EmbeddedTable::make()])
            : parent::content($schema);
    }

    /** Eckdaten der Finanzen (Munus 1: Freizeit Finanzen Eckdaten), je Angabe eine Zeile */
    private static function eckdaten(Freizeit $freizeit): Section
    {
        $konto = fn (bool $einnahmen): ?string => ($nummer = $freizeit->kontonummer($einnahmen)) !== null
            ? $nummer.' '.($einnahmen ? $freizeit->kategorieEinnahmen : $freizeit->kategorieAusgaben)?->titel : null;

        return Section::make('Eckdaten')->compact()->collapsible()
            ->description(fn (): ?string => $freizeit->kategorienFehlen()
                ? 'Ohne Buchungskategorien gehen die Buchungen der Freizeit nicht richtig in die Einnahmen-Überschuss-Rechnung ein.' : null)
            ->headerActions([
                Action::make('kategorien')->label('Buchungskonten ändern')->link()
                    ->url(FreizeitResource::getUrl('edit', ['record' => $freizeit])),
            ])
            ->schema([
                View::make('filament.buchhaltung.freizeit-eckdaten')->viewData(fn (): array => [
                    'werte' => (new Finanzuebersicht($freizeit))->eckdaten(),
                    'einnahmen' => $konto(true), 'ausgaben' => $konto(false),
                ]),
            ]);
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

        $herkunft = SelectFilter::make('herkunft')->label('Buchungen')
            ->options(['freizeit' => 'Nur Buchungen der Freizeit', 'anmeldungen' => 'Nur Buchungen der Anmeldungen', 'alle' => 'Alle'])
            ->default('freizeit')->selectablePlaceholder(false)
            ->query(fn (Builder $query, array $data) => match ($data['value'] ?? 'freizeit') {
                'anmeldungen' => $query->whereNotNull('anmeldung_id'),
                'alle' => $query,
                default => $query->whereNull('anmeldung_id'),
            });
        $nachAnmeldung = Group::make('anmeldung_id')->label('Anmeldung')
            ->getTitleFromRecordUsing(fn (Buchung $record): string => $record->anmeldung ? $record->anmeldung->person->name() : 'Ohne Anmeldung')
            ->collapsible();

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->withTrashed()
                ->with(['buchungsart', 'buchungskonto.kategorie', 'freizeit', 'person', 'buchungsschlagwort', 'storno', 'anmeldung.person']))
            ->columns(BuchungResource::spalten(! $beiFreizeit, true))
            ->defaultSort('datum', 'desc')
            ->filters($beiFreizeit ? [$herkunft, ...BuchungResource::filter(false)] : BuchungResource::filter(true))
            ->groups($beiFreizeit ? [$nachAnmeldung] : [])
            ->defaultGroup(fn (RelationManager $livewire): ?string => $beiFreizeit
                && ($livewire->getTableFilterState('herkunft')['value'] ?? 'freizeit') !== 'freizeit' ? 'anmeldung_id' : null)
            ->headerActions([$anlegen])
            ->recordActions(BuchungResource::zeilenaktionen())
            ->emptyStateHeading('Noch keine Buchungen')->emptyStateDescription(null);
    }
}
