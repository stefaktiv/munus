<?php

namespace App\Filament\Pages;

use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Katalogwert;
use App\Models\Onlineanmeldung;
use App\Models\Person;
use App\Online\Uebernahmepruefung;
use App\Online\Uebernehmen;
use Filament\Actions\Action;
use Filament\Forms\Components\Checkbox;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Group;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Enums\Width;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use Livewire\Attributes\Url;

/**
 * Übernahme einer Onlineanmeldung (Munus 1: Importmenü). Oben die Angaben der Anmeldung, die sich
 * vor der Übernahme korrigieren lassen, darunter die Prüfschritte. Eindeutige Schritte laufen
 * still durch und zeigen nur ihr Ergebnis; nur bei mehreren oder ähnlichen Treffern ist eine
 * Entscheidung nötig. Ändert sich eine Angabe, läuft die Prüfung neu.
 *
 * @property-read Schema $form
 */
class OnlineanmeldungPruefen extends Page
{
    protected static ?string $slug = 'onlineanmeldungen/pruefen';

    protected static bool $shouldRegisterNavigation = false;

    protected Width|string|null $maxContentWidth = Width::Full;

    /** Felder der Anmeldung, die sich korrigieren lassen */
    public const FELDER = ['vorname', 'nachname', 'geburtsdatum', 'geschlecht', 'religion', 'strasse', 'hausnummer_von', 'hausnummer_bis',
        'hausnummer_zusatz', 'adresszusatz', 'plz', 'ort', 'emailadresse',
        'telefon_landesvorwahl', 'telefon_vorwahl', 'telefon_rufnummer', 'handy_landesvorwahl', 'handy_vorwahl', 'handy_rufnummer',
        'fax_landesvorwahl', 'fax_vorwahl', 'fax_rufnummer'];

    #[Url]
    public ?int $eingang = null;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    private ?Onlineanmeldung $eintrag = null;

    public static function canAccess(): bool
    {
        return Onlineanmeldungen::canAccess();
    }

    public function getTitle(): string
    {
        return 'Anmeldung von '.$this->eintrag()->name().' übernehmen';
    }

    public function mount(): void
    {
        $e = $this->eintrag();
        $werte = [];
        foreach (self::FELDER as $feld) {
            $werte[$feld] = $feld === 'geburtsdatum' ? $e->geburtsdatum?->toDateString() : $e->getAttribute($feld);
        }
        $this->form->fill([...$werte, 'bestaetigung' => filled($e->emailadresse), 'bestaetigt' => false, 'umzug' => true]);
    }

    private function eintrag(): Onlineanmeldung
    {
        if ($this->eintrag === null) {
            $this->eintrag = Onlineanmeldung::query()->with('freizeit')->find($this->eingang);
            abort_if($this->eintrag === null, 404, 'Diese Onlineanmeldung gibt es nicht mehr (schon übernommen oder verworfen).');
        }

        return $this->eintrag;
    }

    /** Die Anmeldung mit den Korrekturen aus der Maske (nicht gespeichert) */
    public function korrigiert(): Onlineanmeldung
    {
        $e = clone $this->eintrag();
        foreach (self::FELDER as $feld) {
            $wert = $this->data[$feld] ?? null;
            $e->setAttribute($feld, is_string($wert) && trim($wert) === '' ? null : (is_string($wert) ? trim($wert) : $wert));
        }

        return $e;
    }

    public function pruefung(): Uebernahmepruefung
    {
        return new Uebernahmepruefung($this->korrigiert());
    }

    /** Die gewählte Person, null = neue Person */
    public function gewaehltePerson(): ?Person
    {
        $schritt = $this->pruefung()->person();
        $wahl = $schritt['ergebnis'] === Uebernahmepruefung::WAHL ? ($this->data['person'] ?? null) : $schritt['vorschlag'];

        return filled($wahl) && $wahl !== 'neu' ? Person::query()->find((int) $wahl) : null;
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([EmbeddedSchema::make('form')]);
    }

