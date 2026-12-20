<?php

namespace App\Filament\Resources\Anmeldungen\Seiten;

use App\Filament\Resources\Anmeldungen\AnmeldungResource;
use Filament\Resources\Pages\ListRecords;

/** Alle Anmeldungen mit Suche und Filtern; neue Anmeldungen entstehen bei Freizeit oder Person. */
class AnmeldungenListe extends ListRecords
{
    protected static string $resource = AnmeldungResource::class;

    protected function getHeaderActions(): array
    {
        return [];
    }
}
