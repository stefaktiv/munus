<?php

namespace App\Filament\Resources\Kataloge\Seiten;

use App\Filament\Resources\Kataloge\KatalogResource;
use App\Models\Katalog;
use Filament\Resources\Pages\EditRecord;

class KatalogBearbeiten extends EditRecord
{
    protected static string $resource = KatalogResource::class;

    public function mount(int|string $record): void
    {
        parent::mount($record);

        /** @var Katalog $katalog */
        $katalog = $this->getRecord();
        if (in_array($katalog->wert, [Katalog::RECHTE, Katalog::ROLLEN], true)) {
            $this->redirect(KatalogResource::adresse($katalog));
        }
    }

    protected function getHeaderActions(): array
    {
        return [];
    }
}
