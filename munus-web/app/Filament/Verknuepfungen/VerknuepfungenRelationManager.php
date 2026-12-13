<?php

namespace App\Filament\Verknuepfungen;

use App\Filament\Concerns\NachPersonenreiter;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Gemeinden\GemeindeResource;
use App\Filament\Resources\Jugendringe\JugendringResource;
use App\Filament\Resources\Organisationen\OrganisationResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Resources\Verbaende\VerbandResource;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Jugendring;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Verband;
use App\Models\Verknuepfung;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Toggle;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Validation\Rules\Unique;

/**
 * Gemeinsame Grundlage der Verknüpfungsreiter (Person–Gemeinde, Person–Verband usw.).
 *
 * Derselbe Reiter erscheint auf beiden Seiten: bei der Person heißt er „Gemeinden“ und
 * wählt die Gemeinde aus, bei der Gemeinde heißt er „Personen“ und wählt die Person aus.
 * Welche Seite gerade „die andere“ ist, ergibt sich aus Verknuepfung::SEITEN.
 */
abstract class VerknuepfungenRelationManager extends RelationManager
{
    use NachPersonenreiter;

    /** @var class-string<Verknuepfung> */
    protected static string $verknuepfung;

    /** Spalte, nach der die Liste zuerst sortiert wird (nicht mehr Aktuelles nach unten). */
    protected static ?string $sortierung = 'inaktuell';

    /**
     * Modell => [Resource, Titelspalte, Suchspalten]
     *
     * @var array<class-string<Model>, array{0: class-string<resource>, 1: string, 2: list<string>}>
     */
    private const AUSWAHL = [
        Person::class => [PersonResource::class, 'nachname', ['nachname', 'vorname', 'rufname']],
        Gemeinde::class => [GemeindeResource::class, 'name', ['name', 'ort']],
        Verband::class => [VerbandResource::class, 'name', ['name', 'kuerzel']],
        Jugendring::class => [JugendringResource::class, 'ort', ['ort']],
        Organisation::class => [OrganisationResource::class, 'name', ['name']],
        Freizeit::class => [FreizeitResource::class, 'titel', ['titel', 'titel_zusatz', 'ort']],
    ];

    /** Felder der Verknüpfung (ohne die Auswahl der anderen Seite). @return array<int, mixed> */
    abstract protected function felder(): array;

    /** Spalten der Verknüpfung (ohne die andere Seite). @return array<int, mixed> */
    abstract protected function spalten(): array;

    public static function getTitle(Model $ownerRecord, string $pageClass): string
    {
        [, $resource] = static::gegenseiteFuer($ownerRecord);

        return $resource::getPluralModelLabel();
    }

    /**
     * Fremdschlüssel, Resource und Beziehung der anderen Seite.
     *
     * @return array{0: string, 1: class-string<resource>, 2: string}
     */
    protected static function gegenseiteFuer(Model $inhaber): array
    {
        $eigene = null;
        foreach ((static::$verknuepfung)::SEITEN as $spalte => [$klasse, $beziehung]) {
            if ($eigene === null && $inhaber instanceof $klasse) {
                $eigene = $spalte;

                continue;
            }

            return [$spalte, self::AUSWAHL[$klasse][0], $beziehung];
        }

        throw new \LogicException('Verknüpfung ohne andere Seite');
    }