    public function form(Schema $schema): Schema
    {
        $live = fn (TextInput $feld): TextInput => $feld->live(onBlur: true);

        return $schema->statePath('data')->components([
            Grid::make(['default' => 1, 'xl' => 3])->schema([
                Section::make('Angaben der Anmeldung')->description('Lassen sich vor der Übernahme korrigieren; die Prüfung läuft dann neu.')
                    ->compact()->columnSpan(['default' => 1, 'xl' => 2])->columns(['default' => 1, 'sm' => 12])->schema([
                        $live(TextInput::make('vorname')->label('Vorname'))->columnSpan(['sm' => 3]),
                        $live(TextInput::make('nachname')->label('Nachname')->required())->columnSpan(['sm' => 3]),
                        DatePicker::make('geburtsdatum')->label('Geburtsdatum')->native(false)->displayFormat('d.m.Y')->live()->columnSpan(['sm' => 2]),
                        Select::make('geschlecht')->label('Geschlecht')->live()->placeholder('–')->columnSpan(['sm' => 2])
                            ->options(fn (): array => Katalogwert::auswahl(Person::KATALOG_GESCHLECHT, null)),
                        Select::make('religion')->label('Religion')->placeholder('–')->columnSpan(['sm' => 2])
                            ->options(fn (): array => Katalogwert::auswahl(Person::KATALOG_RELIGION, null)),
                        $live(TextInput::make('strasse')->label('Straße'))->columnSpan(['sm' => 4]),
                        $live(TextInput::make('hausnummer_von')->label('Nr.')->integer())->columnSpan(['sm' => 1]),
                        $live(TextInput::make('hausnummer_bis')->label('bis')->integer())->columnSpan(['sm' => 1]),
                        $live(TextInput::make('hausnummer_zusatz')->label('Buchst.')->maxLength(10))->columnSpan(['sm' => 1]),
                        $live(TextInput::make('plz')->label('PLZ'))->columnSpan(['sm' => 2]),
                        $live(TextInput::make('ort')->label('Ort'))->columnSpan(['sm' => 3]),
                        TextInput::make('adresszusatz')->label('Adresszusatz')->columnSpan(['sm' => 6]),
                        $live(TextInput::make('emailadresse')->label('Mailadresse')->email())->columnSpan(['sm' => 6]),
                        ...$this->rufnummernfelder('telefon', 'Telefon'),
                        ...$this->rufnummernfelder('handy', 'Handy'),
                        ...$this->rufnummernfelder('fax', 'Fax'),
                    ]),
                Section::make('Anmeldung')->compact()->columnSpan(1)->schema([
                    Text::make(fn (): HtmlString => new HtmlString($this->anmeldedaten())),
                ]),
            ]),
            Section::make('Prüfung')->compact()->schema(fn (): array => $this->pruefschritte()),
        ]);
    }

    /** @return list<TextInput> */
    private function rufnummernfelder(string $art, string $name): array
    {
        return [
            TextInput::make($art.'_landesvorwahl')->label($name)->live(onBlur: true)->columnSpan(['sm' => 1]),
            TextInput::make($art.'_vorwahl')->label('Vorwahl')->live(onBlur: true)->columnSpan(['sm' => 1]),
            TextInput::make($art.'_rufnummer')->label('Rufnummer')->live(onBlur: true)->columnSpan(['sm' => 2]),
        ];
    }

