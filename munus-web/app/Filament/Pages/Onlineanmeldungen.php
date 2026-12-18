<?php

namespace App\Filament\Pages;

use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Models\Benutzer;
use App\Models\Onlineanmeldung;
use App\Online\Abholen;
use App\Online\AutomatischesAbholen;
use App\Online\OnlineFehler;
use App\Online\Uebernehmen;
use App\Online\Verbindung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Support\Collection;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Eingangskorb der Onlineanmeldungen (Stufe A3, Recht „anmeldungen.uebernehmen“): abholen,
 * einzeln prüfen und übernehmen, eindeutige gesammelt übernehmen oder verwerfen.
 */
class Onlineanmeldungen extends Page implements HasTable
{
    use InteractsWithTable;

    protected static ?string $title = 'Onlineanmeldungen';

    protected static ?string $slug = 'onlineanmeldungen';

    protected static string|UnitEnum|null $navigationGroup = 'Freizeiten';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedInboxArrowDown;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('anmeldungen.uebernehmen');
    }

    public static function getNavigationBadge(): ?string
    {
        $anzahl = Onlineanmeldung::query()->count();

        return $anzahl > 0 ? (string) $anzahl : null;
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Text::make('Abgeholte Anmeldungen liegen hier, bis sie übernommen oder verworfen sind; in der Onlinekomponente werden sie beim Abholen gelöscht. '
                .'„Prüfen und übernehmen“ zeigt die Prüfschritte wie im Importmenü: Eindeutiges erledigt Munus selbst, bei mehreren oder ähnlichen Treffern entscheidet man selbst.'),
            Text::make(fn (): HtmlString => new HtmlString(self::abholstand()))->visible(fn (): bool => Verbindung::eingerichtet()),
            EmbeddedTable::make(),
        ]);
    }

    /** Wann zuletzt abgeholt wurde, wie es weitergeht und ob der letzte Versuch scheiterte */
    public static function abholstand(): string
    {
        $erfolg = AutomatischesAbholen::letzterErfolg();
        $versuch = AutomatischesAbholen::letzterVersuch();
        $intervall = AutomatischesAbholen::intervall();
        $teile = [$erfolg === null ? 'Noch nicht abgeholt.'
            : 'Zuletzt abgeholt: '.$erfolg->angelegt_am->format('d.m.Y, H:i').' Uhr ('.($erfolg->meldung === 'Automatisch' ? 'automatisch' : 'von Hand').').'];
        $teile[] = $intervall === 0 ? 'Automatisches Abholen ist ausgeschaltet (Einstellungen).'
            : 'Automatisch '.mb_strtolower(AutomatischesAbholen::INTERVALLE[$intervall]).' (Einstellungen).';
        $html = e(implode(' ', $teile));
        if ($versuch !== null && ! $versuch->erfolgreich) {
            $html .= '<br><span class="munus-abholfehler">Letzter Versuch am '.e($versuch->angelegt_am->format('d.m.Y, H:i')).' Uhr fehlgeschlagen: '.e((string) $versuch->meldung).'</span>';
        }

        return $html;
    }

    /** @return list<Action> */
    protected function getHeaderActions(): array
    {
        return [
            Action::make('abholen')->label('Anmeldungen abholen')->icon(Heroicon::OutlinedArrowDownTray)
                ->visible(fn (): bool => Verbindung::eingerichtet())
                ->action(function (): void {
                    try {
                        $e = app(Abholen::class)->alles();
                        $text = array_filter([
                            $e['rueckmeldungen'] > 0 ? $e['rueckmeldungen'].' Bestätigungslink(s) angeklickt und an den Anmeldungen vermerkt.' : null,
                            ($e['listen']['versendet'] ?? 0) > 0 ? $e['listen']['versendet'].' angeforderte Liste(n) an die Freizeitleiter gesendet.' : null,
                            $e['abos']['anzahl'] > 0 ? $e['abos']['anzahl'].' Auswahl(en) von Newsletterabos übernommen.' : null,
                            $e['sperren']['anzahl'] > 0 ? $e['sperren']['anzahl'].' Newslettersperre(n) eingetragen.' : null,
                            $e['sperren']['unbekannt'] > 0 ? $e['sperren']['unbekannt'].' Newslettersperre(n) für unbekannte Adressen (der Absender wurde benachrichtigt).' : null,
                            $e['mitarbeiter']['anzahl'] > 0 ? $e['mitarbeiter']['anzahl'].' Rückmeldung(en) von Gemeindemitarbeitern abgeholt'
                                .($e['mitarbeiter']['geaendert'] > 0 ? ', davon '.$e['mitarbeiter']['geaendert'].' mit Änderungen zum Prüfen unter „Mitarbeiterrückmeldungen“.' : '.') : null,
                        ]);
                        Notification::make()->success()
                            ->title($e['anmeldungen'] === 0 ? 'Keine neuen Anmeldungen' : $e['anmeldungen'].' neue Anmeldung(en) abgeholt')
                            ->body($text === [] ? null : implode(' ', $text))
                            ->send();
                        $mehrfach = array_values(array_unique([...$e['abos']['hinweise'], ...$e['sperren']['hinweise']]));
                        if ($mehrfach !== []) {
                            Notification::make()->warning()->persistent()->title('Mailadressen mehrfach gespeichert')
                                ->body(implode("\n", $mehrfach))->send();
                        }
                        if (($e['listen']['probleme'] ?? []) !== []) {
                            Notification::make()->warning()->persistent()->title('Nicht alle angeforderten Listen wurden gesendet')
                                ->body(implode("\n", $e['listen']['probleme']))->send();
                        }
                    } catch (OnlineFehler $f) {
                        Notification::make()->danger()->persistent()->title('Abholen fehlgeschlagen')->body($f->getMessage())->send();
                    }
                    $this->resetTable();
                }),
            Action::make('eindeutige')->label('Eindeutige übernehmen')->icon(Heroicon::OutlinedCheckBadge)->color('gray')
                ->visible(fn (): bool => Onlineanmeldung::query()->exists())
                ->modalHeading('Eindeutige Anmeldungen übernehmen')
                ->modalDescription(fn (): string => 'Übernommen werden alle Anmeldungen, bei denen jeder Prüfschritt ohne Entscheidung durchläuft (Person, Adresse, Mailadresse, Rufnummern) und keine Warnung besteht (z. B. Alter, Freizeitsperre). '
                    .'Zurzeit sind das '.$this->eindeutige()->count().'.')
                ->schema([self::bestaetigungsfeld()])
                ->fillForm(['bestaetigung' => true])
                ->modalSubmitActionLabel('Übernehmen')
                ->action(function (array $data): void {
                    $anzahl = 0;
                    $fehler = [];
                    foreach ($this->eindeutige() as $eingang) {
                        try {
                            $this->uebernehmenUndBestaetigen($eingang, $eingang->vorgeschlagenePerson()?->id, (bool) $data['bestaetigung'], false);
                            $anzahl++;
                        } catch (ValidationException $v) {
                            $fehler[] = $eingang->name().': '.collect($v->errors())->flatten()->first();
                        }
                    }
                    Notification::make()->title($anzahl.' Anmeldung(en) übernommen')->body($fehler === [] ? null : implode("\n", $fehler))
                        ->status($fehler === [] ? 'success' : 'warning')->persistent($fehler !== [])->send();
                    $this->resetTable();
                }),
        ];
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(Onlineanmeldung::query()->with('freizeit'))
            ->defaultSort('id')
            ->emptyStateHeading('Keine Onlineanmeldungen')
            ->emptyStateDescription(Verbindung::eingerichtet() ? 'Mit „Anmeldungen abholen“ holt Munus neue Anmeldungen aus der Onlinekomponente.'
                : 'Die Onlinekomponente ist nicht eingerichtet.')
            ->columns([
                TextColumn::make('angemeldet_am')->label('Angemeldet')->dateTime('d.m.Y H:i')->sortable(),
                TextColumn::make('freizeit_id')->label('Freizeit')
                    ->formatStateUsing(fn (Onlineanmeldung $record): string => $record->freizeit?->bezeichnung() ?? '–')
                    ->placeholder('unbekannt')
                    ->url(fn (Onlineanmeldung $record): ?string => $record->freizeit ? FreizeitResource::getUrl('edit', ['record' => $record->freizeit]) : null),
                TextColumn::make('nachname')->label('Name')->sortable()->searchable(['nachname', 'vorname'])
                    ->formatStateUsing(fn (Onlineanmeldung $record): string => $record->nachname.', '.$record->vorname)
                    ->description(fn (Onlineanmeldung $record): ?string => $record->geburtsdatum?->format('d.m.Y')),
                TextColumn::make('status')->label('Als')->badge()->color('gray')
                    ->formatStateUsing(fn (Onlineanmeldung $record): string => $record->gruppenleiter ? 'Gruppenleiter'
                        : ($record->istMitarbeiter() ? 'Mitarbeiter' : 'Teilnehmer')),
                TextColumn::make('vorschlag')->label('Person')->badge()
                    ->state(fn (Onlineanmeldung $record): string => $record->vorschlag())
                    ->formatStateUsing(fn (string $state): string => Onlineanmeldung::VORSCHLAEGE[$state][0])
                    ->color(fn (string $state): string => Onlineanmeldung::VORSCHLAEGE[$state][1]),
                TextColumn::make('hinweise')->label('Hinweise')->wrap()
                    ->state(fn (Onlineanmeldung $record): string => collect($record->hinweise($record->vorgeschlagenePerson()))
                        ->map(fn (array $h): string => ($h[1] === 'warnung' ? '⚠ ' : '').$h[0])->implode("\n"))
                    ->formatStateUsing(fn (string $state): HtmlString => new HtmlString(nl2br(e($state))))
                    ->placeholder('–'),
            ])
            ->recordUrl(fn (Onlineanmeldung $record): string => OnlineanmeldungPruefen::getUrl(['eingang' => $record->id]))
            ->recordActions([
                Action::make('uebernehmen')->label('Prüfen und übernehmen')->icon(Heroicon::OutlinedCheck)->button()
                    ->url(fn (Onlineanmeldung $record): string => OnlineanmeldungPruefen::getUrl(['eingang' => $record->id])),
                Action::make('verwerfen')->label('Verwerfen')->icon(Heroicon::OutlinedTrash)->color('danger')->iconButton()
                    ->requiresConfirmation()->modalHeading('Onlineanmeldung verwerfen')
                    ->modalDescription(fn (Onlineanmeldung $record): string => 'Die Anmeldung von '.$record->name().' wird gelöscht und nicht übernommen (z. B. bei einer Testanmeldung oder doppelten Anmeldung).')
                    ->modalSubmitActionLabel('Verwerfen')
                    ->action(function (Onlineanmeldung $record): void {
                        Uebernehmen::verwerfen($record);
                        Notification::make()->success()->title('Verworfen')->send();
                        $this->resetTable();
                    }),
            ])
            ->paginated([25, 50, 100]);
    }

    private static function bestaetigungsfeld(): Toggle
    {
        return Toggle::make('bestaetigung')->label('Bestätigung per Mail senden')
            ->helperText('Passend zur Anmeldung: Anmeldebestätigung, Warteliste oder Bestätigung für Mitarbeiter, mit Vermerk an der Anmeldung.');
    }

    /** @return Collection<int, Onlineanmeldung> */
    private function eindeutige(): Collection
    {
        return Onlineanmeldung::query()->with('freizeit')->orderBy('id')->get()->filter(fn (Onlineanmeldung $e): bool => $e->eindeutig())->values();
    }

    private function uebernehmenUndBestaetigen(Onlineanmeldung $eingang, ?int $personId, bool $bestaetigen, bool $melden): void
    {
        $uebernahme = app(Uebernehmen::class);
        try {
            $anmeldung = $uebernahme->uebernehmen($eingang, $personId);
        } catch (ValidationException $v) {
            if (! $melden) {
                throw $v;
            }
            Notification::make()->danger()->persistent()->title('Nicht übernommen')->body(collect($v->errors())->flatten()->implode("\n"))->send();

            return;
        }
        $meldungen = $uebernahme->meldungen;
        if ($bestaetigen && auth()->user() instanceof Benutzer) {
            try {
                $anmeldung->load(['person', 'freizeit']);
                Versand::mailAnlegen(collect([$anmeldung]), Schreiben::vorschlag($anmeldung), auth()->user(), true);
                $meldungen[] = Schreiben::bezeichnung(Schreiben::vorschlag($anmeldung)).' per Mail verschickt.';
            } catch (ValidationException $v) {
                $meldungen[] = 'Keine Mail verschickt: '.collect($v->errors())->flatten()->first();
            }
        }
        if ($melden) {
            Notification::make()->success()->title('Übernommen: '.$anmeldung->person->name())
                ->body($meldungen === [] ? null : implode("\n", $meldungen))->persistent($meldungen !== [])
                ->actions([Action::make('oeffnen')->label('Zur Freizeit')->url(FreizeitResource::getUrl('edit', ['record' => $anmeldung->freizeit_id]))])
                ->send();
        }
    }
}
