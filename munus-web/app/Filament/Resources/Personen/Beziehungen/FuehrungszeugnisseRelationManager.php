<?php

namespace App\Filament\Resources\Personen\Beziehungen;

use App\Filament\Aktionen\Zentraldateiaktion;
use App\Filament\Resources\Fuehrungszeugnisse\FuehrungszeugnisResource;
use App\Filament\Versand\Fuehrungszeugnisaktion;
use App\Models\Fuehrungszeugnis;
use App\Versand\Fuehrungszeugnisanforderung;
use Filament\Actions\CreateAction;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

/** Führungszeugnisse einer Person; der Reiter erscheint nur mit „fuehrungszeugnisse.sehen“. */
class FuehrungszeugnisseRelationManager extends RelationManager
{
    protected static string $relationship = 'fuehrungszeugnisse';

    protected static ?string $title = 'Führungszeugnisse';

    protected static ?string $modelLabel = 'Führungszeugnis';

    protected static ?string $pluralModelLabel = 'Führungszeugnisse';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return (bool) auth()->user()?->can('viewAny', Fuehrungszeugnis::class);
    }

    public function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components(FuehrungszeugnisResource::felder(false));
    }

    public function table(Table $table): Table
    {
        return $table
            ->columns(FuehrungszeugnisResource::spalten())
            ->description(fn (): ?string => ($am = Fuehrungszeugnisanforderung::zuletztText($this->getOwnerRecord()->getKey()))
                ? 'Zuletzt per Mail angefordert am '.$am.'.' : null)
            ->headerActions([
                CreateAction::make()->label('Erfassen')->modalHeading('Führungszeugnis erfassen')->createAnother(false),
                Fuehrungszeugnisaktion::einzeln(fn (RelationManager $livewire): Model => $livewire->getOwnerRecord()),
                Fuehrungszeugnisaktion::pdf(fn (RelationManager $livewire): Model => $livewire->getOwnerRecord()),
                Zentraldateiaktion::fuehrungszeugnisse(),
            ])
            ->recordActions(FuehrungszeugnisResource::zeilenaktionen())
            ->emptyStateHeading('Kein Führungszeugnis erfasst')
            ->paginated(false);
    }
}
