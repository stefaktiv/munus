<?php

namespace App\Filament\Pages;

use App\Listen\Ausgabe;
use App\Listen\Uebersicht\Uebersichtsliste;
use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\PersonGemeindeAufgabe;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\ToggleButtons;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Listen über mehrere Freizeiten (Munus 1: Druckmenü, Bereich „Freizeitlisten“): Anmeldestand,
 * Freizeitenliste, Mitarbeiter eines Jahres, Teilnehmerliste über mehrere Freizeiten,
 * Jahresprogramm und bezahlte Beträge, als PDF, Excel, Rohdaten oder Word.
 *
 * @property-read Schema $form
 */
class Listen extends Page
{
    protected static ?string $title = 'Listen';

    protected static ?string $slug = 'versand/listen';

    protected static string|UnitEnum|null $navigationGroup = 'Versand';

    protected static ?int $navigationSort = 25;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentArrowDown;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return Uebersichtsliste::auswahlliste(auth()->user()) !== [];
    }

    public function mount(): void
    {
        $this->form->fill(['jahr' => (int) date('Y'), 'format' => 'pdf']);
    }

    /** @return array<int, int> */
    public static function jahre(): array
    {
        $erstes = (int) (Freizeit::query()->min('beginn') ? substr((string) Freizeit::query()->min('beginn'), 0, 4) : date('Y'));
        $jahre = range((int) date('Y') + 1, min($erstes, (int) date('Y')));

        return array_combine($jahre, $jahre);
    }

    public function form(Schema $schema): Schema
    {
        $feld = fn (string $name) => fn (Get $get): bool => in_array($name, ($k = self::klasse($get)) ? $k::felder() : [], true);
        $pflicht = fn (string $name) => fn (Get $get): bool => in_array($name, ($k = self::klasse($get)) ? $k::pflichtfelder() : [], true);

        return $schema->statePath('data')->components([
            Section::make()->schema([
                Select::make('liste')->label('Liste')->required()->native(false)->searchable()->columnSpanFull()
                    ->options(fn (): array => Uebersichtsliste::auswahlliste(auth()->user()))->live(),
                Select::make('jahr')->label(Uebersichtsliste::FELDER['jahr'])->native(false)->options(self::jahre())
                    ->visible($feld('jahr'))->required($pflicht('jahr')),
                Select::make('arten')->label(Uebersichtsliste::FELDER['arten'])->multiple()->native(false)
                    ->options(fn (): array => Katalogwert::auswahl(Freizeit::KATALOG_ART))->placeholder('alle')
                    ->visible($feld('arten')),
                TextInput::make('titel')->label(Uebersichtsliste::FELDER['titel'])->minLength(3)->maxLength(100)
                    ->helperText('Mindestens drei Zeichen; * steht für beliebige Zeichen.')
                    ->visible($feld('titel'))->required($pflicht('titel')),
                DatePicker::make('von')->label(Uebersichtsliste::FELDER['von'])->visible($feld('von')),
                DatePicker::make('bis')->label(Uebersichtsliste::FELDER['bis'])->visible($feld('bis'))->afterOrEqual('von'),
                Select::make('status')->label(Uebersichtsliste::FELDER['status'])->native(false)->placeholder('alle')
                    ->options(fn (): array => Katalogwert::auswahl(Anmeldung::KATALOG_STATUS))->visible($feld('status')),
                Select::make('aufgaben')->label(Uebersichtsliste::FELDER['aufgaben'])->multiple()->native(false)->placeholder('alle')
                    ->options(fn (): array => Katalogwert::auswahl(Anmeldung::KATALOG_AUFGABE))->visible($feld('aufgaben')),
                Select::make('funktionen')->label(Uebersichtsliste::FELDER['funktionen'])->multiple()->native(false)->placeholder('alle')
                    ->options(fn (): array => Katalogwert::auswahl(PersonGemeindeAufgabe::KATALOG_FUNKTION))->visible($feld('funktionen')),
                ToggleButtons::make('format')->label('Ausgabe')->required()->inline()->columnSpanFull()
                    ->options(Ausgabe::FORMATE)
                    ->icons(['pdf' => Heroicon::OutlinedDocumentText,
                        'xlsx' => Heroicon::OutlinedTableCells, 'rohdaten' => Heroicon::OutlinedCircleStack, 'docx' => Heroicon::OutlinedDocument]),
            ])->columns(2),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('erstellen')
                ->footer([
                    Actions::make([Action::make('erstellen')->label('Erstellen')->icon(Heroicon::OutlinedDocumentArrowDown)->submit('erstellen')]),
                ]),
        ]);
    }

    public function erstellen(): StreamedResponse
    {
        $daten = $this->form->getState();
        $klasse = Uebersichtsliste::klasse((string) $daten['liste']);
        abort_unless($klasse !== null && $klasse::erlaubt(auth()->user()), 403);
        $angaben = array_intersect_key($daten, array_flip($klasse::felder()));

        [$inhalt, $dateiname, $mime] = Ausgabe::erzeugen(new $klasse($angaben), $daten['format']);

        return response()->streamDownload(fn () => print ($inhalt), $dateiname, ['Content-Type' => $mime]);
    }

    /** @return class-string<Uebersichtsliste>|null */
    private static function klasse(Get $get): ?string
    {
        return Uebersichtsliste::klasse((string) $get('liste'));
    }
}
