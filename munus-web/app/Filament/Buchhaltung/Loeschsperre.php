<?php

namespace App\Filament\Buchhaltung;

use App\Models\Buchung;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;

/**
 * Hält Löschaktionen an, wenn Buchungen dagegen sprechen (Buchung::loeschsperre), und sagt
 * warum. Das Modell prüft dasselbe noch einmal beim Löschen.
 */
class Loeschsperre
{
    /** @param  Model|Collection<int, Model>  $datensaetze */
    public static function pruefen(Action $action, Model|Collection $datensaetze): void
    {
        $gruende = collect($datensaetze instanceof Model ? [$datensaetze] : $datensaetze)
            ->map(fn (Model $datensatz): ?string => Buchung::loeschsperre($datensatz))
            ->filter()->unique();

        if ($gruende->isEmpty()) {
            return;
        }

        Notification::make()->danger()->title('Löschen nicht möglich')->body($gruende->implode(' '))->persistent()->send();
        $action->cancel();
    }
}
