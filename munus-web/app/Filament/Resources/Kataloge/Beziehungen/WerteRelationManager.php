<?php

namespace App\Filament\Resources\Kataloge\Beziehungen;

use App\Models\Katalog;
use App\Models\Katalogwert;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Validation\Rules\Unique;

/**
 * Die Werte eines Katalogs. Die Nummer (Wert) ist nach dem Anlegen fest, weil andere
 * Tabellen darauf verweisen. Löschen geht nur, wenn der Wert nirgends verwendet wird und
 * nicht als „nicht löschbar“ gekennzeichnet ist; sonst auf „inaktuell“ setzen.
 */
class WerteRelationManager extends RelationManager
{
    protected static string $relationship = 'werte';

    protected static ?string $title = 'Werte';

    protected static ?string $modelLabel = 'Katalogwert';

    protected static ?string $pluralModelLabel = 'Katalogwerte';

    public function isReadOnly(): bool
    {
        return false;
    }

    private function katalog(): Katalog
    {
        /** @var Katalog */
        return $this->getOwnerRecord();
    }

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            TextInput::make('wert')->label('Nummer')
                ->integer()->required()->minValue(1)
                ->default(fn (): int => Katalogwert::naechsterWert($this->katalog()->wert))
                ->unique(table: 'katalogwerte', column: 'wert', ignoreRecord: true,
                    modifyRuleUsing: fn (Unique $rule): Unique => $rule->where('katalog', $this->katalog()->wert))
                ->validationMessages(['unique' => 'Diese Nummer ist in diesem Katalog schon vergeben.'])
                ->helperText('Wird von anderen Daten verwendet und lässt sich später nicht mehr ändern.')
                ->disabledOn('edit'),
            TextInput::make('kuerzel')->label('Kürzel')->maxLength(50),
            TextInput::make('klartext')->label('Bezeichnung')->required()->maxLength(255)->columnSpanFull(),
            Textarea::make('beschreibung')->label('Beschreibung')->columnSpanFull(),
            Toggle::make('inaktuell')->label('Nicht mehr aktuell (wird nicht mehr zur Auswahl angeboten)'),
        ]);
    }

    public function table(Table $table): Table
    {
        return $table
            ->recordTitleAttribute('klartext')
            ->defaultSort('wert')
            ->paginated([25, 50, 100, 'all'])
            ->columns([
                TextColumn::make('wert')->label('Nr.')->sortable(),
                TextColumn::make('klartext')->label('Bezeichnung')->searchable()->sortable(),
                TextColumn::make('kuerzel')->label('Kürzel')->searchable()->toggleable(),
                TextColumn::make('beschreibung')->label('Beschreibung')->limit(60)->toggleable(isToggledHiddenByDefault: true),
                IconColumn::make('inaktuell')->label('Nicht mehr aktuell')
                    ->icon(fn (bool $state): ?Heroicon => $state ? Heroicon::OutlinedNoSymbol : null)->color('gray'),
                IconColumn::make('nicht_loeschbar')->label('Fest')
                    ->icon(fn (bool $state): ?Heroicon => $state ? Heroicon::OutlinedLockClosed : null)->color('gray')
                    ->tooltip('Wird vom Programm benötigt und lässt sich nicht löschen.'),
            ])
            ->filters([
                TernaryFilter::make('inaktuell')->label('Nicht mehr aktuell'),
            ])
            ->headerActions([
                CreateAction::make()->label('Wert hinzufügen'),
            ])
            ->recordActions([
                EditAction::make(),
                DeleteAction::make()
                    ->hidden(fn (Katalogwert $record): bool => $record->nicht_loeschbar)
                    ->before(function (Katalogwert $record, DeleteAction $action): void {
                        if ($record->wirdVerwendet()) {
                            Notification::make()->danger()->title('Nicht gelöscht')
                                ->body('Dieser Wert wird noch verwendet. Setzen Sie ihn stattdessen auf „inaktuell“.')
                                ->send();
                            $action->cancel();
                        }
                    }),
            ]);
    }
}
