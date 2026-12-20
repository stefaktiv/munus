<?php

namespace App\Filament\Resources\Freizeitoptionen;

use App\Filament\Resources\Freizeitoptionen\Beziehungen\AuswahlmoeglichkeitenRelationManager;
use App\Filament\Resources\Freizeitoptionen\Beziehungen\PersonenRelationManager;
use App\Filament\Resources\Freizeitoptionen\Seiten\FreizeitoptionBearbeiten;
use App\Models\Freizeitoption;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Illuminate\Database\Eloquent\Model;

/**
 * Seite einer Freizeitoption (Munus 1: Freizeitoption Menü): oben die Option, darunter ihre
 * Auswahlmöglichkeiten mit Plätzen und Belegung, daneben die Personen mit ihrer Wahl. Erreichbar über den Reiter „Optionen“ der
 * Freizeit; keine eigene Navigation.
 */
class FreizeitoptionResource extends Resource
{
    protected static ?string $model = Freizeitoption::class;

    protected static ?string $modelLabel = 'Option';

    protected static ?string $pluralModelLabel = 'Optionen';

    protected static ?string $slug = 'optionen';

    protected static bool $shouldRegisterNavigation = false;

    public static function getRecordTitle(?Model $record): string
    {
        return $record instanceof Freizeitoption ? $record->titel : static::getModelLabel();
    }

    /** Felder der Option, auch für „Neu“ im Reiter „Optionen“. @return array<int, mixed> */
    public static function felder(): array
    {
        return [
            TextInput::make('titel')->label('Bezeichnung')->required()->maxLength(255)->columnSpan(2)
                ->placeholder('z. B. T-Shirt-Größe'),
            TextInput::make('beschreibung')->label('Beschreibung')->maxLength(255)->columnSpan(2)
                ->helperText('Steht im Anmeldeformular unter der Auswahl.'),
            Toggle::make('online')->label('Im Anmeldeformular')->default(true)->inline(false)
                ->helperText('Eine Auswahlliste mit den Auswahlmöglichkeiten.'),
            Toggle::make('oberste_auswahl_standard')->label('Oberste Auswahl vorbelegen')->inline(false),
            Toggle::make('aktuell')->label('Aktuell')->default(true)->inline(false),
            Toggle::make('vorlage')->label('Als Vorlage speichern')->inline(false)
                ->helperText('Lässt sich in andere Freizeiten übernehmen.'),
        ];
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(1)->components([
            Section::make('Option')->compact()->columns(4)
                ->description('Jede Person wählt je Option genau eine Auswahlmöglichkeit. Plätze, Aufpreis und Zielgruppe stehen an der Auswahlmöglichkeit.')
                ->schema(self::felder()),
        ]);
    }

    public static function getRelations(): array
    {
        return [AuswahlmoeglichkeitenRelationManager::class, PersonenRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'bearbeiten' => FreizeitoptionBearbeiten::route('/{record}'),
        ];
    }
}
