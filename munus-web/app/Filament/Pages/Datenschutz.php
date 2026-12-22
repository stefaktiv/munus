<?php

namespace App\Filament\Pages;

use App\Briefe\Schreiben;
use App\Datenschutz\Aussonderung;
use App\Datenschutz\Loeschung;
use App\Datenschutz\Personenbrief;
use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Person;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\BulkAction;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Datenschutz (Munus 1: Datenschutzmenü; Recht „Datenschutzfunktionen“):
 *
 * - Aussonderung: Personen ohne Aktivität seit vielen Jahren, mit Infoschreiben und Anonymisieren.
 * - Hinweise nach der Freizeit: Hinweistexte an Anmeldungen, deren Freizeit seit 90 Tagen vorbei
 *   ist, zum Löschen von Hand. Krankheiten löscht Munus nach dieser Frist selbst.
 * - Papierkorb und Aufbewahrung: gelöschte Personen und Personen, deren Daten bis zum Ende der
 *   Aufbewahrungsfrist auf das Steuerrelevante reduziert sind.
 */
class Datenschutz extends Page implements HasTable
{
    use InteractsWithTable;

    public const REITER = [
        'aussonderung' => 'Aussonderung',
        'hinweise' => 'Hinweise nach der Freizeit',
        'papierkorb' => 'Papierkorb und Aufbewahrung',
    ];

    protected static ?string $title = 'Datenschutz';

    protected static ?string $slug = 'datenschutz';

    protected static string|UnitEnum|null $navigationGroup = 'Sonderfunktionen';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShieldCheck;

