<?php

namespace App\Filament\Pages;

use App\Buchhaltung\Hibiscus;
use App\Datenschutz\Aussonderung;
use App\Datenschutz\Loeschung;
use App\Filament\Stammdaten\Sprung;
use App\Freizeiten\Statuswechsel;
use App\Models\Einstellung;
use App\Models\Katalogwert;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Models\Verband;
use App\Online\Aufraeumen;
use App\Online\AutomatischesAbholen;
use App\Qualifikationen\Kinderschutz;
use App\Versand\Druck;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\Repeater;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use UnitEnum;

/**
 * Grundeinstellungen der Anwendung, die die Verwaltung ändern darf (Recht
 * „kataloge.verwalten“): die Standardreiter einer Person, der Absender für den Versand und das
 * Standardkonto für Zahlungen, die Stornostaffel sowie die Fristen für den Datenschutz.
 *
 * @property-read Schema $form
 */
class Einstellungen extends Page
{
    protected static ?string $title = 'Einstellungen';

    protected static ?string $slug = 'einstellungen';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 80;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCog6Tooth;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('kataloge.verwalten');
    }

    public function mount(): void
    {
        $this->form->fill(['standardreiter' => Person::standardreiter(), 'absender' => Einstellung::wert(Druck::EINSTELLUNG_ABSENDER),
            'standardkonto' => Einstellung::wert(Konto::EINSTELLUNG_STANDARDKONTO),
            'aussonderung_jahre' => Aussonderung::jahre(), 'aufbewahrung_jahre' => Loeschung::aufbewahrungJahre(),
            'abholintervall' => AutomatischesAbholen::intervall(), 'entfernen_tage' => Aufraeumen::tage(), 'stornostaffel' => Statuswechsel::staffel(),
            'kinderschutz_leitung' => Kinderschutz::arten(Kinderschutz::EINSTELLUNG_LEITUNG),
            'kinderschutz_mitarbeiter' => Kinderschutz::arten(Kinderschutz::EINSTELLUNG_MITARBEITER),
            'kartendienst' => Einstellung::wert(Sprung::EINSTELLUNG_KARTE) ?? 'osm', 'kartenadresse' => Einstellung::wert(Sprung::EINSTELLUNG_KARTE_ADRESSE)]);
    }

    public function form(Schema $schema): Schema
    {
        return $schema->statePath('data')->components([
            Section::make('Reiter bei Personen')
                ->description('Diese Reiter hat jede Person, bei der „Standard verwenden“ eingeschaltet ist. Bei einer einzelnen Person lässt sich die Auswahl anpassen. Reiter, in denen schon etwas eingetragen ist, bleiben immer sichtbar.')
                ->schema([
                    CheckboxList::make('standardreiter')->label('Standardreiter')
                        ->options(Person::reiterauswahl())->columns(3)->bulkToggleable(),
                ]),
            Section::make('Versand')
                ->description('Name und Anschrift dieses Verbands stehen als Absender auf Etiketten und Umschlägen.')
                ->schema([
                    Select::make('absender')->label('Absender')->native(false)->searchable()->placeholder('Kein Absender')
                        ->options(fn (): array => Verband::query()->orderBy('name')->pluck('name', 'id')->all()),
                ]),
            Section::make('Zahlungen')
                ->description('Dieses Konto steht auf Bestätigungen und im GiroCode, wenn bei der Freizeit kein eigenes Konto gewählt ist. Zur Auswahl stehen aktuelle Konten mit IBAN, die einem Verband zugeordnet sind oder für das Onlinebanking genutzt werden.')
                ->schema([
                    Select::make('standardkonto')->label('Standardkonto')->native(false)->searchable()
                        ->placeholder('Erstes Konto des Absenders')
                        ->options(fn (): array => Konto::zahlungskontenAuswahl()),
                ]),
            Section::make('Stornostaffel')
                ->description('Beim Stornieren schlägt Munus diese Stornogebühr vor: ab so vielen Tagen vor Beginn so viel Prozent des Preises '
                    .'(bei Mitarbeitern des Mitarbeiterpreises). Die niedrigste Stufe gilt bis zum Beginn und danach. Im Einzelfall lässt sich '
                    .'der Betrag beim Stornieren ändern, z. B. aus Kulanz.')
                ->schema([
                    Repeater::make('stornostaffel')->hiddenLabel()->required()->minItems(1)->maxItems(10)->columns(2)
                        ->addActionLabel('Stufe hinzufügen')->reorderable(false)
                        ->schema([
                            TextInput::make('tage')->label('Ab Tagen vor Beginn')->integer()->required()->minValue(0)->maxValue(730),
                            TextInput::make('prozent')->label('Prozent des Preises')->numeric()->required()->minValue(0)->maxValue(100)->suffix('%'),
                        ]),
                ]),
            Section::make('Kinderschutzschulung')
                ->description('Unter „Qualifikationen“ prüft Munus, ob die Mitarbeiter kommender Freizeiten eine dieser Qualifikationen haben, '
                    .'gültig zu Beginn der Freizeit. Bleibt eine Auswahl leer, entfällt die Prüfung für diesen Personenkreis.')
                ->columns(2)
                ->schema([
                    Select::make('kinderschutz_leitung')->label('Freizeitleiter')->multiple()->native(false)
                        ->options(fn (): array => Katalogwert::auswahl(Qualifikation::KATALOG_ART)),
                    Select::make('kinderschutz_mitarbeiter')->label('Übrige Mitarbeiter')->multiple()->native(false)
                        ->options(fn (): array => Katalogwert::auswahl(Qualifikation::KATALOG_ART)),
                ]),
            Section::make('Karte')
                ->description('Das Kartensymbol bei einer Adresse öffnet sie in einem neuen Fenster bei diesem Dienst. Die Adresse geht erst beim Klick '
                    .'und nur an den gewählten Dienst.')
                ->columns(2)
                ->schema([
                    Select::make('kartendienst')->label('Kartendienst')->required()->selectablePlaceholder(false)->live()
                        ->options(array_map(fn (array $d): string => $d[0], Sprung::KARTENDIENSTE)),
                    TextInput::make('kartenadresse')->label('Eigene Adresse')->maxLength(500)
                        ->placeholder('https://karte.example.org/?q={adresse}')
                        ->helperText('Mit https:// und dem Platzhalter {adresse}.')
                        ->visible(fn (Get $get): bool => $get('kartendienst') === 'eigene')
                        ->required(fn (Get $get): bool => $get('kartendienst') === 'eigene')
                        ->startsWith(['https://'])->rule(fn (): \Closure => function (string $attribute, mixed $wert, \Closure $fehler): void {
                            if (filled($wert) && ! str_contains((string) $wert, '{adresse}')) {
                                $fehler('Der Platzhalter {adresse} fehlt.');
                            }
                        }),
                ]),
            Section::make('Onlinekomponente')
                ->description('Neue Anmeldungen, Bestätigungslinks, Newsletterabos und Rückmeldungen holt Munus in diesem Abstand selbst ab: mit Cron-Eintrag über den Zeitplan, '
                    .'sonst beim nächsten Seitenaufruf nach Ablauf des Abstands. Angeforderte Listen gehen dabei im Namen des angemeldeten Benutzers hinaus. '
                    .'„Anmeldungen abholen“ unter Onlineanmeldungen holt jederzeit sofort ab.')
                ->schema([
                    Select::make('abholintervall')->label('Automatisch abholen')->required()->selectablePlaceholder(false)
                        ->options(AutomatischesAbholen::INTERVALLE),
                    Select::make('entfernen_tage')->label('Vergangene Freizeiten entfernen')->required()->selectablePlaceholder(false)
                        ->options(Aufraeumen::FRISTEN)
                        ->helperText('Munus nimmt Freizeiten so lange nach ihrem Ende automatisch aus der Onlinekomponente (täglich).'),
                ]),
            Section::make('Hibiscus')
                ->description('Bankumsätze direkt aus der Datenbank von Hibiscus holen (Seite „Umsätze“). Die Zugangsdaten stehen in der .env '
                    .'(HIBISCUS_DB_HOST, HIBISCUS_DB_DATABASE, HIBISCUS_DB_USERNAME, HIBISCUS_DB_PASSWORD), nicht in Munus.')
                ->schema([
                    Text::make(fn (): string => Hibiscus::eingerichtet()
                        ? 'Angebunden: Datenbank „'.config('database.connections.'.Hibiscus::VERBINDUNG.'.database').'“ auf '
                            .config('database.connections.'.Hibiscus::VERBINDUNG.'.host').'.'
                        : 'Nicht angebunden.'),
                    Actions::make([
                        Action::make('hibiscusPruefen')->label('Verbindung prüfen')->icon(Heroicon::OutlinedSignal)->color('gray')
                            ->visible(fn (): bool => Hibiscus::eingerichtet())
                            ->action(function (): void {
                                try {
                                    Notification::make()->success()->title('Hibiscus')->body(Hibiscus::pruefen())->send();
                                } catch (\RuntimeException $fehler) {
                                    Notification::make()->danger()->title('Hibiscus')->persistent()->body($fehler->getMessage())->send();
                                }
                            }),
                    ])->key('hibiscusknoepfe'),
                ]),
            Section::make('Datenschutz')
                ->description('Personen, die so lange nicht geändert wurden und auch sonst keine Aktivität haben, erscheinen unter „Datenschutz“ zur Aussonderung. '
                    .'Buchungen und Zuwendungsbestätigungen werden bis zum Ende des Jahres aufbewahrt, das die Aufbewahrungsfrist nach der letzten Buchung erreicht; '
                    .'so lange lässt sich eine Person nicht anonymisieren.')
                ->columns(2)
                ->schema([
                    TextInput::make('aussonderung_jahre')->label('Aussonderung nach (Jahren)')->integer()->required()->minValue(1)->maxValue(50),
                    TextInput::make('aufbewahrung_jahre')->label('Aufbewahrungsfrist der Buchungen (Jahre)')->integer()->required()->minValue(6)->maxValue(30)
                        ->helperText('§ 147 Abgabenordnung; im Zweifel bei der Steuerberatung nachfragen.'),
                ]),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('speichern')
                ->footer([
                    Actions::make([Action::make('speichern')->label('Speichern')->submit('speichern')->keyBindings(['mod+s'])]),
                ]),
        ]);
    }

    public function speichern(): void
    {
        $daten = $this->form->getState();
        $auswahl = array_values(array_intersect(array_keys(Person::REITER), (array) ($daten['standardreiter'] ?? [])));
        Einstellung::setzen(Einstellung::STANDARDREITER, $auswahl);
        Einstellung::setzen(Druck::EINSTELLUNG_ABSENDER, filled($daten['absender'] ?? null) ? (int) $daten['absender'] : null);
        Einstellung::setzen(Konto::EINSTELLUNG_STANDARDKONTO, filled($daten['standardkonto'] ?? null) ? (int) $daten['standardkonto'] : null);
        Einstellung::setzen(Aussonderung::EINSTELLUNG_JAHRE, (int) $daten['aussonderung_jahre']);
        Einstellung::setzen(Loeschung::EINSTELLUNG_AUFBEWAHRUNG, (int) $daten['aufbewahrung_jahre']);
        Einstellung::setzen(AutomatischesAbholen::EINSTELLUNG, (int) $daten['abholintervall']);
        Einstellung::setzen(Aufraeumen::EINSTELLUNG, (int) $daten['entfernen_tage']);
        $staffel = collect($daten['stornostaffel'] ?? [])->map(fn (array $s): array => ['tage' => (int) $s['tage'], 'prozent' => (float) $s['prozent']])
            ->unique('tage')->sortByDesc('tage')->values()->all();
        Einstellung::setzen(Statuswechsel::EINSTELLUNG_STAFFEL, $staffel);
        Einstellung::setzen(Kinderschutz::EINSTELLUNG_LEITUNG, array_values(array_map('intval', (array) ($daten['kinderschutz_leitung'] ?? []))));
        Einstellung::setzen(Sprung::EINSTELLUNG_KARTE, array_key_exists((string) ($daten['kartendienst'] ?? ''), Sprung::KARTENDIENSTE) ? $daten['kartendienst'] : 'osm');
        Einstellung::setzen(Sprung::EINSTELLUNG_KARTE_ADRESSE, ($daten['kartendienst'] ?? null) === 'eigene' ? trim((string) ($daten['kartenadresse'] ?? '')) : null);
        Einstellung::setzen(Kinderschutz::EINSTELLUNG_MITARBEITER, array_values(array_map('intval', (array) ($daten['kinderschutz_mitarbeiter'] ?? []))));

        Notification::make()->title('Gespeichert')->success()->send();
    }
}
