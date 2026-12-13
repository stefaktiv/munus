<?php

namespace App\Filament\Resources\Newsletter;

use App\Filament\Resources\Newsletter\Beziehungen\AbosRelationManager;
use App\Filament\Resources\Newsletter\Seiten\NewsletterBearbeiten;
use App\Filament\Resources\Newsletter\Seiten\NewsletterListe;
use App\Models\Newsletter;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Newsletter (Munus 1: Newsletter-Menü): Titel und Beschreibung, wie sie in der
 * Onlinekomponente zur Auswahl stehen, und die Abonnenten. Verschickt wird über „Serienmail“
 * mit dem Empfängerkreis „Abonnenten eines Newsletters“. Recht „newsletter.versenden“.
 */
class NewsletterResource extends Resource
{
    protected static ?string $model = Newsletter::class;

    protected static ?string $modelLabel = 'Newsletter';

    protected static ?string $pluralModelLabel = 'Newsletter';

    protected static string|UnitEnum|null $navigationGroup = 'Versand';

    protected static ?string $slug = 'newsletter';

    protected static ?int $navigationSort = 15;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedNewspaper;

    protected static ?string $recordTitleAttribute = 'titel';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(1)->components([
            TextInput::make('titel')->label('Titel')->required()->maxLength(150),
            Textarea::make('beschreibung')->label('Beschreibung')->rows(4)
                ->helperText('Steht in der Onlinekomponente bei der Auswahl der Newsletter.'),
            Toggle::make('aktuell')->label('Aktuell (in der Onlinekomponente zur Auswahl)')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('titel')->label('Titel')->searchable()->sortable(),
                TextColumn::make('aktive_abos_count')->label('Abonnenten')->counts('aktiveAbos')->sortable(),
                IconColumn::make('aktuell')->label('Aktuell')->boolean(),
            ])
            ->defaultSort('titel')
            ->filters([TernaryFilter::make('aktuell')->label('Aktuell')->default(true)])
            ->recordActions([EditAction::make(), DeleteAction::make()
                ->modalDescription('Mit dem Newsletter werden auch alle seine Abos gelöscht.')]);
    }

    public static function getRelations(): array
    {
        return [AbosRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => NewsletterListe::route('/'),
            'edit' => NewsletterBearbeiten::route('/{record}/bearbeiten'),
        ];
    }
}
