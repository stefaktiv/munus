<?php

namespace App\Filament\Pages;

use App\Datenschutz\Aussonderung;
use App\Datenschutz\Loeschung;
use App\Models\Einstellung;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Verband;
use App\Online\AutomatischesAbholen;
use App\Versand\Druck;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use UnitEnum;

/**
 * Grundeinstellungen der Anwendung, die die Verwaltung ändern darf (Recht
 * „kataloge.verwalten“): die Standardreiter einer Person, der Absender für den Versand und das
 * Standardkonto für Zahlungen sowie die Fristen für den Datenschutz.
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
            'abholintervall' => AutomatischesAbholen::intervall()]);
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
            Section::make('Onlinekomponente')
                ->description('Neue Anmeldungen, Bestätigungslinks, Newsletterabos und Rückmeldungen holt Munus in diesem Abstand selbst ab: mit Cron-Eintrag über den Zeitplan, '
                    .'sonst beim nächsten Seitenaufruf nach Ablauf des Abstands. Angeforderte Listen gehen dabei im Namen des angemeldeten Benutzers hinaus. '
                    .'„Anmeldungen abholen“ unter Onlineanmeldungen holt jederzeit sofort ab.')
                ->schema([
                    Select::make('abholintervall')->label('Automatisch abholen')->required()->selectablePlaceholder(false)
                        ->options(AutomatischesAbholen::INTERVALLE),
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

        Notification::make()->title('Gespeichert')->success()->send();
    }
}
