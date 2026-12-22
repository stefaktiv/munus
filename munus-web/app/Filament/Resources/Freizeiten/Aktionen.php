<?php

namespace App\Filament\Resources\Freizeiten;

use App\Filament\Versand\Sofortversand;
use App\Freizeiten\Freizeitaktionen;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\Umsatz;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Forms\Components\MarkdownEditor;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Forms\Components\ToggleButtons;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\EditRecord;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Validation\ValidationException;

/**
 * Menü „Aktionen“ der Freizeit (Munus 1: Absage, Absage zurücknehmen, Preise ändern,
 * Teilnehmergebühren ausbuchen und Datenübernahme aus einer anderen Freizeit).
 *
 * Nach jeder Aktion wird die Seite neu geladen, damit Teilnehmerliste und Belegung stimmen;
 * nicht gespeicherte Änderungen im Formular gehen dabei verloren. Ist ein Hinweis per Mail
 * gewünscht, geht es stattdessen zum Versandprotokoll, wo die Mail vor dem Senden geprüft wird.
 */
class Aktionen
{
    public static function gruppe(): ActionGroup
    {
        return ActionGroup::make([
            self::absagen(), self::absageZuruecknehmen(), self::preisAendern(), self::ausbuchen(), self::uebernehmen(),
        ])->label('Aktionen')->icon(Heroicon::OutlinedBolt)->color('gray')->button()
            ->visible(fn (EditRecord $livewire): bool => ! $livewire->getRecord()->trashed() && (bool) auth()->user()?->can('update', $livewire->getRecord()));
    }

    public static function absagen(): Action
    {
        return Action::make('freizeitAbsagen')->label('Freizeit absagen')->icon(Heroicon::OutlinedXCircle)->color('danger')
            ->visible(fn (Freizeit $record): bool => $record->status !== Freizeit::STATUS_ABGESAGT)
            ->modalHeading('Freizeit absagen')->modalSubmitActionLabel('Absagen')->modalWidth('3xl')
            ->modalDescription(fn (Freizeit $record): string => 'Der Status der Freizeit wird auf „abgesagt“ gesetzt. '
                .'Derzeit sind '.$record->anmeldungen()->gueltig()->count().' Anmeldungen weder abgesagt noch storniert.')
            ->fillForm(fn (Freizeit $record): array => ['anmeldungen' => true, 'mail' => false,
                'betreff' => 'Absage: '.$record->bezeichnung(), 'text' => Freizeitaktionen::absagetext($record)])
            ->schema([
                Toggle::make('anmeldungen')->label('Alle Anmeldungen absagen')->live()
                    ->helperText('Teilnehmer, Warteliste und Mitarbeiter. Gebühren und Rabatte werden ohne Stornokosten zurückgenommen; '
                        .'schon gezahlte Beträge stehen danach als Guthaben zur Rückzahlung.'),
                TextInput::make('grund')->label('Grund')->maxLength(200)->visible(fn (Get $get): bool => (bool) $get('anmeldungen'))
                    ->helperText('Wird bei jeder Anmeldung nach „'.Freizeitaktionen::ABSAGEGRUND.': “ eingetragen.'),
                ...self::mailfelder(fn (Get $get): bool => (bool) $get('anmeldungen')),
            ])
            ->action(function (Freizeit $record, array $data, EditRecord $livewire, Action $action) {
                $betroffen = Freizeitaktionen::absagen($record, (bool) $data['anmeldungen'], $data['grund'] ?? null);
                Notification::make()->success()->title('Die Freizeit ist abgesagt')
                    ->body($data['anmeldungen'] ? $betroffen->count().' Anmeldungen abgesagt.' : null)->send();

                return self::abschliessen($record, $betroffen, $data, 'Absage', $livewire, $action);
            });
    }