    public string $reiter = 'aussonderung';

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('datenschutz');
    }

    public function reiterWechseln(string $reiter): void
    {
        if (isset(self::REITER[$reiter])) {
            $this->reiter = $reiter;
            $this->resetTable();
        }
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Actions::make(collect(self::REITER)->map(fn (string $titel, string $schluessel): Action => Action::make('reiter_'.$schluessel)
                ->label($titel)->color(fn (): string => $this->reiter === $schluessel ? 'primary' : 'gray')
                ->action(fn () => $this->reiterWechseln($schluessel)))->values()->all()),
            Text::make(fn (): string => match ($this->reiter) {
                'aussonderung' => 'Personen, die seit dem '.Aussonderung::stichtag()->format('d.m.Y').' nicht geändert wurden, keine aktuelle Zuordnung '
                    .'zu einer Gemeinde, einem Verband, Jugendring oder einer Organisation haben und seitdem weder angemeldet waren noch Buchungen oder '
                    .'Qualifikationen haben. Die Frist von '.Aussonderung::jahre().' Jahren lässt sich unter „Einstellungen“ ändern. '
                    .'Anonymisiert werden Personen mit Anmeldungen, Gemeindemitarbeit oder Buchungen, damit diese für die Statistik bleiben; '
                    .'alle anderen werden endgültig gelöscht. '
                    .'Personen mit Buchungen in der Aufbewahrungsfrist ('.Loeschung::aufbewahrungJahre().' Jahre) lassen sich noch nicht anonymisieren; '
                    .'bei ihnen werden nur die übrigen Daten gelöscht.',
                'hinweise' => 'Hinweistexte an Anmeldungen, deren Freizeit seit mindestens '.Loeschung::KRANKHEITEN_TAGE.' Tagen vorbei ist. Sie werden '
                    .'nur von Hand gelöscht, weil sie auch Nützliches enthalten können. Krankheiten löscht Munus '.Loeschung::KRANKHEITEN_TAGE
                    .' Tage nach dem Ende der letzten Freizeit selbst (zurzeit fällig: '.count(Loeschung::krankheitenFaellig()).'). Die Religion bleibt gespeichert.',
                default => 'Gelöschte Personen bleiben '.Loeschung::PAPIERKORB_TAGE.' Tage im Papierkorb und lassen sich so lange wiederherstellen. '
                    .'Danach löscht Munus sie endgültig. Personen mit Anmeldungen, Gemeindemitarbeit, Buchungen oder Zuwendungsbestätigungen '
                    .'werden stattdessen anonymisiert; '
                    .'läuft noch die Aufbewahrungsfrist, bleiben bis zu ihrem Ende nur Name, Adressen und Konten gespeichert.',
            }),
            EmbeddedTable::make(),
        ]);
    }

    public function table(Table $table): Table
    {
        return match ($this->reiter) {
            'hinweise' => $this->hinweistabelle($table),
            'papierkorb' => $this->papierkorbtabelle($table),
            default => $this->aussonderungstabelle($table),
        };
    }

    private function aussonderungstabelle(Table $table): Table
    {
        return $table
            ->query(Aussonderung::abfrage()->withCount(['anmeldungen', 'buchungen']))
            ->defaultSort('nachname')
            ->emptyStateHeading('Keine Personen zur Aussonderung')
            ->columns([
                self::namensspalte(),
                TextColumn::make('geaendert_am')->label('Zuletzt geändert')->date('d.m.Y')->sortable(),
                TextColumn::make('anmeldungen_count')->label('Anmeldungen')->numeric(),
                TextColumn::make('buchungen_count')->label('Buchungen')->numeric(),
                TextColumn::make('infoschreiben')->label('Infoschreiben')->placeholder('–')
                    ->state(fn (Person $record): ?string => Personenbrief::zuletzt([$record->id], Schreiben::AUSSONDERUNG)[$record->id] ?? null),
                TextColumn::make('aufbewahrung')->label('Aufbewahrung bis')->placeholder('–')
                    ->state(fn (Person $record): ?string => Loeschung::aufbewahrungBis($record)?->format('d.m.Y')),
            ])
            ->recordActions([
                Action::make('infoPdf')->label('Infoschreiben')->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')->iconButton()
                    ->tooltip('Infoschreiben als PDF')
                    ->action(fn (Person $record): StreamedResponse => self::pdfAntwort(collect([$record]), Schreiben::AUSSONDERUNG)),
                self::anonymisierenAktion(),
            ])
            ->toolbarActions([
                BulkAction::make('infoPdfSammel')->label('Infoschreiben als PDF')->icon(Heroicon::OutlinedDocumentArrowDown)
                    ->action(fn (Collection $records): StreamedResponse => self::pdfAntwort($records, Schreiben::AUSSONDERUNG)),
                BulkAction::make('infoMail')->label('Infoschreiben per Mail')->icon(Heroicon::OutlinedEnvelope)
                    ->requiresConfirmation()->modalHeading('Infoschreiben per Mail senden')
                    ->modalDescription(fn (Collection $records): string => 'Jede ausgewählte Person mit E-Mail-Adresse erhält das Infoschreiben vor der Aussonderung als PDF. '
                        .'Text und Frist stehen unter „Brieftexte“.')
                    ->modalSubmitActionLabel('Jetzt senden')->deselectRecordsAfterCompletion()
                    ->action(function (Collection $records): mixed {
                        try {
                            $versand = Personenbrief::mailAnlegen($records, Schreiben::AUSSONDERUNG, self::benutzer());
                        } catch (ValidationException $v) {
                            Notification::make()->danger()->title(collect($v->errors())->flatten()->first())->send();

                            return null;
                        }

                        return redirect(MailversandResource::getUrl('ansehen', ['record' => $versand, 'senden' => 1]));
                    }),
                BulkAction::make('anonymisierenSammel')->label('Anonymisieren oder löschen')->icon(Heroicon::OutlinedEyeSlash)->color('danger')
                    ->requiresConfirmation()->modalHeading('Ausgewählte Personen anonymisieren oder löschen')
                    ->modalDescription('Personen mit Anmeldungen, Gemeindemitarbeit oder Buchungen werden anonymisiert: Name, Kontaktdaten, '
                        .'Beziehungen, Führungszeugnisse, Qualifikationen, Krankheiten und Hinweistexte werden gelöscht, ebenso die Einträge im '
                        .'Änderungsprotokoll; Anmeldungen, Gemeindemitarbeit und Buchungen bleiben ohne Namen für die Statistik. Personen ohne '
                        .'solche Daten werden endgültig gelöscht. Personen mit Buchungen in der Aufbewahrungsfrist behalten bis zu ihrem Ende '
                        .'Name, Adressen und Konten. Das lässt sich nicht rückgängig machen.')
                    ->modalSubmitActionLabel('Jetzt ausführen')->deselectRecordsAfterCompletion()
                    ->action(function (Collection $records): void {
                        $ergebnis = ['anonymisiert' => 0, 'reduziert' => 0, 'geloescht' => 0];
                        foreach ($records as $person) {
                            $ergebnis[self::anonymisierenOderLoeschen($person)]++;
                        }
                        $anzahl = fn (int $n): string => $n === 1 ? 'eine Person' : $n.' Personen';
                        $teile = array_filter([
                            $ergebnis['anonymisiert'] > 0 ? $anzahl($ergebnis['anonymisiert']).' anonymisiert' : null,
                            $ergebnis['geloescht'] > 0 ? $anzahl($ergebnis['geloescht']).' endgültig gelöscht' : null,
                            $ergebnis['reduziert'] > 0 ? 'bei '.$anzahl($ergebnis['reduziert']).' nur die nicht steuerrelevanten Daten gelöscht '
                                .'(Aufbewahrungsfrist läuft noch)' : null,
                        ]);
                        Notification::make()->success()->title(ucfirst(implode(', ', $teile) ?: 'Nichts geändert'))->send();
                    }),
            ])
            ->paginated([25, 50, 100]);
    }

    private function hinweistabelle(Table $table): Table
    {
        return $table
            ->query(Loeschung::hinweistexteNachFreizeit()->with(['person' => fn ($q) => $q->withTrashed(), 'freizeit']))
            ->defaultSort('id')
            ->emptyStateHeading('Keine Hinweistexte nach der Freizeit')
            ->columns([
                TextColumn::make('person.nachname')->label('Person')
                    ->formatStateUsing(fn (Anmeldung $record): string => (string) $record->person?->name()),
                TextColumn::make('freizeit.titel')->label('Freizeit')
                    ->formatStateUsing(fn (Anmeldung $record): string => (string) $record->freizeit?->bezeichnung())
                    ->description(fn (Anmeldung $record): ?string => $record->freizeit?->zeitraum()),
                TextColumn::make('hinweistext')->label('Hinweistext')->wrap(),
            ])
            ->recordActions([
                Action::make('hinweisLoeschen')->label('Löschen')->icon(Heroicon::OutlinedTrash)->color('danger')->iconButton()
                    ->requiresConfirmation()->modalHeading('Hinweistext löschen')
                    ->action(function (Anmeldung $record): void {
                        $record->update(['hinweistext' => null]);
                        Notification::make()->success()->title('Hinweistext gelöscht')->send();
                    }),
            ])
            ->toolbarActions([
                BulkAction::make('hinweiseLoeschen')->label('Hinweistexte löschen')->icon(Heroicon::OutlinedTrash)->color('danger')
                    ->requiresConfirmation()->modalHeading('Hinweistexte löschen')->deselectRecordsAfterCompletion()
                    ->action(function (Collection $records): void {
                        $records->each(fn (Anmeldung $a) => $a->update(['hinweistext' => null]));
                        Notification::make()->success()->title($records->count().' Hinweistext(e) gelöscht')->send();
                    }),
            ])
            ->paginated([25, 50, 100]);
    }

    private function papierkorbtabelle(Table $table): Table
    {
        return $table
            ->query(Person::query()->withTrashed()->where('anonymisiert', false)
                ->where(fn (Builder $q) => $q->whereNotNull('geloescht_am')->orWhereNotNull('daten_reduziert_am')))
            ->defaultSort('geloescht_am')
            ->emptyStateHeading('Keine gelöschten Personen')
            ->columns([
                self::namensspalte(),
                TextColumn::make('geloescht_am')->label('Gelöscht am')->date('d.m.Y')->placeholder('–')->sortable(),
                TextColumn::make('stand')->label('Stand')->badge()
                    ->state(fn (Person $record): string => match (true) {
                        $record->daten_reduziert_am !== null => 'Daten reduziert',
                        default => 'im Papierkorb',
                    })
                    ->color(fn (string $state): string => $state === 'Daten reduziert' ? 'warning' : 'gray'),
                TextColumn::make('naechster_schritt')->label('Nächster Schritt')
                    ->state(fn (Person $record): string => self::naechsterSchritt($record)),
            ])
            ->paginated([25, 50, 100]);
    }

    private static function naechsterSchritt(Person $person): string
    {
        $bis = Loeschung::aufbewahrungBis($person);
        if ($person->daten_reduziert_am !== null) {
            return 'Anonymisieren nach dem '.$bis?->format('d.m.Y');
        }
        $ab = $person->geloescht_am?->copy()->addDays(Loeschung::PAPIERKORB_TAGE)->format('d.m.Y');

        return match (true) {
            $bis === null && ! Loeschung::fuerStatistik($person) => 'Endgültig löschen am '.$ab,
            $bis === null => 'Anonymisieren am '.$ab,
            $bis->isPast() => 'Anonymisieren am '.$ab,
            default => 'Daten reduzieren am '.$ab.', anonymisieren nach dem '.$bis->format('d.m.Y'),
        };
    }

    private static function namensspalte(): TextColumn
    {
        return TextColumn::make('nachname')->label('Name')->sortable()->searchable(['nachname', 'vorname'])
            ->formatStateUsing(fn (Person $record): string => $record->name())
            ->description(fn (Person $record): ?string => $record->geburtsdatum?->format('d.m.Y'))
            ->url(fn (Person $record): ?string => $record->trashed() ? null : PersonResource::getUrl('edit', ['record' => $record]));
    }

    /**
     * Anonymisieren einer Person (auf der Seite und bei der Person). Ohne Daten für die Statistik
     * wird die Person stattdessen endgültig gelöscht.
     */
    public static function anonymisierenAktion(string $name = 'anonymisieren'): Action
    {
        $loeschen = fn (Person $record): bool => ! Loeschung::fuerStatistik($record);

        return Action::make($name)
            ->label(fn (?Person $record): string => $record !== null && $loeschen($record) ? 'Endgültig löschen' : 'Anonymisieren')
            ->icon(fn (?Person $record): Heroicon => $record !== null && $loeschen($record) ? Heroicon::OutlinedTrash : Heroicon::OutlinedEyeSlash)
            ->color('danger')
            ->visible(fn (): bool => (bool) auth()->user()?->darf('datenschutz'))
            ->hidden(fn (?Person $record): bool => $record === null || $record->anonymisiert)
            ->requiresConfirmation()
            ->modalHeading(fn (Person $record): string => $record->name().($loeschen($record) ? ' endgültig löschen' : ' anonymisieren'))
            ->modalDescription(fn (Person $record): string => match (true) {
                $loeschen($record) => 'Die Person hat keine Anmeldungen, keine Gemeindemitarbeit und keine Buchungen. Für eine Statistik bliebe nach dem '
                    .'Anonymisieren nichts übrig; deshalb wird sie mit allen Daten endgültig gelöscht, ebenso die Einträge im Änderungsprotokoll. '
                    .'Das lässt sich nicht rückgängig machen.',
                Loeschung::inAufbewahrung($record) => 'Die Person hat Buchungen oder Zuwendungsbestätigungen, die bis '
                    .Loeschung::aufbewahrungBis($record)?->format('d.m.Y').' aufbewahrt werden müssen. Bis dahin werden nur die übrigen Daten '
                    .'gelöscht: E-Mail-Adressen, Rufnummern, Zuordnungen, Beziehungen, Führungszeugnisse, Qualifikationen, Krankheiten und '
                    .'Hinweistexte. Name, Adressen und Konten bleiben. Das lässt sich nicht rückgängig machen.',
                default => 'Name, Kontaktdaten, Beziehungen, Führungszeugnisse, Qualifikationen, Krankheiten und Hinweistexte werden gelöscht, '
                    .'ebenso die Einträge im Änderungsprotokoll. Anmeldungen, Gemeindemitarbeit und Buchungen bleiben ohne Namen für Statistik '
                    .'und Buchhaltung. Das lässt sich nicht rückgängig machen.',
            })
            ->modalSubmitActionLabel(fn (Person $record): string => match (true) {
                $loeschen($record) => 'Endgültig löschen',
                Loeschung::inAufbewahrung($record) => 'Daten endgültig löschen',
                default => 'Endgültig anonymisieren',
            })
            ->action(function (Person $record): void {
                $art = self::anonymisierenOderLoeschen($record);
                Notification::make()->success()->title(match ($art) {
                    'anonymisiert' => 'Anonymisiert',
                    'geloescht' => 'Endgültig gelöscht',
                    default => 'Nicht steuerrelevante Daten gelöscht',
                })->send();
            });
    }

    /** @return 'anonymisiert'|'reduziert'|'geloescht' */
    public static function anonymisierenOderLoeschen(Person $person): string
    {
        if (! Loeschung::fuerStatistik($person)) {
            Loeschung::endgueltigLoeschen($person);

            return 'geloescht';
        }
        if (Loeschung::inAufbewahrung($person)) {
            Loeschung::reduzieren($person);

            return 'reduziert';
        }
        Loeschung::anonymisieren($person);

        return 'anonymisiert';
    }

    /** @param  Collection<int, Person>  $personen */
    public static function pdfAntwort(Collection $personen, string $schluessel): StreamedResponse
    {
        $inhalt = Personenbrief::pdf($personen, $schluessel, self::benutzer());

        return response()->streamDownload(fn () => print ($inhalt), Personenbrief::dateiname($personen, $schluessel), ['Content-Type' => 'application/pdf']);
    }

    private static function benutzer(): Benutzer
    {
        $benutzer = auth()->user();
        abort_unless($benutzer instanceof Benutzer, 403);

        return $benutzer;
    }
}
