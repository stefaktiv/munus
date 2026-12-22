<?php

namespace App\Filament\Resources\Zuwendungsbestaetigungen\Seiten;

use App\Buchhaltung\Zuwendungen;
use App\Filament\Resources\Zuwendungsbestaetigungen\ZuwendungsbestaetigungResource;
use App\Filament\Stammdaten\OhnePfad;
use App\Models\Buchung;
use App\Models\Verband;
use App\Models\Zuwendungsbestaetigung;
use Filament\Actions\Action;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Forms\Components\ToggleButtons;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Symfony\Component\HttpFoundation\BinaryFileResponse;
use ZipArchive;

class ZuwendungsbestaetigungenListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = ZuwendungsbestaetigungResource::class;

    /** Jahre mit Spenden, das laufende zuerst. @return array<int, int> */
    public static function jahre(): array
    {
        $jahre = range((int) date('Y'), (int) date('Y') - 5);

        return array_combine($jahre, $jahre);
    }

    /** Offene Spender eines Jahres für die Auswahl. @return array<string, string> */
    public static function spenderauswahl(?int $jahr): array
    {
        if ($jahr === null) {
            return [];
        }

        return Zuwendungen::offene($jahr)->mapWithKeys(fn (array $s): array => [$s['typ'].':'.$s['id'] => $s['name'].' – '
            .$s['anzahl'].($s['anzahl'] === 1 ? ' Zuwendung, ' : ' Zuwendungen, ').Buchung::euro($s['summe'])
            .($s['anschrift'] === null ? ' (keine Anschrift)' : '')])->all();
    }

    protected function getHeaderActions(): array
    {
        $darf = fn (): bool => (bool) auth()->user()?->can('create', Zuwendungsbestaetigung::class);

        return [
            Action::make('ausstellen')->label('Ausstellen')->icon(Heroicon::OutlinedDocumentPlus)->visible($darf)
                ->modalHeading('Zuwendungsbestätigungen ausstellen')->modalSubmitActionLabel('Ausstellen')
                ->modalDescription(fn (): string => ($m = Zuwendungen::maengel()) !== []
                    ? 'Zuerst die Einstellungen ergänzen: '.implode(' ', $m)
                    : 'Bestätigt werden alle noch nicht bestätigten Spenden des Jahres. Jede Bestätigung erhält eine Nummer, ihre Buchungen werden gesperrt, und das PDF wird als Doppel gespeichert.')
                ->schema([
                    Select::make('jahr')->label('Jahr')->required()->native(false)->options(self::jahre())
                        ->default((int) date('Y') - 1)->live(),
                    CheckboxList::make('spender')->label('Spender')->required()->bulkToggleable()
                        ->options(fn (Get $get): array => self::spenderauswahl($get('jahr') ? (int) $get('jahr') : null))
                        ->disableOptionWhen(fn (string $label): bool => str_ends_with($label, '(keine Anschrift)'))
                        ->noSearchResultsMessage('Keine offenen Spenden.')
                        ->helperText('Spender ohne gültige Anschrift lassen sich nicht auswählen.'),
                ])
                ->action(function (array $data, Action $action): void {
                    $nummern = [];
                    foreach ($data['spender'] as $schluessel) {
                        [$typ, $id] = explode(':', $schluessel);
                        $z = ZuwendungsbestaetigungResource::ausfuehren(fn () => Zuwendungen::ausstellen($typ, (int) $id, (int) $data['jahr']), $action);
                        $nummern[] = $z->nummer;
                    }
                    Notification::make()->success()->title(count($nummern) === 1 ? 'Bestätigung ausgestellt' : count($nummern).' Bestätigungen ausgestellt')
                        ->body(implode(', ', $nummern))->send();
                }),
            Action::make('jahrHerunterladen')->label('Jahr herunterladen')->icon(Heroicon::OutlinedArchiveBoxArrowDown)->color('gray')
                ->modalHeading('Gültige Bestätigungen eines Jahres herunterladen')->modalSubmitActionLabel('Herunterladen')
                ->modalDescription('Alle gültigen Bestätigungen des Jahres als ZIP-Datei mit je einem PDF, z. B. zum Drucken.')
                ->schema([Select::make('jahr')->label('Jahr')->required()->native(false)->options(self::jahre())->default((int) date('Y') - 1)])
                ->action(fn (array $data): BinaryFileResponse => self::zip((int) $data['jahr'])),
            Action::make('einstellungen')->label('Einstellungen')->icon(Heroicon::OutlinedCog6Tooth)->color('gray')->visible($darf)
                ->modalHeading('Einstellungen der Zuwendungsbestätigungen')->modalSubmitActionLabel('Speichern')->modalWidth('3xl')
                ->fillForm(fn (): array => Zuwendungen::einstellungen())
                ->schema(self::einstellungsformular())
                ->action(function (array $data): void {
                    Zuwendungen::einstellungenSpeichern($data);
                    $m = Zuwendungen::maengel();
                    Notification::make()->title('Gespeichert')->{$m === [] ? 'success' : 'warning'}()
                        ->body($m === [] ? null : implode(' ', $m))->send();
                }),
        ];
    }

    /** @return array<int, mixed> */
    public static function einstellungsformular(): array
    {
        $koerperschaft = fn (Get $get): bool => $get('vorlage') === 'koerperschaft';

        return [
            Section::make('Aussteller')->columns(2)->schema([
                Select::make('verband_id')->label('Verband')->required()->native(false)->searchable()
                    ->options(fn (): array => Verband::query()->orderBy('name')->pluck('name', 'id')->all())
                    ->helperText('Name und aktuelle Anschrift erscheinen auf der Bestätigung.'),
                TextInput::make('ort')->label('Ort der Ausstellung')->required()->maxLength(100),
                TextInput::make('unterzeichner')->label('Unterzeichner')->maxLength(100)
                    ->required(fn (Get $get): bool => ! $get('maschinell')),
                TextInput::make('funktion')->label('Funktion')->maxLength(100)->placeholder('z. B. Kassierer'),
                Toggle::make('maschinell')->label('Maschinell erstellt, ohne Unterschrift gültig')->columnSpanFull()
                    ->helperText('Nur, wenn das dem Finanzamt angezeigt wurde.')->live(),
            ]),
            Section::make('Steuerbegünstigung')->columns(2)->schema([
                Radio::make('vorlage')->label('Vorlage')->required()->options(Zuwendungen::VORLAGEN)->columnSpanFull()->live(),
                TextInput::make('zwecke')->label('Begünstigte Zwecke')->required()->maxLength(250)->columnSpanFull()
                    ->helperText('Wird nach „Förderung“ eingesetzt, z. B. „der Jugendhilfe“ oder „kirchlicher Zwecke“.'),
                ToggleButtons::make('bescheid')->label('Grundlage')->inline()->options(Zuwendungen::BESCHEIDE)->columnSpanFull()
                    ->visible($koerperschaft)->required($koerperschaft)->live(),
                TextInput::make('finanzamt')->label('Finanzamt')->maxLength(100)->visible($koerperschaft)->required($koerperschaft),
                TextInput::make('steuernummer')->label('Steuernummer')->maxLength(30)->visible($koerperschaft)->required($koerperschaft),
                DatePicker::make('bescheid_datum')->label('Datum des Bescheids')->visible($koerperschaft)->required($koerperschaft),
                TextInput::make('veranlagungszeitraum')->label('Letzter Veranlagungszeitraum')->maxLength(30)->placeholder('z. B. 2022 bis 2024')
                    ->visible(fn (Get $get): bool => $koerperschaft($get) && $get('bescheid') === 'freistellung')
                    ->required(fn (Get $get): bool => $koerperschaft($get) && $get('bescheid') === 'freistellung'),
            ]),
        ];
    }

    private static function zip(int $jahr): BinaryFileResponse
    {
        $datei = tempnam(sys_get_temp_dir(), 'zwb');
        $zip = new ZipArchive;
        $zip->open($datei, ZipArchive::OVERWRITE);
        $anzahl = 0;
        foreach (Zuwendungsbestaetigung::query()->with('doppel')->where('jahr', $jahr)->where('stand', Zuwendungsbestaetigung::GUELTIG)->orderBy('laufnummer')->get() as $z) {
            if ($z->doppel) {
                $zip->addFromString($z->dateiname(), $z->doppel->pdf());
                $anzahl++;
            }
        }
        if ($anzahl === 0) {
            $zip->addFromString('keine-bestaetigungen.txt', "Für {$jahr} gibt es keine gültigen Zuwendungsbestätigungen.\n");
        }
        $zip->close();

        return response()->download($datei, "zuwendungsbestaetigungen-{$jahr}.zip", ['Content-Type' => 'application/zip'])->deleteFileAfterSend();
    }
}
