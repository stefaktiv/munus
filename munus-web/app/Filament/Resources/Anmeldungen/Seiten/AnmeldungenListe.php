<?php

namespace App\Filament\Resources\Anmeldungen\Seiten;

use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use App\Filament\Stammdaten\OhnePfad;
use Filament\Resources\Pages\ListRecords;

/** Alle Anmeldungen mit Suche und Filtern; neue Anmeldungen entstehen bei Freizeit oder Person. */
class AnmeldungenListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = AnmeldungResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }
}
