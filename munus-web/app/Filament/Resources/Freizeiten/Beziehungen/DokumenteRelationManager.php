<?php

namespace App\Filament\Resources\Freizeiten\Beziehungen;

use App\Models\Freizeitdokument;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Support\Number;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Reiter „Dokumente“: Titelbild, weitere Bilder und Flyer einer Freizeit für die
 * Onlinekomponente (Munus 1: Dokumentenspeicher). Sie werden mit der Freizeit hochgeladen.
 */
class DokumenteRelationManager extends RelationManager
{
    protected static string $relationship = 'dokumente';

    protected static ?string $title = 'Dokumente';

    protected static ?string $modelLabel = 'Dokument';

    protected static ?string $pluralModelLabel = 'Dokumente';

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Select::make('zweck')->label('Verwendung')->options(Freizeitdokument::ZWECKE)->default(320)->required()->native(false),
            FileUpload::make('datei')->label('Datei')->required()->disk('local')->directory(Freizeitdokument::ORDNER)
                ->visibility('private')->storeFileNamesIn('dateiname')->maxSize(10240)
                ->acceptedFileTypes(array_values(array_unique(Freizeitdokument::TYPEN)))
                ->helperText('PDF oder Bild (JPG, PNG, GIF, WebP), höchstens 10 MB.')->columnSpanFull(),
            TextInput::make('copyright')->label('Bildrechte')->maxLength(255)->placeholder('z. B. Foto: Musterjugendverband'),
            TextInput::make('copyright_link')->label('Link zu den Bildrechten')->url()->maxLength(255),
        ]);
    }

    public function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('zweck')->label('Verwendung')->formatStateUsing(fn (int $state): string => Freizeitdokument::ZWECKE[$state] ?? (string) $state),
                TextColumn::make('dateiname')->label('Datei')->wrap(),
                TextColumn::make('groesse')->label('Größe')->formatStateUsing(fn (int $state): string => str_replace('.', ',', Number::fileSize($state, 1))),
                TextColumn::make('copyright')->label('Bildrechte')->placeholder('–')->toggleable(),
            ])
            ->headerActions([CreateAction::make()->label('Dokument hinzufügen')])
            ->recordActions([
                Action::make('herunterladen')->label('Herunterladen')->icon(Heroicon::OutlinedArrowDownTray)->iconButton()
                    ->extraAttributes(['aria-label' => 'Herunterladen'])
                    ->action(fn (Freizeitdokument $record): StreamedResponse => response()->streamDownload(
                        function () use ($record): void {
                            echo $record->inhalt();
                        }, $record->dateiname)),
                EditAction::make()->iconButton()->extraAttributes(['aria-label' => 'Bearbeiten']),
                DeleteAction::make()->iconButton()->extraAttributes(['aria-label' => 'Löschen']),
            ])
            ->emptyStateHeading('Keine Dokumente')
            ->emptyStateDescription('Titelbild und Flyer erscheinen in der Onlinekomponente und in der App, sobald die Freizeit online gestellt oder aktualisiert wird.');
    }
}
