<?php

namespace App\Filament\Resources\Wordvorlagen;

use App\Filament\Resources\Wordvorlagen\Seiten\WordvorlagenVerwalten;
use App\Models\Freizeit;
use App\Models\Wordvorlage;
use App\Vorlagen\Platzhalter;
use App\Vorlagen\Worddokument;
use BackedEnum;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\ToggleButtons;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Support\Facades\Storage;
use InvalidArgumentException;
use Livewire\Features\SupportFileUploads\TemporaryUploadedFile;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Wordvorlagen (Munus 1: Dokumentvorlagen im Programmordner): Schreiben an Personen, z. B. ein
 * offizielles Schreiben oder die Fahrtkostenabrechnung, und Schreiben zu Anmeldungen wie das
 * Freizeitticket, auch nur für eine bestimmte Freizeit.
 */
class WordvorlageResource extends Resource
{
    protected static ?string $model = Wordvorlage::class;

    protected static ?string $modelLabel = 'Wordvorlage';

    protected static ?string $pluralModelLabel = 'Wordvorlagen';

    protected static ?string $slug = 'wordvorlagen';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 76;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocument;

    public static function hilfe(string $art): string
    {
        $liste = fn (array $platzhalter): string => implode(', ', array_map(
            fn (string $name, string $bedeutung): string => '${'.$name.'}'.($bedeutung !== '' ? ' ('.$bedeutung.')' : ''),
            array_keys($platzhalter), $platzhalter));

        return 'Platzhalter in der Form ${Name} werden ausgefüllt, unbekannte bleiben leer. Für Personen: '.$liste(Platzhalter::PERSON)
            .($art === 'anmeldung' ? '. Zusätzlich zur Anmeldung: '.$liste(Platzhalter::ANMELDUNG).' und alle Platzhalter der Brieftexte' : '').'.';
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('bezeichnung')->label('Bezeichnung')->required()->maxLength(100)->placeholder('z. B. Offizielles Schreiben'),
            ToggleButtons::make('art')->label('Verwendung')->required()->options(Wordvorlage::ARTEN)->default('person')->live(),
            Select::make('freizeit_id')->label('Nur für die Freizeit')->native(false)->searchable()->placeholder('alle Freizeiten')
                ->options(fn (): array => Freizeit::query()->orderByDesc('beginn')->limit(200)->get()
                    ->mapWithKeys(fn (Freizeit $f): array => [$f->id => $f->bezeichnung().' ('.$f->beginn?->format('Y').')'])->all())
                ->visible(fn (Get $get): bool => $get('art') === 'anmeldung')->columnSpanFull(),
            FileUpload::make('datei')->label('Datei (DOCX)')->required()->disk('local')->directory(Wordvorlage::ORDNER)
                ->visibility('private')->storeFileNamesIn('dateiname')->maxSize(5120)
                ->acceptedFileTypes([Wordvorlage::MIME, 'application/zip', 'application/octet-stream'])
                ->rule(fn (): Closure => function (string $attribute, mixed $wert, Closure $fail): void {
                    if ($wert instanceof TemporaryUploadedFile) {
                        try {
                            Worddokument::platzhalter((string) $wert->get());
                        } catch (InvalidArgumentException $e) {
                            $fail($e->getMessage());
                        }
                    }
                })
                ->helperText('Word-Dokument im Format DOCX, höchstens 5 MB. Alte Vorlagen (DOTX, DOC) bitte in Word als DOCX speichern.')
                ->columnSpanFull(),
            TextInput::make('hinweistext')->label('Hinweis')->maxLength(255)->columnSpanFull(),
            Text::make(fn (Get $get): string => self::hilfe((string) $get('art')))->columnSpanFull(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('bezeichnung')
            ->columns([
                TextColumn::make('bezeichnung')->label('Bezeichnung')->searchable()->sortable()
                    ->description(fn (Wordvorlage $record): ?string => $record->hinweistext),
                TextColumn::make('art')->label('Verwendung')->formatStateUsing(fn (string $state): string => Wordvorlage::ARTEN[$state] ?? $state),
                TextColumn::make('freizeit.titel')->label('Freizeit')->placeholder('alle'),
                TextColumn::make('platzhalter')->label('Platzhalter')->wrap()->color('gray')->size('sm')
                    ->state(function (Wordvorlage $record): string {
                        try {
                            return implode(', ', Worddokument::platzhalter((string) $record->inhalt())) ?: 'keine';
                        } catch (InvalidArgumentException) {
                            return 'Datei nicht lesbar';
                        }
                    }),
            ])
            ->recordActions([
                Action::make('herunterladen')->label('Herunterladen')->icon(Heroicon::OutlinedArrowDownTray)->iconButton()
                    ->visible(fn (Wordvorlage $record): bool => Storage::disk('local')->exists($record->datei))
                    ->action(fn (Wordvorlage $record): StreamedResponse => response()->streamDownload(
                        fn () => print ($record->inhalt()), $record->dateiname, ['Content-Type' => Wordvorlage::MIME])),
                EditAction::make()->iconButton(),
                DeleteAction::make()->iconButton(),
            ])
            ->emptyStateHeading('Noch keine Wordvorlagen')
            ->emptyStateDescription('Ein Word-Dokument mit Platzhaltern wie ${Name} oder ${Anschrift} hochladen. Es lässt sich dann bei Personen oder Anmeldungen ausfüllen.');
    }

    public static function getPages(): array
    {
        return ['index' => WordvorlagenVerwalten::route('/')];
    }
}
