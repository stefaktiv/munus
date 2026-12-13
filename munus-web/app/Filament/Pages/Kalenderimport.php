<?php

namespace App\Filament\Pages;

use App\Kalender\Import;
use App\Models\Kalendereintrag;
use App\Models\Person;
use BackedEnum;
use Carbon\CarbonImmutable;
use Filament\Actions\Action;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Radio;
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
 * Termine einlesen (Munus 1: Termine aus Excel und aus Outlook einlesen): ICS-Dateien aus
 * Outlook, Google oder Apple sowie Excel- und CSV-Listen im Format von Munus 1. Erst wird alles
 * geprüft und angezeigt, dann eingelesen. Recht: „Daten ändern“.
 */
class Kalenderimport extends Page
{
    protected static ?string $title = 'Termine einlesen';

    protected static ?string $navigationLabel = 'Einlesen';

    protected static ?string $slug = 'kalenderimport';

    protected static string|UnitEnum|null $navigationGroup = 'Kalender';

    protected static ?int $navigationSort = 40;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedArrowUpTray;

    public const ORDNER = 'import';

    public const VORSCHAU = 100;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public ?string $datei = null;

    public ?string $dateiname = null;

    /** @var list<string> Ergebnis des letzten Imports */
    public array $ergebnis = [];

