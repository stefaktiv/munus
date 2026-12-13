<?php

namespace App\Filament\Pages;

use App\Datenschutz\Datensicherung as Sicherung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Checkbox;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\Hash;
use Symfony\Component\HttpFoundation\BinaryFileResponse;
use Throwable;
use UnitEnum;

/**
 * Datensicherung (Munus 1: Notfallmenü, „Kompletter Datenexport“; Recht „Datensicherung“).
 * Statt des Superuser-Kennworts bestätigt der Benutzer mit seinem eigenen Kennwort.
 *
 * @property-read Schema $form
 */
class Datensicherung extends Page
{
    protected static ?string $title = 'Datensicherung';

    protected static ?string $slug = 'datensicherung';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 70;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedArchiveBoxArrowDown;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('daten.sichern');
    }

    public function mount(): void
    {
        $this->form->fill();
    }

    public function form(Schema $schema): Schema
    {
        $min = Sicherung::MINDESTLAENGE;

        return $schema->statePath('data')->components([
            Section::make('Alle Daten sichern')->schema([
                Text::make('Die Sicherung enthält alle Tabellen als CSV-Dateien und alle hochgeladenen Dateien. Verschlüsselte Angaben '
                    .'wie Religion, Krankheiten und Führungszeugnisse sind darin lesbar; deshalb ist die ZIP-Datei mit einem Kennwort '
                    .'geschützt (AES-256, z. B. mit 7-Zip zu öffnen). Die Sicherung wird dauerhaft protokolliert, und die Verwalter '
                    .'der Benutzer erhalten eine Mail.'),
                TextInput::make('kennwort')->label('Kennwort für die ZIP-Datei')->password()->revealable()->required()
                    ->minLength($min)->confirmed()->autocomplete('new-password')
                    ->helperText("Mindestens {$min} Zeichen. Getrennt von der Datei aufbewahren; ohne das Kennwort lässt sich die Sicherung nicht öffnen."),
                TextInput::make('kennwort_confirmation')->label('Kennwort wiederholen')->password()->required()->dehydrated(false),
                TextInput::make('anmeldekennwort')->label('Ihr Anmeldekennwort zur Bestätigung')->password()->required()
                    ->autocomplete('current-password')
                    ->rule(fn () => function (string $attribute, mixed $wert, \Closure $fehler): void {
                        if (! is_string($wert) || ! Hash::check($wert, (string) auth()->user()?->getAuthPassword())) {
                            $fehler('Das Anmeldekennwort stimmt nicht.');
                        }
                    }),
                Checkbox::make('verstanden')->label('Ich bewahre die Sicherung sicher auf und lösche sie, wenn sie nicht mehr gebraucht wird.')
                    ->accepted()->validationMessages(['accepted' => 'Bitte bestätigen.']),
            ]),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('sichern')
                ->footer([
                    Actions::make([Action::make('sichern')->label('Sicherung herunterladen')->icon(Heroicon::OutlinedArrowDownTray)->submit('sichern')]),
                ]),
        ]);
    }

    public function sichern(): ?BinaryFileResponse
    {
        abort_unless(self::canAccess(), 403);
        $daten = $this->form->getState();
        try {
            $ergebnis = Sicherung::erstellen((string) $daten['kennwort']);
        } catch (Throwable $fehler) {
            report($fehler);
            Notification::make()->danger()->title('Die Sicherung ist fehlgeschlagen.')->body($fehler->getMessage())->send();

            return null;
        }
        $this->form->fill();
        Notification::make()->success()->title('Sicherung erstellt')
            ->body("{$ergebnis['tabellen']} Tabellen, {$ergebnis['zeilen']} Datensätze, {$ergebnis['dateien']} Dateien.")->send();

        return response()->download($ergebnis['datei'], 'munus-sicherung-'.now()->format('Y-m-d-Hi').'.zip', ['Content-Type' => 'application/zip'])
            ->deleteFileAfterSend();
    }
}
