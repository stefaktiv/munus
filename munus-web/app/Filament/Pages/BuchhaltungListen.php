<?php

namespace App\Filament\Pages;

use App\Listen\Ausgabe;
use App\Listen\Buchhaltung\Buchhaltungsliste;
use App\Models\Buchung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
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
 * Listen der Buchhaltung für ein Jahr (Munus 1: Formular „Buchhaltung Listen“): EÜR, Buchungen
 * eines Kontos oder Schlagworts, Umsätze, Finanzkonten und Prüflisten, als PDF, Excel usw.
 *
 * @property-read Schema $form
 */
class BuchhaltungListen extends Page
{
    protected static ?string $title = 'Listen der Buchhaltung';

    protected static ?string $navigationLabel = 'Listen';

    protected static ?string $slug = 'buchhaltung/listen';

    protected static string|UnitEnum|null $navigationGroup = 'Buchhaltung';

    protected static ?int $navigationSort = 40;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentArrowDown;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Buchung::class);
    }

    public function mount(): void
    {
        $this->form->fill(['jahr' => (int) date('Y'), 'format' => 'pdf']);
    }

    /** @return array<int, int> */
    public static function jahre(): array
    {
        $erstes = (int) (Buchung::query()->min('datum') ? substr((string) Buchung::query()->min('datum'), 0, 4) : date('Y'));
        $jahre = range((int) date('Y') + 1, min($erstes, (int) date('Y')));

        return array_combine($jahre, $jahre);
    }

    public function form(Schema $schema): Schema
    {
        return $schema->statePath('data')->components([
            Section::make()->schema([
                Select::make('liste')->label('Liste')->required()->native(false)->searchable()
                    ->options(fn (): array => Buchhaltungsliste::auswahlliste(auth()->user()))->live(),
                Select::make('jahr')->label('Jahr')->required()->native(false)->options(self::jahre()),
                Select::make('auswahl')->native(false)->searchable()->required()
                    ->label(fn (Get $get): ?string => self::auswahlfeld($get)['bezeichnung'] ?? null)
                    ->options(fn (Get $get): array => self::auswahlfeld($get)['optionen'] ?? [])
                    ->visible(fn (Get $get): bool => self::auswahlfeld($get) !== null),
                ToggleButtons::make('format')->label('Ausgabe')->required()->inline()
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
        $klasse = Buchhaltungsliste::klasse((string) $daten['liste']);
        abort_unless($klasse !== null && $klasse::erlaubt(auth()->user()), 403);
        $auswahl = isset($daten['auswahl']) ? (int) $daten['auswahl'] : null;
        abort_if($klasse::auswahlfeld() !== null && ! array_key_exists((int) $auswahl, $klasse::auswahlfeld()['optionen']), 422);

        [$inhalt, $dateiname, $mime] = Ausgabe::erzeugen(new $klasse((int) $daten['jahr'], $auswahl), $daten['format']);

        return response()->streamDownload(fn () => print ($inhalt), $dateiname, ['Content-Type' => $mime]);
    }

    /** @return array{bezeichnung: string, optionen: array<int, string>}|null */
    private static function auswahlfeld(Get $get): ?array
    {
        $klasse = Buchhaltungsliste::klasse((string) $get('liste'));

        return $klasse ? $klasse::auswahlfeld() : null;
    }
}