    public static function absageZuruecknehmen(): Action
    {
        return Action::make('absageZuruecknehmen')->label('Absage zurücknehmen')->icon(Heroicon::OutlinedArrowPath)
            ->visible(fn (Freizeit $record): bool => $record->status === Freizeit::STATUS_ABGESAGT)
            ->modalHeading('Absage der Freizeit zurücknehmen')->modalSubmitActionLabel('Zurücknehmen')->modalWidth('3xl')
            ->modalDescription(fn (Freizeit $record): string => Freizeitaktionen::mitAbgesagt($record)->count()
                .' Anmeldungen wurden mit der Freizeit abgesagt. Einzeln abgesagte oder stornierte Anmeldungen bleiben, wie sie sind.')
            ->fillForm(fn (Freizeit $record): array => ['status' => Freizeitaktionen::STATUS_NORMAL, 'anmeldungen' => true, 'mail' => false,
                'betreff' => 'Die Freizeit findet doch statt: '.$record->bezeichnung(),
                'text' => "{Anrede},\n\ngute Nachricht: Die Freizeit „{Freizeit}“ findet doch statt. Deine Anmeldung gilt wieder; "
                    .'die Gebühren haben wir neu in deinem Teilnehmerkonto gebucht.'])
            ->schema([
                Select::make('status')->label('Neuer Status')->required()->native(false)
                    ->options(fn (): array => array_diff_key(Katalogwert::auswahl(Freizeit::KATALOG_STATUS), [Freizeit::STATUS_ABGESAGT => true])),
                Toggle::make('anmeldungen')->label('Mit der Freizeit abgesagte Anmeldungen wieder aktivieren')->live()
                    ->helperText('Gebühren, Rabatte und Aufpreise werden neu gebucht.'),
                ...self::mailfelder(fn (Get $get): bool => (bool) $get('anmeldungen')),
            ])
            ->action(function (Freizeit $record, array $data, EditRecord $livewire, Action $action) {
                try {
                    $betroffen = Freizeitaktionen::absageZuruecknehmen($record, (int) $data['status'], (bool) $data['anmeldungen']);
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return null;
                }
                Notification::make()->success()->title('Die Absage ist zurückgenommen')
                    ->body($data['anmeldungen'] ? $betroffen->count().' Anmeldungen wieder aktiv.' : null)->send();

                return self::abschliessen($record, $betroffen, $data, 'Absage zurückgenommen', $livewire, $action);
            });
    }

    public static function preisAendern(): Action
    {
        return Action::make('preisAendern')->label('Preis ändern')->icon(Heroicon::OutlinedCurrencyEuro)
            ->modalHeading('Preis nachträglich ändern')->modalSubmitActionLabel('Ändern')->modalWidth('3xl')
            ->fillForm(fn (Freizeit $record): array => ['art' => 'teilnehmer', 'neu' => $record->preis, 'nachtragen' => 'ja', 'mail' => false])
            ->schema(fn (Freizeit $record): array => [
                ToggleButtons::make('art')->label('Welcher Preis?')->inline()->required()->live()
                    ->options(['teilnehmer' => 'Teilnehmergebühren', 'mitarbeiter' => 'Mitarbeiterpreis'])
                    ->afterStateUpdated(function (?string $state, callable $set) use ($record): void {
                        $neu = $state === 'mitarbeiter' ? $record->mitarbeiterpreis : $record->preis;
                        $set('neu', $neu);
                        $set('betreff', ($state === 'mitarbeiter' ? 'Neuer Mitarbeiterpreis: ' : 'Neuer Preis: ').$record->bezeichnung());
                        $set('text', Freizeitaktionen::preistext($record, (string) $state, (float) $neu));
                    }),
                TextEntry::make('bisher')->label('Bisher')
                    ->state(fn (Get $get): string => Buchung::euro($get('art') === 'mitarbeiter' ? $record->mitarbeiterpreis : $record->preis)),
                TextInput::make('neu')->label('Neuer Preis')->numeric()->minValue(0)->required()->suffix('€')->live(onBlur: true)
                    ->afterStateUpdated(fn (Get $get, callable $set, $state) => $set('text', Freizeitaktionen::preistext($record, (string) $get('art'), (float) $state))),
                ToggleButtons::make('nachtragen')->label('Bestehende Anmeldungen')->inline()->required()->live()
                    ->options(['ja' => 'Unterschied nachbuchen', 'nein' => 'Nur für neue Anmeldungen'])
                    ->helperText(fn (Get $get): string => 'Betrifft '.self::anzahlAnmeldungen($record, (string) $get('art'))
                        .' Anmeldungen, die weder abgesagt noch storniert sind (auch auf der Warteliste). Nachgebucht wird der Unterschied '
                        .'zwischen dem neuen Preis und den schon gebuchten Gebühren; bisherige Buchungen bleiben unverändert.'),
                ...self::mailfelder(fn (Get $get): bool => $get('nachtragen') === 'ja', 'Hinweis per Mail an die Betroffenen'),
            ])
            ->action(function (Freizeit $record, array $data, EditRecord $livewire, Action $action) {
                try {
                    $betroffen = Freizeitaktionen::preisAendern($record, (string) $data['art'], (float) $data['neu'], $data['nachtragen'] === 'ja');
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return null;
                }
                Notification::make()->success()->title('Preis geändert')
                    ->body($data['nachtragen'] === 'ja' ? 'Bei '.$betroffen->count().' Anmeldungen nachgebucht.' : 'Gilt für neue Anmeldungen.')->send();

                return self::abschliessen($record, $betroffen, $data, 'Preisänderung', $livewire, $action);
            });
    }