    /** @var list<array<string, mixed>>|null */
    private ?array $geprueft = null;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('daten.aendern');
    }

    public function mount(): void
    {
        $this->form->fill(['typen' => 'anlegen']);
    }

    public function form(Schema $schema): Schema
    {
        $neu = function (): void {
            $this->geprueft = null;
        };

        return $schema->statePath('data')->components([
            Section::make('1. Datei')->schema([
                Text::make('ICS-Datei (aus Outlook, Google, Apple oder einem anderen Kalender exportiert) oder eine Excel- bzw. CSV-Liste '
                    .'wie in Munus 1 mit den Spalten Datum, Wochentag, Typ, Personen-IDs, Titel und Beschreibung. Termine, die schon im '
                    .'Kalender stehen, werden übersprungen; der Import lässt sich also wiederholen.'),
                FileUpload::make('upload')->label('Datei')->storeFiles(false)->live()->maxSize(20480)
                    ->acceptedFileTypes(['text/calendar', 'text/csv', 'text/plain', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                        'application/vnd.ms-excel', 'application/zip', 'application/octet-stream'])
                    ->afterStateUpdated(fn ($state) => $this->dateiGewaehlt($state))
                    ->hintAction(Action::make('vorlage')->label('Excel-Vorlage herunterladen')->icon(Heroicon::OutlinedDocumentArrowDown)
                        ->action(fn (): StreamedResponse => self::vorlage())),
            ]),
            Section::make('2. Optionen')->columns(2)->visible(fn (): bool => $this->datei !== null)->schema([
                DatePicker::make('ab')->label('Nur Termine ab')->helperText('Leer = alle Termine. Serien zählen, solange sie nicht vorher enden.')
                    ->live()->afterStateUpdated($neu),
                Select::make('person_id')->label('Mit allen Terminen verknüpfen')->searchable()->live()->afterStateUpdated($neu)
                    ->helperText('Z. B. die Person, aus deren Kalender die Termine stammen.')
                    ->getSearchResultsUsing(fn (string $search): array => Person::query()
                        ->where(fn ($q) => $q->where('nachname', 'like', $search.'%')->orWhere('vorname', 'like', $search.'%'))
                        ->orderBy('nachname')->orderBy('vorname')->limit(50)->get()
                        ->mapWithKeys(fn (Person $p): array => [$p->id => $p->auswahltext()])->all())
                    ->getOptionLabelUsing(fn ($value): ?string => Person::query()->find($value)?->auswahltext()),
                Radio::make('typen')->label(fn (): string => 'Diese Typen gibt es im Katalog „Kalender: Typ“ noch nicht: '.implode(', ', $this->fehlendeTypen()))
                    ->options(['anlegen' => 'Im Katalog anlegen und übernehmen', 'ohne' => 'Termine ohne diese Typen einlesen'])
                    ->visible(fn (): bool => $this->fehlendeTypen() !== [])->columnSpanFull(),
            ]),
            Section::make('3. Vorschau')->visible(fn (): bool => $this->datei !== null)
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
                    Actions::make([Action::make('importieren')->label('Einlesen')->icon(Heroicon::OutlinedArrowUpTray)
                        ->visible(fn (): bool => $this->datei !== null)->submit('importieren')]),
                ]),
        ]);
    }

    protected function dateiGewaehlt(mixed $state): void
    {
        $datei = is_array($state) ? collect($state)->first() : $state;
        if (! $datei instanceof TemporaryUploadedFile) {
            return;
        }
        $this->aufraeumen();
        $this->ergebnis = [];
        $endung = mb_strtolower($datei->getClientOriginalExtension());
        if (! in_array($endung, Import::ENDUNGEN, true)) {
            Notification::make()->danger()->title('Bitte eine ICS-Datei, eine Excel-Datei (XLSX) oder eine CSV-Datei wählen.')->send();

            return;
        }
        $this->dateiname = $datei->getClientOriginalName();
        $this->datei = $datei->storeAs(self::ORDNER, uniqid('kalender-').'.'.$endung, 'local') ?: null;
        try {
            $this->geprueft();
        } catch (Throwable $fehler) {
            $this->aufraeumen();
            Notification::make()->danger()->title('Die Datei lässt sich nicht lesen.')->body($fehler->getMessage())->send();
        }
    }

    public function importieren(): void
    {
        abort_unless(self::canAccess(), 403);
        if ($this->datei === null) {
            Notification::make()->warning()->title('Bitte zuerst eine Datei wählen.')->send();

            return;
        }
        try {
            $termine = $this->geprueft();
            $e = Import::importieren($termine, (string) $this->dateiname, ($this->data['typen'] ?? 'anlegen') === 'anlegen');
        } catch (Throwable $fehler) {
            Notification::make()->danger()->title('Nichts eingelesen')->body($fehler->getMessage())->send();

            return;
        }
        $this->ergebnis = array_values(array_filter([
            $e['angelegt'].' Termine eingelesen.',
            $e['vorhanden'] > 0 ? $e['vorhanden'].' Termine übersprungen (schon im Kalender oder vor dem gewählten Datum).' : null,
            $e['verknuepfungen'] > 0 ? $e['verknuepfungen'].' Verknüpfungen mit Personen.' : null,
            $e['ausnahmen'] > 0 ? $e['ausnahmen'].' Ausnahmen in Serien.' : null,
            $e['typen'] !== [] ? 'Neue Typen im Katalog: '.implode(', ', $e['typen']).'.' : null,
        ]));
        $this->aufraeumen();
        $this->form->fill(['typen' => 'anlegen']);
        Notification::make()->success()->title($e['angelegt'].' Termine eingelesen')->send();
    }

    /** @return list<string> */
    public function fehlendeTypen(): array
    {
        try {
            return $this->datei === null ? [] : Import::fehlendeTypen($this->geprueft());
        } catch (Throwable) {
            return [];
        }
    }

    private function vorschau(): HtmlString
    {
        try {
            $termine = $this->geprueft();
        } catch (Throwable $fehler) {
            return new HtmlString(e($fehler->getMessage()));
        }
        $fehler = count(array_filter($termine, fn (array $t): bool => $t['fehler'] !== []));
        $neu = count(array_filter($termine, fn (array $t): bool => $t['fehler'] === [] && ! $t['vorhanden']));
        $html = '<p class="text-sm mb-2">'.count($termine).' Termine in der Datei: '.$neu.' neu, '
            .(count($termine) - $neu - $fehler).' übersprungen'.($fehler > 0 ? ', <strong style="color: #b91c1c">'.$fehler
                .' mit Fehlern – so wird nichts eingelesen. Bitte die Datei korrigieren.</strong>' : '.')
            .(count($termine) > self::VORSCHAU ? ' Angezeigt werden die ersten '.self::VORSCHAU.'.' : '').'</p>'
            .'<div class="overflow-x-auto"><table class="w-full text-sm"><thead><tr>'
            .collect(['', 'Datum', 'Titel', 'Typ', 'Serie', 'Personen', 'Ergebnis'])
                ->map(fn (string $k): string => '<th class="text-start pe-3 py-1">'.e($k).'</th>')->implode('').'</tr></thead><tbody>';
        $namen = Person::query()->whereIn('id', collect($termine)->pluck('personen')->flatten()->unique()->take(2000))->get()
            ->mapWithKeys(fn (Person $p): array => [$p->id => $p->name()]);
        foreach (array_slice($termine, 0, self::VORSCHAU) as $t) {
            $d = $t['daten'];
            $status = match (true) {
                $t['fehler'] !== [] => ['#b91c1c', implode(', ', $t['fehler'])],
                $t['vorhanden'] => ['#b45309', 'übersprungen'],
                default => ['#15803d', 'wird eingelesen'],
            };
            $serie = '';
            if (! empty($d['serie'])) {
                $serie = (string) (new Kalendereintrag)->forceFill($d)->setRelation('ausnahmen', collect())->serieText();
            }
            $zellen = [
                $t['zeile'],
                ($d['beginn_datum'] ?? null) ? CarbonImmutable::parse($d['beginn_datum'])->format('d.m.Y').(! empty($d['beginn_zeit']) ? ' '.$d['beginn_zeit'] : '') : '',
                (string) ($d['titel'] ?? ''),
                (string) $t['typ'],
                $serie,
                collect($t['personen'])->map(fn (int $id): string => $namen[$id] ?? (string) $id)->implode(', '),
                $status[1].($t['hinweise'] !== [] ? '; '.implode('; ', $t['hinweise']) : ''),
            ];
            $html .= '<tr class="border-t border-gray-200 dark:border-white/10">'
                .collect($zellen)->map(fn (string $c, int $i): string => '<td class="pe-3 py-1 align-top"'
                    .($i === 6 ? ' style="color: '.$status[0].'"' : '').'>'.e($c).'</td>')->implode('').'</tr>';
        }

        return new HtmlString($html.'</tbody></table></div>');
    }

    /** @return list<array<string, mixed>> */
    private function geprueft(): array
    {
        if ($this->datei === null || ! Storage::disk('local')->exists($this->datei)) {
            throw new \RuntimeException('Die Datei ist nicht mehr vorhanden. Bitte erneut wählen.');
        }

        return $this->geprueft ??= Import::pruefen(Storage::disk('local')->path($this->datei), (string) $this->dateiname, [
            'ab' => $this->data['ab'] ?? null, 'person_id' => $this->data['person_id'] ?? null,
            'eigene_mail' => auth()->user()?->emailadresse,
        ]);
    }

    private function aufraeumen(): void
    {
        if ($this->datei !== null) {
            Storage::disk('local')->delete($this->datei);
        }
        $this->datei = null;
        $this->dateiname = null;
        $this->geprueft = null;
    }

    /** Vorlage für die Excel-Liste wie in Munus 1 (CSV, Semikolon, UTF-8) */
    public static function vorlage(): StreamedResponse
    {
        return response()->streamDownload(function (): void {
            $handle = fopen('php://output', 'w');
            fwrite($handle, "\u{FEFF}");
            fputcsv($handle, ['Datum', 'Wochentag', 'Typ', 'Personen-IDs', 'Titel', 'Beschreibung'], ';', '"', '');
            fputcsv($handle, ['04.01.2027', 'Montag', 'Ehrenamt', '', 'Vorstandssitzung', 'im Gemeindehaus'], ';', '"', '');
            fclose($handle);
        }, 'vorlage-termine.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