    /** Fremdschlüssel des Datensatzes, dessen Reiter gerade offen ist (z. B. person_id). */
    protected function eigeneSpalte(): string
    {
        return $this->getRelationship()->getForeignKeyName();
    }

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([$this->gegenseiteAuswahl(), ...$this->felder()]);
    }

    protected function gegenseiteAuswahl(): Select
    {
        $inhaber = $this->getOwnerRecord();
        [$spalte, $resource, $beziehung] = static::gegenseiteFuer($inhaber);
        $klasse = $resource::getModel();
        [, $titelspalte, $suchspalten] = self::AUSWAHL[$klasse];

        return Select::make($spalte)->label($resource::getModelLabel())
            ->relationship($beziehung, $titelspalte, function (Builder $query) use ($klasse, $inhaber): void {
                if (in_array(SoftDeletes::class, class_uses_recursive($klasse), true)) {
                    $query->withoutTrashed();
                }
                if ($inhaber instanceof $klasse) {
                    $query->whereKeyNot($inhaber->getKey());
                }
            })
            ->getOptionLabelFromRecordUsing(fn (Model $record): string => self::bezeichnung($record))
            ->searchable($suchspalten)->preload($klasse !== Person::class)
            ->required()
            ->unique((static::$verknuepfung), $spalte, ignoreRecord: true,
                modifyRuleUsing: fn (Unique $rule): Unique => $rule->where($this->eigeneSpalte(), $inhaber->getKey()))
            ->validationMessages(['unique' => 'Diese Verknüpfung ist schon eingetragen.'])
            ->columnSpanFull();
    }

    public function table(Table $table): Table
    {
        [, $resource, $beziehung] = static::gegenseiteFuer($this->getOwnerRecord());

        return $table
            ->recordTitle(fn (Model $record): string => self::bezeichnung($record->{$beziehung}))
            ->modifyQueryUsing(fn (Builder $query) => $query->with($beziehung)
                ->when(static::$sortierung, fn (Builder $q, string $s) => $q->orderBy($s))->orderBy('id'))
            ->columns([
                TextColumn::make('gegenseite')->label($resource::getModelLabel())->weight('medium')
                    ->state(fn (Model $record): string => self::bezeichnung($record->{$beziehung}))
                    ->description(fn (Model $record): ?string => method_exists($record->{$beziehung}, 'trashed') && $record->{$beziehung}->trashed() ? 'gelöscht' : null)
                    ->url(fn (Model $record): ?string => $record->{$beziehung}
                        ? $resource::getUrl(auth()->user()?->can('update', $record->{$beziehung}) ? 'edit' : 'view', ['record' => $record->{$beziehung}])
                        : null),
                ...$this->spalten(),
            ])
            ->headerActions([$this->neuAktion($resource)])
            ->recordActions($this->zeilenaktionen())
            ->emptyStateHeading('Noch nichts eingetragen')
            ->emptyStateDescription(null)
            ->paginated(false);
    }

    /** @param  class-string<resource>  $resource */
    protected function neuAktion(string $resource): CreateAction
    {
        return CreateAction::make()->label('Neu')->modalHeading($this->neuUeberschrift($resource))
            ->modalSubmitActionLabel('Speichern')->createAnother(false);
    }

    /** @return array<int, mixed> */
    protected function zeilenaktionen(): array
    {
        return [
            ViewAction::make()->iconButton()->hidden(fn (Model $record): bool => ! $this->isReadOnly() && (bool) auth()->user()?->can('update', $record)),
            EditAction::make()->iconButton(),
            DeleteAction::make()->label('Entfernen')->iconButton()->icon(Heroicon::OutlinedLinkSlash)
                ->modalHeading('Verknüpfung entfernen')
                ->modalDescription('Die Verknüpfung wird gelöscht. Was nur nicht mehr gilt, besser auf „nicht mehr aktuell“ setzen; dann bleibt es als Verlauf sichtbar.'),
        ];
    }

    /** @param  class-string<resource>  $resource */
    protected function neuUeberschrift(string $resource): string
    {
        return $resource::getModelLabel().' zuordnen';
    }

    // ------------------------------------------------------------ Bausteine für Unterklassen

    public static function bezeichnung(?Model $datensatz): string
    {
        return match (true) {
            $datensatz instanceof Person => $datensatz->auswahltext(),
            $datensatz !== null && method_exists($datensatz, 'protokollhinweis') => $datensatz->protokollhinweis(),
            default => '?',
        };
    }

    public static function datum(string $feld, string $beschriftung): DatePicker
    {
        return DatePicker::make($feld)->label($beschriftung);
    }

    /** Ja/Nein-Feld, das ein „seit“-Datum daneben einblendet. @return array<int, mixed> */
    public static function mitDatum(string $feld, string $beschriftung, string $datumsfeld, string $datumsbeschriftung = 'seit'): array
    {
        return [
            Toggle::make($feld)->label($beschriftung)->live()->inline(false),
            self::datum($datumsfeld, $datumsbeschriftung)->visible(fn ($get): bool => (bool) $get($feld)),
        ];
    }

    public static function inaktuell(): Toggle
    {
        return Toggle::make('inaktuell')->label('Nicht mehr aktuell')->helperText('Bleibt als Verlauf sichtbar.')->inline(false);
    }

    public static function aktuellspalte(): IconColumn
    {
        return IconColumn::make('inaktuell')->label('Aktuell')
            ->icon(fn (bool $state): Heroicon => $state ? Heroicon::OutlinedXCircle : Heroicon::OutlinedCheckCircle)
            ->color(fn (bool $state): string => $state ? 'gray' : 'success')
            ->tooltip(fn (Model $record): ?string => $record->getAttribute('inaktuell_seit')
                ? 'Nicht mehr aktuell seit '.$record->getAttribute('inaktuell_seit')->format('d.m.Y') : null);
    }

    /** Spalte mit Merkmalen als Abzeichen. @param  callable(Model): array<int, string>  $merkmale */
    public static function merkmalspalte(string $name, string $beschriftung, callable $merkmale): TextColumn
    {
        return TextColumn::make($name)->label($beschriftung)->badge()->color('gray')->state($merkmale);
    }
}
