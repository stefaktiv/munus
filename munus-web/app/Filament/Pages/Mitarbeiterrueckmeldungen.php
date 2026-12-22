<?php

namespace App\Filament\Pages;

use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Stammdaten\Sprung;
use App\Models\Gemeinde;
use App\Models\Mitarbeiterrueckmeldung;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Online\Mitarbeiteraktualisierung;
use App\Online\OnlineFehler;
use App\Online\Verbindung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Rückmeldungen der Gemeindemitarbeiter (Stufe A5c): um Aktualisierung bitten, Antworten
 * abholen, gemeldete Änderungen prüfen und übernehmen oder verwerfen. Recht „daten.aendern“,
 * für das Anfragen zusätzlich „email.versenden“.
 */
class Mitarbeiterrueckmeldungen extends Page implements HasTable
{
    use InteractsWithTable;

    protected static ?string $title = 'Mitarbeiterrückmeldungen';

    protected static ?string $slug = 'mitarbeiterrueckmeldungen';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 40;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserGroup;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('daten.aendern');
    }

    public static function getNavigationBadge(): ?string
    {
        $anzahl = Mitarbeiterrueckmeldung::query()->where('stand', Mitarbeiterrueckmeldung::OFFEN)->count();

        return $anzahl > 0 ? (string) $anzahl : null;
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Text::make('Gemeindemitarbeiter bekommen eine Mail mit drei Links: Angaben aktuell, Angaben ändern, arbeitet nicht mehr mit. '
                .'Bestätigungen und Abmeldungen übernimmt Munus beim Abholen selbst; gemeldete Änderungen stehen hier zur Prüfung. '
                .'E-Mail-Adressen mit der Sperre „Keine Mitarbeiteraktualisierung“ werden nicht angeschrieben.'),
            EmbeddedTable::make(),
        ]);
    }

    /** @return list<Action> */
    protected function getHeaderActions(): array
    {
        return [
            Action::make('abholen')->label('Rückmeldungen abholen')->icon(Heroicon::OutlinedArrowDownTray)
                ->visible(fn (): bool => Verbindung::eingerichtet())
                ->action(function (): void {
                    try {
                        $e = app(Mitarbeiteraktualisierung::class)->abholen();
                        Notification::make()->success()
                            ->title($e['anzahl'] === 0 ? 'Keine neuen Rückmeldungen' : $e['anzahl'].' Rückmeldung(en) abgeholt')
                            ->body($e['anzahl'] === 0 ? null : self::zusammenfassung($e))->send();
                    } catch (OnlineFehler $f) {
                        Notification::make()->danger()->persistent()->title('Abholen fehlgeschlagen')->body($f->getMessage())->send();
                    }
                    $this->resetTable();
                }),
            self::anfrageaktion('anfragen')->label('Aktualisierung anfragen')->icon(Heroicon::OutlinedPaperAirplane)->color('gray')
                ->schema(fn (): array => [
                    Select::make('gemeinden')->label('Gemeinden')->multiple()->searchable()
                        ->options(fn (): array => Gemeinde::query()->where('aktuell', true)->orderBy('name')->get()
                            ->mapWithKeys(fn (Gemeinde $g): array => [$g->id => $g->bezeichnung()])->all())
                        ->helperText('Leer lassen für alle Gemeinden.'),
                    TextInput::make('monate')->label('Nur wenn die letzte Bestätigung älter ist als … Monate')->numeric()->minValue(0)->default(12)
                        ->helperText('0 = alle anfragen. Angeschrieben werden aktuelle Zuordnungen mit mindestens einer laufenden Aufgabe.'),
                    ...self::mailfelder(),
                ])
                ->fillForm(['monate' => 12, 'betreff' => Mitarbeiteraktualisierung::BETREFF, 'text' => Mitarbeiteraktualisierung::TEXT])
                ->action(function (array $data): void {
                    $zuordnungen = PersonGemeinde::query()->with(['person', 'gemeinde'])->where('inaktuell', false)
                        ->whereHas('aufgaben', fn (Builder $query) => $query->where('inaktuell', false))
                        ->when(filled($data['gemeinden'] ?? null), fn (Builder $query) => $query->whereIn('gemeinde_id', $data['gemeinden']))
                        ->when((int) ($data['monate'] ?? 0) > 0, fn (Builder $query) => $query->where(fn (Builder $q) => $q
                            ->whereNull('aktualisierung_bestaetigt_am')->orWhere('aktualisierung_bestaetigt_am', '<', now()->subMonths((int) $data['monate']))))
                        ->orderBy('id')->get();
                    self::anfragen($zuordnungen, $data);
                }),
        ];
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(Mitarbeiterrueckmeldung::query()->with(['personGemeinde.person', 'personGemeinde.gemeinde']))
            ->defaultSort('id', 'desc')
            ->emptyStateHeading('Keine Rückmeldungen')
            ->columns([
                TextColumn::make('rueckgemeldet_am')->label('Rückmeldung')->date('d.m.Y')->placeholder('–')->sortable(),
                TextColumn::make('person')->label('Person')
                    ->state(fn (Mitarbeiterrueckmeldung $record): string => $record->personGemeinde?->person?->name() ?? '(gelöscht)')
                    ->description(fn (Mitarbeiterrueckmeldung $record): ?string => $record->personGemeinde?->gemeinde?->bezeichnung())
                    ->url(fn (Mitarbeiterrueckmeldung $record): ?string => $record->personGemeinde?->person
                        ? PersonResource::getUrl('edit', ['record' => $record->personGemeinde->person]) : null),
                TextColumn::make('status')->label('Antwort')->badge()
                    ->formatStateUsing(fn (int $state): string => Mitarbeiterrueckmeldung::STATUS[$state] ?? (string) $state)
                    ->color(fn (int $state): string => match ($state) {
                        Mitarbeiterrueckmeldung::AKTUELL => 'success', Mitarbeiterrueckmeldung::GEAENDERT => 'warning',
                        Mitarbeiterrueckmeldung::INAKTUELL => 'danger', default => 'gray'
                    }),
                TextColumn::make('stand')->label('Stand')->badge()->color('gray')
                    ->formatStateUsing(fn (string $state): string => Mitarbeiterrueckmeldung::STAENDE[$state] ?? $state),
                TextColumn::make('ergebnis')->label('Ergebnis')->wrap()->placeholder('–'),
            ])
            ->filters([
                SelectFilter::make('stand')->label('Stand')->options(Mitarbeiterrueckmeldung::STAENDE)->default(Mitarbeiterrueckmeldung::OFFEN),
                SelectFilter::make('status')->label('Antwort')->options(Mitarbeiterrueckmeldung::STATUS),
            ])
            ->recordActions([
                Sprung::zurPerson(fn (Mitarbeiterrueckmeldung $record): ?Person => $record->personGemeinde?->person),
                Action::make('pruefen')->label('Prüfen')->icon(Heroicon::OutlinedCheck)->button()
                    ->visible(fn (Mitarbeiterrueckmeldung $record): bool => $record->stand === Mitarbeiterrueckmeldung::OFFEN)
                    ->modalHeading(fn (Mitarbeiterrueckmeldung $record): string => 'Rückmeldung von '.($record->personGemeinde?->person?->name() ?? '?'))
                    ->modalWidth('3xl')->modalSubmitActionLabel('Ausgewählte übernehmen')
                    ->fillForm(fn (Mitarbeiterrueckmeldung $record): array => ['bereiche' => array_keys(Mitarbeiteraktualisierung::vergleich($record))])
                    ->schema(fn (Mitarbeiterrueckmeldung $record): array => [
                        Text::make(new HtmlString(self::gegenueberstellung($record))),
                        CheckboxList::make('bereiche')->label('Übernehmen')
                            ->options(array_intersect_key(Mitarbeiteraktualisierung::BEREICHE, Mitarbeiteraktualisierung::vergleich($record)))
                            ->helperText('Geänderte Anschriften, E-Mail-Adressen und Rufnummern kommen als neue Kontaktdaten hinzu; die bisherigen gelten für die Person als nicht mehr aktuell, andere Inhaber behalten sie.'),
                    ])
                    ->action(function (Mitarbeiterrueckmeldung $record, array $data): void {
                        try {
                            $ergebnis = Mitarbeiteraktualisierung::uebernehmen($record, $data['bereiche'] ?? []);
                            Notification::make()->success()->title('Rückmeldung erledigt')->body($ergebnis)->send();
                        } catch (ValidationException $v) {
                            Notification::make()->danger()->title('Nicht übernommen')->body(collect($v->errors())->flatten()->implode("\n"))->send();
                        }
                        $this->resetTable();
                    }),
                Action::make('verwerfen')->label('Verwerfen')->icon(Heroicon::OutlinedTrash)->color('danger')->iconButton()
                    ->visible(fn (Mitarbeiterrueckmeldung $record): bool => $record->stand === Mitarbeiterrueckmeldung::OFFEN)
                    ->requiresConfirmation()->modalHeading('Rückmeldung verwerfen')
                    ->modalDescription('Die gemeldeten Änderungen werden nicht übernommen und gelöscht.')
                    ->modalSubmitActionLabel('Verwerfen')
                    ->action(function (Mitarbeiterrueckmeldung $record): void {
                        Mitarbeiteraktualisierung::verwerfen($record);
                        Notification::make()->success()->title('Verworfen')->send();
                        $this->resetTable();
                    }),
            ])
            ->paginated([25, 50, 100]);
    }

    /** Aktion mit Rechteprüfung, auch für die Gemeindezuordnungen */
    public static function anfrageaktion(string $name): Action
    {
        return Action::make($name)->modalHeading('Gemeindemitarbeiter um Aktualisierung bitten')
            ->modalSubmitActionLabel('Senden')->modalWidth('2xl')
            ->visible(fn (): bool => Verbindung::eingerichtet() && (bool) auth()->user()?->darf('email.versenden') && (bool) auth()->user()?->darf('daten.aendern'));
    }

    /** @return list<mixed> */
    public static function mailfelder(): array
    {
        return [
            TextInput::make('betreff')->label('Betreff')->required()->maxLength(200),
            Textarea::make('text')->label('Text')->required()->rows(12)
                ->helperText('Platzhalter: {Anrede}, {Vorname}, {Nachname}, {Gemeinde}, {Aufgaben}, {Link_aktuell}, {Link_aendern}, {Link_nicht_mehr_aktuell}.'),
        ];
    }

    /**
     * @param  Collection<int, PersonGemeinde>  $zuordnungen
     * @param  array<string, mixed>  $data
     */
    public static function anfragen(Collection $zuordnungen, array $data): void
    {
        if ($zuordnungen->isEmpty()) {
            Notification::make()->warning()->title('Niemand anzuschreiben')->body('Keine passende Zuordnung zu einer Gemeinde gefunden.')->send();

            return;
        }
        try {
            $e = app(Mitarbeiteraktualisierung::class)->anfragen($zuordnungen, auth()->user(), (string) $data['betreff'], (string) $data['text']);
        } catch (OnlineFehler $f) {
            Notification::make()->danger()->persistent()->title('Anfrage fehlgeschlagen')->body($f->getMessage())->send();

            return;
        } catch (ValidationException $v) {
            Notification::make()->danger()->persistent()->title('Anfrage nicht gesendet')->body(collect($v->errors())->flatten()->implode("\n"))->send();

            return;
        }
        Notification::make()->status($e['uebergangen'] === [] ? 'success' : 'warning')->persistent($e['uebergangen'] !== [])
            ->title($e['angefragt'].' Person(en) angeschrieben')
            ->body($e['uebergangen'] === [] ? null : "Übergangen:\n".implode("\n", array_slice($e['uebergangen'], 0, 30))
                .(count($e['uebergangen']) > 30 ? "\n… und ".(count($e['uebergangen']) - 30).' weitere' : ''))
            ->send();
    }

    /** @param  array{anzahl: int, aktuell: int, geaendert: int, inaktuell: int, ohne: int, unbekannt: int}  $e */
    public static function zusammenfassung(array $e): string
    {
        return implode(' ', array_filter([
            $e['aktuell'] > 0 ? $e['aktuell'].' bestätigt.' : null,
            $e['geaendert'] > 0 ? $e['geaendert'].' mit Änderungen zum Prüfen.' : null,
            $e['inaktuell'] > 0 ? $e['inaktuell'].' arbeiten nicht mehr mit (Zuordnung beendet).' : null,
            $e['ohne'] > 0 ? $e['ohne'].' ohne Antwort.' : null,
            $e['unbekannt'] > 0 ? $e['unbekannt'].' passten zu keiner laufenden Anfrage und wurden übergangen.' : null,
        ]));
    }

    private static function gegenueberstellung(Mitarbeiterrueckmeldung $r): string
    {
        $vergleich = Mitarbeiteraktualisierung::vergleich($r);
        if ($vergleich === []) {
            return '<p class="text-sm">Die gemeldeten Angaben stimmen mit den gespeicherten überein. „Übernehmen“ vermerkt die Bestätigung.</p>';
        }
        $html = '<table class="w-full text-sm"><thead><tr class="text-start"><th class="text-start pe-3">Angabe</th>'
            .'<th class="text-start pe-3">Bisher</th><th class="text-start">Gemeldet</th></tr></thead><tbody>';
        foreach ($vergleich as $zeilen) {
            foreach ($zeilen as $z) {
                $html .= '<tr class="border-t"><td class="pe-3 font-medium">'.e($z['feld']).'</td><td class="pe-3">'.e($z['alt'] ?: '–')
                    .'</td><td class="text-primary-600">'.e($z['neu']).'</td></tr>';
            }
        }

        return $html.'</tbody></table>';
    }
}
