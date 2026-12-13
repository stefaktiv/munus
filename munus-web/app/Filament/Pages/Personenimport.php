<?php

namespace App\Filament\Pages;

use App\Models\Katalogwert;
use App\Models\Person;
use App\Stammdaten\Personenimport as Import;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\HtmlString;
use Livewire\Features\SupportFileUploads\TemporaryUploadedFile;
use Symfony\Component\HttpFoundation\StreamedResponse;
use Throwable;
use UnitEnum;

/**
 * Personen aus Excel oder CSV importieren (Munus 1: „Excelimport“; Recht „Daten importieren“).
 * Ablauf: Datei wählen, Spalten zuordnen, Vorschau prüfen, importieren.
 *
 * @property-read Schema $form
 */
class Personenimport extends Page
{
    public const ORDNER = 'import';

    public const VORSCHAU = 50;

    protected static ?string $title = 'Personen importieren';

    protected static ?string $navigationLabel = 'Import';

    protected static ?string $slug = 'personenimport';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 90;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedArrowUpTray;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    /** Pfad der hochgeladenen Datei im privaten Speicher */
    public ?string $datei = null;

    public ?string $dateiname = null;

    /** @var list<string> */
    public array $kopf = [];

    /** @var list<string> Ergebnis des letzten Imports */
    public array $ergebnis = [];

