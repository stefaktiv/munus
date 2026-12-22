<?php

namespace App\Filament\Kontaktdaten;

use App\Filament\Concerns\NachPersonenreiter;
use App\Models\Kontaktdatum;
use App\Models\Modell;
use Filament\Actions\AttachAction;
use Filament\Actions\CreateAction;
use Filament\Actions\DetachAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\Group;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Enums\FontWeight;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Gemeinsame Grundlage für Adressen, Rufnummern, E-Mail-Adressen und Konten eines Inhabers.
 *
 * Ein Kontaktdatum kann mehreren Inhabern gehören (z. B. eine Adresse der ganzen Familie).
 * „Neu“ legt es an und ordnet es zu, „Vorhandene zuordnen“ verbindet ein bestehendes.
 * „Entfernen“ löst nur die Zuordnung; hat das Kontaktdatum danach keinen Inhaber mehr, wird
 * es gelöscht. Was nicht mehr gilt, setzt man besser auf „nicht mehr aktuell“, dann bleibt
 * es als Verlauf sichtbar.
 */
abstract class KontaktdatenRelationManager extends RelationManager
{
    use NachPersonenreiter;

    /** Felder des Kontaktdatums im Formular. @return array<int, mixed> */
    abstract protected function felder(): array;

    /** Grammatisches Geschlecht der Bezeichnung: f (die Adresse) oder n (das Konto) */
    protected static string $geschlecht = 'f';

    /** Spalten des Kontaktdatums in der Liste. @return array<int, mixed> */
    abstract protected function spalten(): array;

    /** Spalten, in denen „Vorhandene zuordnen“ sucht. @return list<string> */
    abstract protected function suchspalten(): array;

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Section::make()->columns(2)->columnSpanFull()
                ->schema([...$this->felder(),
                    Group::make([
                        Text::make(fn (?Model $record): ?string => $this->hinweisMehrereInhaber($record))->color('gray'),
                        Text::make('Änderungen '.(static::$geschlecht === 'n' ? 'am ' : 'an der ').static::$modelLabel.' gelten für alle.')
                            ->color('danger')->weight(FontWeight::Medium),
                    ])->dense()->columnSpanFull()->visible(fn (?Model $record): bool => $this->hinweisMehrereInhaber($record) !== null),
                ]),
            Section::make('Zuordnung')->columns(2)->columnSpanFull()
                ->description('Gilt nur für '.$this->inhaberBezeichnung().'.')
                ->schema(static::zuordnungsfelder()),
        ]);
    }

    /** @return array<int, mixed> */
    public static function zuordnungsfelder(): array
    {
        return [
            Toggle::make('inaktuell')->label('Nicht mehr aktuell')
                ->helperText('Bleibt als Verlauf sichtbar.'),
            TextInput::make('zuordnung_quelle')->label('Quelle')->maxLength(50)
                ->placeholder('z. B. Anmeldung, Telefonat'),
            TextInput::make('zuordnung_hinweis')->label('Hinweis zur Zuordnung')->maxLength(255)->columnSpanFull(),
        ];
    }

    public function table(Table $table): Table
    {
        return $table
            ->recordTitle(fn (Kontaktdatum $record): string => $record->bezeichnung())
            ->inverseRelationship(Kontaktdatum::RUECKBEZIEHUNGEN[$this->getOwnerRecord()->getMorphClass()] ?? null)
            ->modifyQueryUsing(fn (Builder $query) => $query->orderBy($this->getRelationship()->getTable().'.inaktuell'))
            ->columns([
                ...$this->spalten(),
                TextColumn::make('pivot.zuordnung_hinweis')->label('Hinweis')->toggleable(),
                TextColumn::make('weitere_inhaber')->label('Auch bei')
                    ->state(fn (Kontaktdatum $record): array => $record->inhaberliste($this->getOwnerRecord()))
                    ->listWithLineBreaks()->wrap()->color('gray')->size('sm'),
                IconColumn::make('pivot.inaktuell')->label('Aktuell')
                    ->icon(fn (bool $state): Heroicon => $state ? Heroicon::OutlinedXCircle : Heroicon::OutlinedCheckCircle)
                    ->color(fn (bool $state): string => $state ? 'gray' : 'success')
                    ->tooltip(fn (Kontaktdatum $record): ?string => $record->pivot?->inaktuell_seit
                        ? 'Nicht mehr aktuell seit '.$record->pivot->inaktuell_seit->format('d.m.Y') : null),
            ])
            ->headerActions([
                CreateAction::make()->label('Neu'),
                AttachAction::make()->label('Vorhandene zuordnen')
                    ->modalHeading(static::$modelLabel.' zuordnen')
                    ->recordSelect(fn (Select $select): Select => $select->label(static::$modelLabel)
                        ->placeholder('Zum Suchen tippen …'))
                    ->modalSubmitActionLabel('Zuordnen')->attachAnother(false)
                    ->recordSelectSearchColumns($this->suchspalten())
                    ->recordSelectOptionsQuery(fn (Builder $query) => $query->limit(50))
                    ->schema(fn (AttachAction $action): array => [
                        $action->getRecordSelect(),
                        ...static::zuordnungsfelder(),
                    ]),
            ])
            ->recordActions([
                ...$this->zusatzaktionen(),
                EditAction::make()->iconButton(),
                DetachAction::make()->label('Entfernen')->iconButton()->icon(Heroicon::OutlinedLinkSlash)
                    ->modalHeading(static::$modelLabel.' entfernen')
                    ->modalDescription('Die Zuordnung wird gelöscht. Gehört das Kontaktdatum sonst niemandem, wird es ebenfalls gelöscht. Was nur nicht mehr gilt, besser auf „nicht mehr aktuell“ setzen.')
                    ->after(fn (Kontaktdatum $record) => $record->loeschenWennOhneInhaber()),
            ])
            ->emptyStateHeading('Noch nichts eingetragen')
            ->emptyStateDescription(null)
            ->paginated(false);
    }

    /** Weitere Aktionen je Zeile, z. B. die Überweisung bei Konten @return list<\Filament\Actions\Action> */
    protected function zusatzaktionen(): array
    {
        return [];
    }

    private function inhaberBezeichnung(): string
    {
        $inhaber = $this->getOwnerRecord();

        return $inhaber instanceof Modell && method_exists($inhaber, 'protokollhinweis')
            ? '„'.$inhaber->protokollhinweis().'“' : 'diesen Inhaber';
    }

    /** „Diese Adresse ist noch mit folgenden Personen verknüpft: …“ */
    private function hinweisMehrereInhaber(?Model $record): ?string
    {
        if (! $record instanceof Kontaktdatum) {
            return null;
        }
        $weitere = $record->inhabereintraege($this->getOwnerRecord());
        if ($weitere === []) {
            return null;
        }
        $nurPersonen = collect($weitere)->every(fn (array $i): bool => $i['typ'] === 'person');
        $namen = array_map(fn (array $i): string => $nurPersonen ? $i['name'] : $i['art'].': '.$i['name'], $weitere);

        return (static::$geschlecht === 'n' ? 'Dieses ' : 'Diese ').static::$modelLabel.' ist noch mit folgenden '
            .($nurPersonen ? 'Personen' : 'Inhabern').' verknüpft: '.implode('; ', $namen);
    }
}
