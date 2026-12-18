<?php

namespace App\Filament\Resources\Umsaetze;

use App\Filament\Buchhaltung\BuchungenRelationManager;
use App\Filament\Resources\Buchungen\BuchungResource;
use App\Filament\Resources\Umsaetze\Seiten\UmsaetzeListe;
use App\Filament\Resources\Umsaetze\Seiten\UmsatzAnsehen;
use App\Models\Buchung;
use App\Models\Konto;
use App\Models\Umsatz;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Enums\Alignment;
use Filament\Support\Enums\Width;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TrashedFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/**
 * Umsätze der Finanzkonten: Kontoauszüge einlesen, Kassenumsätze erfassen, verbuchen.
 * Barkassen zeigen den laufenden Kassenstand (berechnet).
 */
class UmsatzResource extends Resource
{
    protected static ?string $model = Umsatz::class;

    protected static ?string $modelLabel = 'Umsatz';

    protected static ?string $pluralModelLabel = 'Umsätze';

    protected static ?string $slug = 'umsaetze';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedArrowsRightLeft;

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->withTrashed()->with('konto')
            ->select('umsaetze.*')
            ->selectRaw(Umsatz::verbuchtSql().' as verbucht_summe')
            ->selectRaw(Umsatz::standSql().' as laufender_stand');
    }

    /** @return array<int, string> */
    public static function kontenauswahl(bool $nurKassen = false): array
    {
        return Umsatz::finanzkonten()->when($nurKassen, fn (Builder $q) => $q->where('barkonto', true))->get()
            ->mapWithKeys(fn (Konto $k): array => [$k->id => Umsatz::kontobezeichnung($k)])->all();
    }

    /** Formular für Kassenumsätze und von Hand erfasste Bankumsätze. */
    public static function form(Schema $schema): Schema
    {
        $fest = fn (?Umsatz $record): bool => $record !== null && ($record->importiert || $record->buchungen()->exists());

        return $schema->columns(2)->components([
            Select::make('konto_id')->label('Finanzkonto')->required()->options(fn (): array => self::kontenauswahl())
                ->default(fn (): ?int => array_key_first(self::kontenauswahl(true)))->disabled($fest),
            DatePicker::make('buchungstag')->label('Datum')->required()->default(fn (): string => today()->toDateString())->disabled($fest),
            TextInput::make('betrag')->label('Betrag')->required()->numeric()->suffix('€')
                ->rule('not_in:0')->validationMessages(['not_in' => 'Der Betrag darf nicht 0 sein.'])
                ->helperText('Eingänge positiv, Ausgänge negativ (z. B. -25.50).')->disabled($fest),
            // Munus 1: Auftraggeber und Verwendungszweck mit mindestens 6 Zeichen
            TextInput::make('gegenkonto_name')->label('Von oder an')->required()->minLength(6)->maxLength(140)->disabled($fest),
            TextInput::make('verwendungszweck')->label('Verwendungszweck')->required()->minLength(6)->maxLength(500)->columnSpanFull()->disabled($fest),
            TextInput::make('notiz')->label('Notiz')->maxLength(255)->columnSpanFull(),
        ]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Umsatz')->columns(3)->columnSpanFull()->schema([
                TextEntry::make('konto_id')->label('Finanzkonto')->formatStateUsing(fn (Umsatz $record): string => Umsatz::kontobezeichnung($record->konto)),
                TextEntry::make('buchungstag')->label('Buchungstag')->date('d.m.Y'),
                TextEntry::make('valuta')->label('Valuta')->date('d.m.Y')->placeholder('–'),
                TextEntry::make('betrag')->label('Betrag')->formatStateUsing(fn (string $state): string => Buchung::euro($state)),
                TextEntry::make('rest')->label('Noch zu verbuchen')->state(fn (Umsatz $record): string => Buchung::euro($record->restbetrag())),
                TextEntry::make('gegenkonto_name')->label('Von oder an')->placeholder('–'),
                TextEntry::make('gegenkonto_iban')->label('IBAN')->placeholder('–'),
                TextEntry::make('verwendungszweck')->label('Verwendungszweck')->placeholder('–')->columnSpan(2),
                TextEntry::make('notiz')->label('Notiz')->placeholder('–')->columnSpanFull(),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort(fn (Builder $query) => $query->orderByDesc('buchungstag')->orderByDesc('id'))
            ->columns([
                TextColumn::make('buchungstag')->label('Datum')->date('d.m.Y')->sortable(),
                TextColumn::make('konto_id')->label('Konto')->formatStateUsing(fn (Umsatz $record): string => Umsatz::kontobezeichnung($record->konto))
                    ->limit(22)->toggleable(),
                TextColumn::make('gegenkonto_name')->label('Von oder an')->searchable()->limit(30),
                TextColumn::make('verwendungszweck')->label('Verwendungszweck')->searchable()->limit(50)->wrap(),
                TextColumn::make('betrag')->label('Betrag')->sortable()->alignment(Alignment::End)
                    ->formatStateUsing(fn (string $state): string => Buchung::euro($state))
                    ->color(fn (string $state): ?string => (float) $state < 0 ? 'danger' : null),
                TextColumn::make('laufender_stand')->label('Kassenstand')->alignment(Alignment::End)
                    ->state(fn (Umsatz $record): ?string => $record->konto?->barkonto && ! $record->trashed() ? Buchung::euro($record->laufender_stand) : null)
                    ->tooltip('Berechnet aus allen Kassenumsätzen bis zu diesem'),
                TextColumn::make('stand')->label('Verbucht')->badge()
                    ->state(fn (Umsatz $record): string => $record->trashed() ? 'Gelöscht' : self::standText($record))
                    ->color(fn (string $state): string => match ($state) {
                        'Verbucht' => 'success', 'Offen' => 'danger', 'Gelöscht' => 'gray', 'Anfangsbestand' => 'info', default => 'warning',
                    }),
            ])
            ->filters([
                SelectFilter::make('konto_id')->label('Finanzkonto')->options(fn (): array => self::kontenauswahl()),
                SelectFilter::make('jahr')->label('Jahr')
                    ->options(fn (): array => collect(range((int) today()->year, (int) today()->year - 10))->mapWithKeys(fn (int $j): array => [$j => (string) $j])->all())
                    ->query(fn (Builder $query, array $data) => filled($data['value'] ?? null) ? $query->whereYear('buchungstag', (int) $data['value']) : $query),
                TrashedFilter::make()->label('Gelöschte Umsätze')->placeholder('Ohne gelöschte')->trueLabel('Mit gelöschten')->falseLabel('Nur gelöschte'),
            ])
            ->recordActions([
                self::verbuchenAktion()->iconButton(),
                ViewAction::make()->iconButton(),
                ActionGroup::make([
                    EditAction::make()
                        ->using(fn (Umsatz $record, array $data, EditAction $action): Umsatz => BuchungResource::sicher($action, fn (): Umsatz => tap($record)->update($data))),
                    DeleteAction::make()
                        ->modalDescription('Der Umsatz erhält einen Löschvermerk und bleibt im Protokoll sichtbar.')
                        ->using(fn (Umsatz $record, DeleteAction $action): bool => BuchungResource::sicher($action, fn (): bool => (bool) $record->delete())),
                ]),
            ])
            ->emptyStateHeading('Noch keine Umsätze')
            ->emptyStateDescription('Kontoauszüge im Format CAMT.053 einlesen oder Kassenumsätze erfassen.');
    }

    public static function standText(Umsatz $umsatz): string
    {
        if ($umsatz->anfangsbestand) {
            return 'Anfangsbestand';
        }
        $verbucht = round((float) ($umsatz->verbucht_summe ?? $umsatz->verbucht()), 2);

        return match (true) {
            $verbucht === 0.0 => 'Offen',
            round((float) $umsatz->betrag - $verbucht, 2) === 0.0 => 'Verbucht',
            default => 'Teilweise',
        };
    }

    /** Legt die nächste Buchung zum Umsatz an, vorbelegt mit Restbetrag und Vorschlag. */
    public static function verbuchenAktion(): Action
    {
        return Action::make('verbuchen')->label('Verbuchen')->icon(Heroicon::OutlinedBanknotes)->color('primary')
            ->tooltip('Verbuchen')
            ->visible(fn (Umsatz $record): bool => ! $record->trashed() && $record->restbetrag() !== 0.0
                && (bool) auth()->user()?->can('create', Buchung::class))
            ->modalHeading(fn (Umsatz $record): string => 'Umsatz verbuchen: '.$record->bezeichnung())
            ->modalDescription(fn (Umsatz $record): string => 'Noch zu verbuchen: '.Buchung::euro($record->restbetrag())
                .'. Für eine Aufteilung den Teilbetrag eintragen und danach den Rest verbuchen.')
            ->fillForm(fn (Umsatz $record): array => $record->vorschlag())
            // Das Formular gehört zu einer neuen Buchung, nicht zum Umsatz der Zeile
            ->schema(fn (Schema $schema): Schema => $schema->model(Buchung::class)->components(BuchungResource::felder(umsatz: true)))
            ->modalSubmitActionLabel('Buchen')->modalWidth(Width::SixExtraLarge)
            ->action(function (Umsatz $record, array $data, Action $action): void {
                BuchungResource::sicher($action, fn (): Buchung => $record->buchungen()->create($data));
                $rest = $record->restbetrag();
                Notification::make()->success()->title('Gebucht')
                    ->body($rest === 0.0 ? 'Der Umsatz ist vollständig verbucht.' : 'Noch zu verbuchen: '.Buchung::euro($rest))->send();
            });
    }

    public static function getRelations(): array
    {
        return [BuchungenRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => UmsaetzeListe::route('/'),
            'view' => UmsatzAnsehen::route('/{record}'),
        ];
    }
}
