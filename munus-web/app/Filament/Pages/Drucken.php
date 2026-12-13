<?php

namespace App\Filament\Pages;

use App\Filament\Versand\Empfaengerfelder;
use App\Versand\Druck;
use App\Versand\Druckformat;
use App\Versand\Empfaenger;
use App\Versand\Empfaengerauswahl;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Collection;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Druckmenü (Munus 1: Formular „Druckmenü“, Reiter Etiketten und Kuvert): Empfänger wählen,
 * dann Adressetiketten, Namensschilder oder Umschläge als PDF. Recht „Komplettliste und
 * Postversand“.
 *
 * @property-read Schema $form
 */
class Drucken extends Page
{
    protected static ?string $title = 'Etiketten und Umschläge';

    protected static ?string $navigationLabel = 'Drucken';

    protected static ?string $slug = 'versand/drucken';

    protected static string|UnitEnum|null $navigationGroup = 'Versand';

    protected static ?int $navigationSort = 20;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedPrinter;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('personen.komplettliste');
    }

    public function mount(): void
    {
        $personen = request()->boolean('auswahl') ? (array) session(Empfaengerauswahl::SITZUNG, []) : [];
        $this->form->fill([
            'kreis' => $personen !== [] ? 'personen' : null, 'personen' => $personen,
            'format' => 'rolle_adresse', 'start' => 1, 'absender' => true, 'newslettersperre' => false, 'monat' => now()->month,
        ]);
    }

    public function form(Schema $schema): Schema
    {
        return $schema->statePath('data')->components([
            Section::make('Empfänger')->columns(2)->schema([
                ...Empfaengerfelder::felder(),
                TextEntry::make('vorschau')->label('Ausgewählt')->columnSpanFull()
                    ->state(fn (Get $get): string => self::vorschau(Empfaengerfelder::liste($get), (string) $get('format'))),
            ]),
            Section::make('Format')->columns(2)->schema([
                Select::make('format')->label('Format')->required()->native(false)->live()->options(Druckformat::FORMATE),
                TextInput::make('start')->label('Beginnen bei Etikett')->integer()->minValue(1)
                    ->maxValue(fn (Get $get): int => Druckformat::jeSeite((string) $get('format')))
                    ->helperText('Bei angebrochenen Bögen: Nummer des ersten freien Etiketts, zeilenweise von links oben gezählt.')
                    ->visible(fn (Get $get): bool => Druckformat::istBogen((string) $get('format'))),
                Toggle::make('absender')->label('Absender drucken')
                    ->helperText(fn (): string => Druck::absender() ?? 'Noch kein Absender festgelegt (Einstellungen, Abschnitt „Versand“).')
                    ->visible(fn (Get $get): bool => ! Druckformat::istNamensschild((string) $get('format')))->columnSpanFull(),
            ]),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('erstellen')
                ->footer([
                    Actions::make([Action::make('erstellen')->label('PDF erstellen')->icon(Heroicon::OutlinedPrinter)->submit('erstellen')]),
                ]),
        ]);
    }

    public function erstellen(): ?StreamedResponse
    {
        $daten = $this->form->getState();
        $daten['personen'] = $this->data['personen'] ?? [];
        $format = (string) $daten['format'];
        $empfaenger = Empfaengerauswahl::empfaenger($daten);
        $druckbar = Druckformat::istNamensschild($format) ? $empfaenger : $empfaenger->filter(fn (Empfaenger $e) => $e->anschrift !== null);
        if ($druckbar->isEmpty()) {
            Notification::make()->warning()->title('Keine Empfänger mit Anschrift ausgewählt.')->send();

            return null;
        }
        $pdf = Druck::pdf($empfaenger, $format, (bool) ($daten['absender'] ?? false), (int) ($daten['start'] ?? 1));

        return response()->streamDownload(fn () => print ($pdf), str_replace('_', '-', $format).'-'.now()->format('Y-m-d').'.pdf', ['Content-Type' => 'application/pdf']);
    }

    /** Anzahl und, falls vorhanden, Empfänger ohne Anschrift */
    public static function vorschau(Collection $liste, string $format): string
    {
        if ($liste->isEmpty()) {
            return 'Keine Empfänger.';
        }
        $ohne = $liste->filter(fn (Empfaenger $e) => $e->anschrift === null);
        $text = $liste->count().' Empfänger';
        if ($ohne->isNotEmpty() && ! Druckformat::istNamensschild($format)) {
            $namen = $ohne->take(10)->map(fn (Empfaenger $e) => $e->name)->implode(', ').($ohne->count() > 10 ? ' …' : '');
            $text .= ', davon '.$ohne->count().' ohne gültige Anschrift (werden nicht gedruckt): '.$namen;
        }

        return $text.'.';
    }
}