    /** Angaben zur Anmeldung, die nicht korrigiert werden */
    private function anmeldedaten(): string
    {
        $e = $this->eintrag();
        $zeilen = [
            'Freizeit' => $e->freizeit !== null
                ? '<a class="munus-verweis" href="'.e(FreizeitResource::getUrl('edit', ['record' => $e->freizeit])).'">'.e($e->freizeit->bezeichnung()).'</a>'
                : e('unbekannt (Nummer '.$e->online_freizeit_id.')'),
            'Als' => e($e->gruppenleiter ? 'Gruppenleiter' : Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $e->status) ?? ($e->istMitarbeiter() ? 'Mitarbeiter' : 'Teilnehmer')),
            'Angemeldet' => e($e->angemeldet_am?->format('d.m.Y, H:i').' Uhr'),
            'Gruppe' => e(filled($e->gruppe) ? $e->gruppe.($e->gruppenleiter ? ' (Gruppenleiter)' : '') : ''),
            'Optionen' => e(collect($e->optionen ?? [])->map(fn (array $o): string => $o['option'].': '.$o['ressource'])->implode('; ')),
            'Geschwisterrabatt' => $e->geschwisterrabatt ? 'beantragt – bitte prüfen und im Teilnehmerkonto eintragen' : '',
            'Aufmerksam durch' => e((string) ($e->aufmerksam !== null ? Katalogwert::klartext(Anmeldung::KATALOG_AUFMERKSAM, $e->aufmerksam) : '')),
        ];
        foreach ($e->optionsfelder ?? [] as $feld) {
            $zeilen[$feld['beschreibung']] = e($feld['wert']);
        }
        $html = '<dl class="munus-anmeldedaten">';
        foreach (array_filter($zeilen, fn (string $w): bool => $w !== '') as $name => $wert) {
            $html .= '<dt>'.e($name).'</dt><dd>'.$wert.'</dd>';
        }
        $html .= '</dl>';
        if (filled($e->hinweis)) {
            $html .= '<div class="munus-anmeldehinweis"><strong>Hinweis des Anmelders:</strong> '.e($e->hinweis).'</div>';
        }

