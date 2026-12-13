<?php

namespace App\Filament\Resources\Zuwendungsbestaetigungen;

use App\Buchhaltung\Zuwendungen;
use App\Filament\Resources\Zuwendungsbestaetigungen\Seiten\ZuwendungsbestaetigungenListe;
use App\Models\Buchung;
use App\Models\Zuwendungsbestaetigung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Forms\Components\Textarea;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\RepeatableEntry\TableColumn;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Support\Enums\Alignment;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Register der Zuwendungsbestätigungen (neu gegenüber Munus 1): ausstellen, Doppel
 * herunterladen, ersetzen und zurückziehen. Siehe App\Buchhaltung\Zuwendungen.
 */
class ZuwendungsbestaetigungResource extends Resource
{
    protected static ?string $model = Zuwendungsbestaetigung::class;

    protected static ?string $modelLabel = 'Zuwendungsbestätigung';

    protected static ?string $pluralModelLabel = 'Zuwendungsbestätigungen';

    protected static ?string $slug = 'zuwendungsbestaetigungen';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 30;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedReceiptPercent;

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort(fn (Builder $query) => $query->orderByDesc('jahr')->orderByDesc('laufnummer'))
            ->columns([
                TextColumn::make('nummer')->label('Nummer')->searchable()->sortable(),
                TextColumn::make('angelegt_am')->label('Ausgestellt')->date('d.m.Y')->sortable(),
                TextColumn::make('empfaenger_name')->label('Zuwendender')->searchable()->wrap(),
                TextColumn::make('zeitraum')->label('Zeitraum')
                    ->state(fn (Zuwendungsbestaetigung $record): string => $record->einzelbestaetigung
                        ? $record->beginn->format('d.m.Y') : $record->beginn->format('d.m.Y').' – '.$record->ende->format('d.m.Y')),
                TextColumn::make('einzelbestaetigung')->label('Art')
                    ->formatStateUsing(fn (bool $state): string => $state ? 'Einzel' : 'Sammel'),
                TextColumn::make('betrag')->label('Betrag')->alignment(Alignment::End)->sortable()
                    ->formatStateUsing(fn (string $state): string => Buchung::euro($state)),
                TextColumn::make('stand')->label('Stand')->badge()
                    ->formatStateUsing(fn (string $state): string => Zuwendungsbestaetigung::STAENDE[$state][0] ?? $state)
                    ->color(fn (string $state): string => Zuwendungsbestaetigung::STAENDE[$state][1] ?? 'gray')
                    ->description(fn (Zuwendungsbestaetigung $record): ?string => match ($record->stand) {
                        Zuwendungsbestaetigung::ERSETZT => 'durch '.$record->ersetztDurch?->nummer,
                        Zuwendungsbestaetigung::ZURUECKGEZOGEN => $record->zurueckgezogen_grund,
                        default => $record->ersetzt ? 'Ersatz für '.$record->ersetzt->nummer : null,
                    }),
            ])
            ->filters([
                SelectFilter::make('jahr')->label('Jahr')
                    ->options(fn (): array => Zuwendungsbestaetigung::query()->distinct()->orderByDesc('jahr')->pluck('jahr', 'jahr')->all()),
                SelectFilter::make('stand')->label('Stand')
                    ->options(array_map(fn (array $s): string => $s[0], Zuwendungsbestaetigung::STAENDE)),
            ])
            ->recordActions([
                Action::make('doppel')->label('PDF')->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')
                    ->tooltip('Ausgestellte Bestätigung (Doppel) herunterladen')
                    ->action(fn (Zuwendungsbestaetigung $record): StreamedResponse => self::doppel($record)),
                ActionGroup::make([
                    Action::make('buchungen')->label('Zuwendungen')->icon(Heroicon::OutlinedListBullet)
                        ->modalHeading(fn (Zuwendungsbestaetigung $record): string => 'Zuwendungen der Bestätigung '.$record->nummer)
                        ->modalSubmitAction(false)->modalCancelActionLabel('Schließen')
                        ->schema([
                            Section::make()->schema([
                                RepeatableEntry::make('buchungen')->hiddenLabel()
                                    ->table([TableColumn::make('Datum'), TableColumn::make('Buchungsart'), TableColumn::make('Text'), TableColumn::make('Betrag')])
                                    ->schema([
                                        TextEntry::make('datum')->date('d.m.Y'),
                                        TextEntry::make('buchungsart.titel'),
                                        TextEntry::make('text')->placeholder('–'),
                                        TextEntry::make('betrag')->formatStateUsing(fn (string $state): string => Buchung::euro($state)),
                                    ]),
                                TextEntry::make('angelegtVon.vorname')->label('Ausgestellt von')
                                    ->state(fn (Zuwendungsbestaetigung $record): string => trim(($record->angelegtVon?->vorname ?? '').' '.($record->angelegtVon?->nachname ?? '')) ?: '–'),
                                TextEntry::make('doppel.pruefsumme')->label('Prüfsumme des Doppels (SHA-256)')->copyable(),
                            ]),
                        ]),
                    Action::make('ersetzen')->label('Ersetzen')->icon(Heroicon::OutlinedArrowPath)->color('warning')
                        ->authorize(fn (Zuwendungsbestaetigung $record): bool => (bool) auth()->user()?->can('ersetzen', $record))
                        ->requiresConfirmation()
                        ->modalDescription('Es wird eine neue Bestätigung mit neuer Nummer und der aktuellen Anschrift ausgestellt. Sie trägt den Vermerk „Ersatz für …“; die bisherige wird ungültig. Bitte das bisherige Original zurückfordern.')
                        ->action(function (Zuwendungsbestaetigung $record, Action $action): void {
                            $neu = self::ausfuehren(fn () => Zuwendungen::ersetzen($record), $action);
                            Notification::make()->success()->title('Ersetzt durch '.$neu->nummer)->send();
                        }),
                    Action::make('zurueckziehen')->label('Zurückziehen')->icon(Heroicon::OutlinedNoSymbol)->color('danger')
                        ->authorize(fn (Zuwendungsbestaetigung $record): bool => (bool) auth()->user()?->can('zurueckziehen', $record))
                        ->modalDescription('Die Bestätigung wird ungültig und bleibt im Register. Ihre Buchungen werden in offenen Jahren wieder entsperrt.')
                        ->schema([Textarea::make('grund')->label('Grund')->required()->maxLength(500)])
                        ->action(function (Zuwendungsbestaetigung $record, array $data, Action $action): void {
                            self::ausfuehren(fn () => Zuwendungen::zurueckziehen($record, $data['grund']), $action);
                            Notification::make()->success()->title('Zurückgezogen')->send();
                        }),
                ])->icon(Heroicon::OutlinedEllipsisVertical),
            ]);
    }

    public static function doppel(Zuwendungsbestaetigung $bestaetigung): StreamedResponse
    {
        $pdf = $bestaetigung->doppel?->pdf() ?? abort(404);

        return response()->streamDownload(fn () => print ($pdf), $bestaetigung->dateiname(), ['Content-Type' => 'application/pdf']);
    }

    /** Führt aus und zeigt Fehler als Meldung. */
    public static function ausfuehren(callable $schritt, Action $action): mixed
    {
        try {
            return $schritt();
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title('Nicht möglich')->body(implode(' ', $fehler->validator->errors()->all()))->persistent()->send();
            $action->halt();
        }

        return null;
    }

    public static function getPages(): array
    {
        return ['index' => ZuwendungsbestaetigungenListe::route('/')];
    }
}