    /** @var array{kopf: list<string>, zeilen: list<list<string|null>>}|null */
    private ?array $gelesen = null;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('daten.importieren');
    }

    public function mount(): void
    {
        $this->form->fill();
    }

    public function form(Schema $schema): Schema
    {
        $spalten = fn (): array => collect($this->kopf)->mapWithKeys(fn (string $k, int $i): array => [$i => self::spaltenname($i).': '.($k ?: '(ohne Überschrift)')])->all();

        return $schema->statePath('data')->components([
            Section::make('1. Datei')->schema([
                Text::make('Excel-Datei (XLSX) oder CSV-Datei: in der ersten Zeile die Überschriften, darunter je Person eine Zeile. '
                    .'Personen, die es mit gleichem Namen und Geburtsdatum schon gibt, werden nicht angelegt.'),
                FileUpload::make('upload')->label('Datei')->storeFiles(false)->live()->maxSize(10240)
                    ->acceptedFileTypes(['text/csv', 'text/plain', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/vnd.ms-excel', 'application/zip', 'application/octet-stream'])
                    ->afterStateUpdated(fn ($state) => $this->dateiGewaehlt($state))
                    ->hintAction(Action::make('vorlage')->label('Vorlage herunterladen')->icon(Heroicon::OutlinedDocumentArrowDown)
                        ->action(fn (): StreamedResponse => self::vorlage())),
            ]),
            Section::make('2. Spalten zuordnen')->columns(3)->visible(fn (): bool => $this->kopf !== [])
                ->description('Vorbelegt anhand der Überschriften. Felder ohne Zuordnung bleiben leer.')
                ->schema(collect(Import::FELDER)->map(fn (string $bezeichnung, string $feld): Select => Select::make('zuordnung.'.$feld)
                    ->label($bezeichnung)->options($spalten)->placeholder('nicht übernehmen')->live()
                    ->required($feld === 'nachname'))->values()->all()),
            Section::make('3. Vorschau')->visible(fn (): bool => $this->kopf !== [])
                ->schema([Text::make(fn (): HtmlString => $this->vorschau())]),
            Section::make('Ergebnis')->visible(fn (): bool => $this->ergebnis !== [])
                ->schema([Text::make(fn (): HtmlString => new HtmlString('<ul class="list-disc ps-5 text-sm">'
                    .collect($this->ergebnis)->map(fn (string $z): string => '<li>'.e($z).'</li>')->implode('').'</ul>'))]),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('importieren')
                ->footer([
                    Actions::make([Action::make('importieren')->label('Importieren')->icon(Heroicon::OutlinedArrowUpTray)
                        ->visible(fn (): bool => $this->kopf !== [])->submit('importieren')]),
                ]),
        ]);
    }

    /** Neue Datei: im privaten Speicher ablegen, Überschriften lesen und die Zuordnung vorbelegen. */
    protected function dateiGewaehlt(mixed $state): void
    {
        $datei = is_array($state) ? collect($state)->first() : $state;
        if (! $datei instanceof TemporaryUploadedFile) {
            return;
        }
        $this->aufraeumen();
        $this->ergebnis = [];
        $this->dateiname = $datei->getClientOriginalName();
        $this->datei = $datei->storeAs(self::ORDNER, uniqid('import-').'.'.mb_strtolower($datei->getClientOriginalExtension()), 'local') ?: null;
        try {
            $this->kopf = $this->gelesen()['kopf'];
        } catch (Throwable $fehler) {
            $this->aufraeumen();
            Notification::make()->danger()->title('Die Datei lässt sich nicht lesen.')->body($fehler->getMessage())->send();

            return;
        }
        $this->data['zuordnung'] = array_merge(array_fill_keys(array_keys(Import::FELDER), null), Import::zuordnungVorschlagen($this->kopf));
    }

    public function importieren(): void
    {
        abort_unless(self::canAccess(), 403);
        if ($this->datei === null) {
            Notification::make()->warning()->title('Bitte zuerst eine Datei wählen.')->send();

            return;
        }
        $daten = $this->form->getState();
        $import = new Import;
        $geprueft = $import->pruefen($this->gelesen()['zeilen'], $daten['zuordnung'] ?? []);
        $ergebnis = $import->importieren($geprueft, (string) $this->dateiname);

        $zeilen = ['Angelegt: '.count($ergebnis['angelegt']).' Personen.'];
        foreach ($geprueft as $z) {
            $name = trim($z['daten']['vorname'].' '.$z['daten']['nachname']);
            if ($z['fehler'] !== []) {
                $zeilen[] = "Zeile {$z['zeile']} ({$name}): nicht angelegt, ".implode(', ', $z['fehler']);
            } elseif ($z['dubletten'] !== []) {
                $zeilen[] = "Zeile {$z['zeile']} ({$name}): schon vorhanden (Person ".implode(', ', $z['dubletten']).')';
            }
        }
        $this->ergebnis = array_slice($zeilen, 0, 201);
        $this->aufraeumen();
        $this->form->fill();
        Notification::make()->success()->title(count($ergebnis['angelegt']).' Personen angelegt')
            ->body($ergebnis['vorhanden'].' schon vorhanden, '.$ergebnis['fehlerhaft'].' mit Fehlern.')->send();
    }

    /** Tabelle der ersten Zeilen mit dem, was Munus daraus macht. */
    private function vorschau(): HtmlString
    {
        try {
            $gelesen = $this->gelesen();
        } catch (Throwable $fehler) {
            return new HtmlString(e($fehler->getMessage()));
        }
        $geprueft = (new Import)->pruefen(array_slice($gelesen['zeilen'], 0, self::VORSCHAU), $this->data['zuordnung'] ?? []);
        $geschlecht = fn (?int $wert): string => $wert === null ? '' : (string) Katalogwert::klartext(Person::KATALOG_GESCHLECHT, $wert);
        $kopf = ['Zeile', 'Name', 'Geburtsdatum', 'Geschlecht', 'Anschrift', 'Telefon / Mobil', 'Mail', 'Ergebnis'];
        $html = '<p class="text-sm mb-2">'.count($gelesen['zeilen']).' Zeilen in der Datei'
            .(count($gelesen['zeilen']) > self::VORSCHAU ? ', die ersten '.self::VORSCHAU.' als Vorschau' : '').'.</p>'
            .'<div class="overflow-x-auto"><table class="w-full text-sm"><thead><tr>'
            .collect($kopf)->map(fn (string $k): string => '<th class="text-start pe-3 py-1">'.e($k).'</th>')->implode('').'</tr></thead><tbody>';
        foreach ($geprueft as $z) {
            $d = $z['daten'];
            $nummer = fn (?array $r): string => $r === null ? '' : trim(($r['vorwahl'] ? $r['vorwahl'].' ' : '').$r['rufnummer']);
            $status = match (true) {
                $z['fehler'] !== [] => ['#b91c1c', implode(', ', $z['fehler'])],
                $z['dubletten'] !== [] => ['#b45309', 'schon vorhanden'],
                default => ['#15803d', 'wird angelegt'],
            };
            $zellen = [
                (string) $z['zeile'],
                trim($d['nachname'].', '.$d['vorname'], ', '),
                $d['geburtsdatum'] !== null ? date('d.m.Y', (int) strtotime($d['geburtsdatum'])) : '',
                $geschlecht($d['geschlecht']).($z['geschlecht_aus'] === 'Vorname' ? ' (aus dem Vornamen)' : ''),
                trim(($d['strasse'] ?? '').' '.($d['hausnummer_von'] ?? '').($d['hausnummer_zusatz'] ?? '').', '.($d['plz'] ?? '').' '.($d['ort'] ?? ''), ' ,'),
                trim($nummer($d['telefon']).' / '.$nummer($d['mobil']), ' /'),
                (string) $d['email'],
                $status[1].($z['hinweise'] !== [] ? '; '.implode('; ', $z['hinweise']) : ''),
            ];
            $html .= '<tr class="border-t border-gray-200 dark:border-white/10">'
                .collect($zellen)->map(fn (string $c, int $i): string => '<td class="pe-3 py-1 align-top"'
                    .($i === 7 ? ' style="color: '.$status[0].'"' : '').'>'.e($c).'</td>')->implode('').'</tr>';
        }

        return new HtmlString($html.'</tbody></table></div>');
    }

    /** @return array{kopf: list<string>, zeilen: list<list<string|null>>} */
    private function gelesen(): array
    {
        if ($this->datei === null || ! Storage::disk('local')->exists($this->datei)) {
            throw new \RuntimeException('Die Datei ist nicht mehr vorhanden. Bitte erneut wählen.');
        }

        return $this->gelesen ??= Import::lesen(Storage::disk('local')->path($this->datei), (string) $this->dateiname);
    }

    private function aufraeumen(): void
    {
        if ($this->datei !== null) {
            Storage::disk('local')->delete($this->datei);
        }
        $this->datei = null;
        $this->dateiname = null;
        $this->kopf = [];
        $this->gelesen = null;
    }

    /** A, B, … Z, AA … wie in Excel */
    private static function spaltenname(int $nummer): string
    {
        $name = '';
        for ($n = $nummer + 1; $n > 0; $n = intdiv($n - 1, 26)) {
            $name = chr(65 + ($n - 1) % 26).$name;
        }

        return $name;
    }

    /** Leere Vorlage mit den erkannten Überschriften (CSV, Semikolon, UTF-8). */
    public static function vorlage(): StreamedResponse
    {
        return response()->streamDownload(function (): void {
            $handle = fopen('php://output', 'w');
            fwrite($handle, "\u{FEFF}");
            fputcsv($handle, ['Nachname', 'Vorname', 'Geburtsdatum', 'Geschlecht', 'Straße', 'PLZ', 'Ort', 'Telefon', 'Mobil', 'Mailadresse', 'Hinweis'], ';', '"', '');
            fputcsv($handle, ['Muster', 'Max', '01.02.2012', 'm', 'Musterstraße 1', '77777', 'Musterstadt', '07777 123456', '0170 1234567', 'max@example.org', ''], ';', '"', '');
            fclose($handle);
        }, 'vorlage-personenimport.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