        return $html;
    }

    /** Die Prüfschritte als Bausteine der Maske @return list<mixed> */
    private function pruefschritte(): array
    {
        $pruefung = $this->pruefung();
        $teile = [];

        // Person
        $person = $pruefung->person();
        $gewaehlt = $this->gewaehltePerson();
        $personText = $person['text'];
        if ($person['ergebnis'] === Uebernahmepruefung::ZUORDNEN && $gewaehlt !== null) {
            $personText .= ' '.$this->verweis($gewaehlt);
        }
        $teile[] = $this->schritt('Person', $this->korrigiert()->name(), $person['ergebnis'], $personText);
        if ($person['ergebnis'] === Uebernahmepruefung::WAHL) {
            $optionen = [];
            foreach ($person['treffer'] as $id => $text) {
                $optionen[$id] = $text;
            }
            $optionen['neu'] = 'Neue Person anlegen';
            $teile[] = Radio::make('person')->hiddenLabel()->options($optionen)->required()->live()
                ->default($person['vorschlag'])
                ->descriptions(collect($person['treffer'])->map(fn (string $t, string $id): HtmlString => new HtmlString($this->verweis(Person::query()->find((int) $id))))->all())
                ->validationMessages(['required' => 'Bitte die Person wählen.'])
                ->extraAttributes(['class' => 'munus-schritt-wahl']);
        }

        // Hindernisse
        foreach ($pruefung->hindernisse($gewaehlt) as $text) {
            $teile[] = Text::make(new HtmlString('<div class="munus-schritt munus-schritt-hindernis"><span class="munus-schritt-zeichen">✗</span><span>'.e($text).'</span></div>'));
        }

        // Kontaktdaten
        foreach (Uebernahmepruefung::KONTAKTE as $art => $name) {
            $schritt = $pruefung->kontakt($art, $gewaehlt);
            $teile[] = $this->schritt($name, $schritt['angabe'], $schritt['ergebnis'], $schritt['text']);
            if ($schritt['ergebnis'] === Uebernahmepruefung::WAHL) {
                $teile[] = Radio::make('k_'.$art)->hiddenLabel()->required()->live()
                    ->options([...$schritt['treffer'], 'neu' => $name.' „'.$schritt['angabe'].'“ neu anlegen'])
                    ->validationMessages(['required' => 'Bitte wählen: Treffer übernehmen oder neu anlegen.'])
                    ->extraAttributes(['class' => 'munus-schritt-wahl']);
            }
            if ($art === 'adresse') {
                $gewaehlteAdresse = match ($schritt['ergebnis']) {
                    Uebernahmepruefung::WAHL => $this->data['k_adresse'] ?? null,
                    Uebernahmepruefung::ZUORDNEN => $schritt['vorschlag'],
                    default => null,
                };
                $bisher = $schritt['ergebnis'] === Uebernahmepruefung::VORHANDEN ? collect() : $pruefung->bisherigeAdressen($gewaehlt, $gewaehlteAdresse);
                if ($bisher->isNotEmpty()) {
                    $teile[] = Toggle::make('umzug')->label('Umzug: bisherige Adresse als nicht mehr aktuell kennzeichnen')
                        ->helperText('Bisher: '.$bisher->map->bezeichnung()->implode('; ').'. Ausgeschaltet bleibt sie zusätzlich aktuell.')
                        ->extraFieldWrapperAttributes(['class' => 'munus-schritt-wahl']);
                }
            }
        }

        // Warnungen und Hinweise
        $warnungen = $pruefung->warnungen($gewaehlt);
        foreach ($warnungen as $text) {
            $teile[] = Text::make(new HtmlString('<div class="munus-schritt munus-schritt-warnung"><span class="munus-schritt-zeichen">⚠</span><span>'.e($text).'</span></div>'));
        }
        if ($warnungen !== []) {
            $teile[] = Checkbox::make('bestaetigt')->label('Geprüft – trotzdem übernehmen')->accepted()
                ->validationMessages(['accepted' => 'Bitte die Warnung bestätigen.'])
                ->extraFieldWrapperAttributes(['class' => 'munus-schritt-wahl']);
        }
        foreach ($pruefung->hinweise($gewaehlt) as $text) {
            $teile[] = Text::make(new HtmlString('<div class="munus-schritt munus-schritt-info"><span class="munus-schritt-zeichen">i</span><span>'.e($text).'</span></div>'));
        }

        $teile[] = Toggle::make('bestaetigung')->label('Bestätigung per Mail senden')
            ->visible(fn (): bool => filled($this->data['emailadresse'] ?? null))
            ->helperText('Passend zur Anmeldung: Anmeldebestätigung, Warteliste oder Bestätigung für Mitarbeiter, mit Vermerk an der Anmeldung.');

        return [Group::make($teile)->extraAttributes(['class' => 'munus-pruefschritte'])];
    }

    private function schritt(string $name, ?string $angabe, string $ergebnis, string $text): Text
    {
        [$zeichen, $klasse] = match ($ergebnis) {
            Uebernahmepruefung::ZUORDNEN, Uebernahmepruefung::VORHANDEN => ['✓', 'ok'],
            Uebernahmepruefung::NEU => ['+', 'neu'],
            Uebernahmepruefung::WAHL => ['?', 'wahl'],
            default => ['–', 'leer'],
        };

        return Text::make(new HtmlString('<div class="munus-schritt munus-schritt-'.$klasse.'"><span class="munus-schritt-zeichen">'.$zeichen.'</span>'
            .'<span class="munus-schritt-name">'.e($name).'</span><span class="munus-schritt-angabe">'.e($angabe ?? '').'</span>'
            .'<span class="munus-schritt-text">'.(str_contains($text, '<a ') ? $text : e($text)).'</span></div>'));
    }

    private function verweis(?Person $person): string
    {
        if ($person === null) {
            return '';
        }

        return '<a class="munus-verweis" target="_blank" href="'.e(PersonResource::getUrl('view', ['record' => $person])).'">Person ansehen</a>';
    }

    /** @return list<Action> */
    protected function getHeaderActions(): array
    {
        return [
            Action::make('uebernehmen')->label('Übernehmen')->icon(Heroicon::OutlinedCheck)
                ->action(fn () => $this->uebernehmen(false)),
            Action::make('uebernehmenNaechste')->label('Übernehmen und nächste')->icon(Heroicon::OutlinedForward)->color('gray')
                ->visible(fn (): bool => $this->naechste() !== null)
                ->action(fn () => $this->uebernehmen(true)),
            Action::make('verwerfen')->label('Verwerfen')->icon(Heroicon::OutlinedTrash)->color('danger')
                ->requiresConfirmation()->modalHeading('Onlineanmeldung verwerfen')
                ->modalDescription(fn (): string => 'Die Anmeldung von '.$this->eintrag()->name().' wird gelöscht und nicht übernommen (z. B. bei einer Testanmeldung oder doppelten Anmeldung).')
                ->modalSubmitActionLabel('Verwerfen')
                ->action(function () {
                    $naechste = $this->naechste();
                    Uebernehmen::verwerfen($this->eintrag());
                    Notification::make()->success()->title('Verworfen')->send();

                    return redirect($naechste !== null ? self::getUrl(['eingang' => $naechste]) : Onlineanmeldungen::getUrl());
                }),
            Action::make('zurueck')->label('Zurück zur Liste')->color('gray')->url(Onlineanmeldungen::getUrl()),
        ];
    }

    /** Nächste Anmeldung im Eingangskorb */
    private function naechste(): ?int
    {
        return Onlineanmeldung::query()->whereKeyNot($this->eingang)->where('id', '>', (int) $this->eingang)->orderBy('id')->value('id')
            ?? Onlineanmeldung::query()->whereKeyNot($this->eingang)->orderBy('id')->value('id');
    }

    public function uebernehmen(bool $weiter)
    {
        $daten = $this->form->getState();
        $eingang = $this->korrigiert();
        $person = $this->gewaehltePerson();
        $entscheidungen = ['umzug' => (bool) ($daten['umzug'] ?? false)];
        foreach (array_keys(Uebernahmepruefung::KONTAKTE) as $art) {
            $entscheidungen[$art] = $daten['k_'.$art] ?? null;
        }
        $naechste = $weiter ? $this->naechste() : null;

        $uebernahme = app(Uebernehmen::class);
        try {
            $anmeldung = $uebernahme->uebernehmen($eingang, $person?->id, $entscheidungen);
        } catch (ValidationException $v) {
            Notification::make()->danger()->persistent()->title('Nicht übernommen')->body(collect($v->errors())->flatten()->implode("\n"))->send();

            return null;
        }
        $meldungen = $uebernahme->meldungen;
        if (($daten['bestaetigung'] ?? false) && filled($eingang->emailadresse) && auth()->user() instanceof Benutzer) {
            try {
                $anmeldung->load(['person', 'freizeit']);
                Versand::mailAnlegen(collect([$anmeldung]), Schreiben::vorschlag($anmeldung), auth()->user(), true);
                $meldungen[] = Schreiben::bezeichnung(Schreiben::vorschlag($anmeldung)).' per Mail verschickt.';
            } catch (ValidationException $v) {
                $meldungen[] = 'Keine Mail verschickt: '.collect($v->errors())->flatten()->first();
            }
        }
        Notification::make()->success()->persistent()->title('Übernommen: '.$anmeldung->person->name())
            ->body(new HtmlString(implode('<br>', array_map(e(...), $meldungen))))
            ->actions([
                Action::make('freizeit')->label('Zur Freizeit')->url(FreizeitResource::getUrl('edit', ['record' => $anmeldung->freizeit_id])),
                Action::make('person')->label('Zur Person')->url(PersonResource::getUrl('view', ['record' => $anmeldung->person_id])),
            ])
            ->send();

        return redirect($naechste !== null ? self::getUrl(['eingang' => $naechste]) : Onlineanmeldungen::getUrl());
    }
}