    public static function ausbuchen(): Action
    {
        return Action::make('ausbuchen')->label('Offene Beträge ausbuchen')->icon(Heroicon::OutlinedBanknotes)
            ->visible(fn (): bool => (bool) auth()->user()?->can('create', Buchung::class))
            ->modalHeading('Offene Beträge ausbuchen')->modalSubmitActionLabel('Ausbuchen')->modalWidth('2xl')
            ->modalDescription(function (Freizeit $record): string {
                $offen = Freizeitaktionen::offeneBetraege($record);

                return $offen['anzahl'] === 0 ? 'Bei dieser Freizeit ist nichts mehr offen.'
                    : $offen['anzahl'].' Anmeldungen haben zusammen '.Buchung::euro($offen['summe']).' offen. Guthaben bleiben unberührt.';
            })
            ->fillForm(['wie' => 'geldeingang'])
            ->schema([
                ToggleButtons::make('wie')->label('Ausbuchen als')->required()->live()
                    ->options(['geldeingang' => 'Geldeingang (z. B. Sammelüberweisung oder bar bezahlt)', 'erlass' => 'Erlass (Rabatt)']),
                Select::make('umsatz_id')->label('Auf Umsatz (wahlweise)')->native(false)->searchable()
                    ->visible(fn (Get $get): bool => $get('wie') === 'geldeingang')
                    ->options(fn (): array => self::offeneUmsaetze())
                    ->helperText('Die Summe darf den Restbetrag des Umsatzes nicht übersteigen.'),
            ])
            ->action(function (Freizeit $record, array $data, EditRecord $livewire, Action $action) {
                try {
                    $ergebnis = Freizeitaktionen::ausbuchen($record, (string) $data['wie'], ($data['umsatz_id'] ?? null) ? (int) $data['umsatz_id'] : null);
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title('Nichts ausgebucht')->body(implode(' ', $fehler->validator->errors()->all()))->persistent()->send();
                    $action->halt();

                    return null;
                }
                Notification::make()->success()->title($ergebnis['anzahl'].' offene Beträge ausgebucht')->body('Zusammen '.Buchung::euro($ergebnis['summe']).'.')->send();

                return $livewire->redirect(FreizeitResource::getUrl('edit', ['record' => $record]));
            });
    }

    public static function uebernehmen(): Action
    {
        return Action::make('uebernehmen')->label('Aus anderer Freizeit übernehmen')->icon(Heroicon::OutlinedArrowDownOnSquareStack)
            ->modalHeading('Personen aus einer anderen Freizeit übernehmen')->modalSubmitActionLabel('Übernehmen')->modalWidth('2xl')
            ->modalDescription('Übernommen werden Anmeldungen, die weder abgesagt noch storniert sind. Wer schon angemeldet ist, wird übersprungen. '
                .'Gebühren werden wie bei jeder neuen Anmeldung gebucht; ist kein Platz frei, kommen Teilnehmer auf die Warteliste.')
            ->fillForm(['von' => 'teilnehmer', 'als' => 'teilnehmer'])
            ->schema(fn (Freizeit $record): array => [
                Select::make('quelle')->label('Aus der Freizeit')->required()->native(false)->searchable()->live()
                    ->options(fn (): array => Freizeit::query()->whereKeyNot($record->id)->orderByDesc('beginn')->limit(300)->get()
                        ->mapWithKeys(fn (Freizeit $f): array => [$f->id => $f->bezeichnung().($f->zeitraum() ? ' ('.$f->zeitraum().')' : '')])->all()),
                ToggleButtons::make('von')->label('Die')->inline()->required()->live()->options(Freizeitaktionen::ARTEN),
                ToggleButtons::make('als')->label('übernehmen als')->inline()->required()->options(Freizeitaktionen::ARTEN),
                TextEntry::make('vorschau')->label('Vorschau')
                    ->state(function (Get $get) use ($record): string {
                        $quelle = Freizeit::query()->find($get('quelle'));
                        if ($quelle === null) {
                            return 'Bitte eine Freizeit wählen.';
                        }
                        $kandidaten = Freizeitaktionen::uebernahmeKandidaten($quelle, $record, (string) $get('von'));
                        if ($kandidaten->isEmpty()) {
                            return 'Niemand zu übernehmen.';
                        }
                        $namen = $kandidaten->take(15)->map(fn (Anmeldung $a): string => $a->person->name())->implode(', ');

                        return $kandidaten->count().' Personen: '.$namen.($kandidaten->count() > 15 ? ' …' : '');
                    }),
            ])
            ->action(function (Freizeit $record, array $data, EditRecord $livewire, Action $action) {
                $quelle = Freizeit::query()->findOrFail((int) $data['quelle']);
                try {
                    $ergebnis = Freizeitaktionen::uebernehmen($quelle, $record, (string) $data['von'], (string) $data['als']);
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return null;
                }
                Notification::make()->success()->title($ergebnis['uebernommen'].' Personen übernommen')
                    ->body($ergebnis['warteliste'] > 0 ? $ergebnis['warteliste'].' davon stehen auf der Warteliste.' : null)->send();

                return $livewire->redirect(FreizeitResource::getUrl('edit', ['record' => $record]));
            });
    }

    // ------------------------------------------------------------ Hilfen

    /** Felder für den Hinweis per Mail. @return list<mixed> */
    private static function mailfelder(Closure $moeglich, string $beschriftung = 'Anschließend eine Mail an die Betroffenen vorbereiten'): array
    {
        return [
            Toggle::make('mail')->label($beschriftung)->live()->visible($moeglich)
                ->helperText('Die Mail wird angelegt und vor dem Senden noch einmal angezeigt.'),
            TextInput::make('betreff')->label('Betreff')->maxLength(200)
                ->visible(fn (Get $get): bool => $moeglich($get) && (bool) $get('mail'))->required(fn (Get $get): bool => (bool) $get('mail')),
            MarkdownEditor::make('text')->label('Text')
                ->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList'], ['undo', 'redo']])
                ->visible(fn (Get $get): bool => $moeglich($get) && (bool) $get('mail'))->required(fn (Get $get): bool => (bool) $get('mail'))
                ->helperText('{Anrede} und {Freizeit} werden je Empfänger ersetzt. Die Signatur aus Ihrem Profil wird angehängt.'),
        ];
    }

    /**
     * Nach der Aktion: Mail anlegen und senden (bei vielen Empfängern über die Fortschrittsanzeige), dann die Seite neu laden.
     *
     * @param  Collection<int, Anmeldung>  $betroffen
     * @param  array<string, mixed>  $data
     */
    private static function abschliessen(Freizeit $record, Collection $betroffen, array $data, string $anlass, EditRecord $livewire, Action $action): mixed
    {
        if (($data['mail'] ?? false) && $betroffen->isNotEmpty()) {
            try {
                [$versand, $ohne] = Freizeitaktionen::hinweisAnlegen($record, $betroffen, (string) $data['betreff'], (string) $data['text'], $anlass, auth()->user());
            } catch (ValidationException $fehler) {
                Notification::make()->warning()->title('Keine Mail angelegt')->body(implode(' ', $fehler->validator->errors()->all()))->persistent()->send();

                return $livewire->redirect(FreizeitResource::getUrl('edit', ['record' => $record]));
            }
            if ($ohne !== []) {
                Notification::make()->warning()->title('Ohne E-Mail-Adresse, bitte anders benachrichtigen')->body(implode(', ', $ohne))->persistent()->send();
            }

            return Sofortversand::abschliessen($versand) ?? $livewire->redirect(FreizeitResource::getUrl('edit', ['record' => $record]));
        }

        return $livewire->redirect(FreizeitResource::getUrl('edit', ['record' => $record]));
    }

    private static function anzahlAnmeldungen(Freizeit $freizeit, string $art): int
    {
        return $freizeit->anmeldungen()->gueltig()->when($art === 'mitarbeiter', fn ($q) => $q->mitarbeiter(), fn ($q) => $q->teilnehmer())->count();
    }

    /** Eingänge, die noch nicht vollständig verbucht sind. @return array<int, string> */
    private static function offeneUmsaetze(): array
    {
        return Umsatz::query()->where('betrag', '>', 0)->where('anfangsbestand', false)->orderByDesc('buchungstag')->limit(300)->get()
            ->filter(fn (Umsatz $u): bool => $u->restbetrag() > 0)
            ->mapWithKeys(fn (Umsatz $u): array => [$u->id => $u->bezeichnung().' (offen '.Buchung::euro($u->restbetrag()).')'])->all();
    }
}
