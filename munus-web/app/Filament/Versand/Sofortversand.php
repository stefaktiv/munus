<?php

namespace App\Filament\Versand;

use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Versand\Serienmail;
use Filament\Actions\Action;
use Filament\Notifications\Notification;

/**
 * Abschluss eines Versands aus einer Maske: Wenige Empfänger bekommen die Mail sofort, und man
 * bleibt auf der Seite; eine Meldung nennt das Ergebnis. Bei mehr Empfängern geht es zur
 * Fortschrittsanzeige, die paketweise sendet (sonst droht die Zeitgrenze des Webservers).
 */
class Sofortversand
{
    /** Bis zu so vielen Empfängern wird sofort gesendet */
    public const GRENZE = 10;

    /** Liefert die Weiterleitung zur Fortschrittsanzeige oder null, wenn schon gesendet wurde. */
    public static function abschliessen(Mailversand $versand): mixed
    {
        $anzahl = $versand->empfaenger()->count();
        if ($anzahl > self::GRENZE) {
            return redirect(MailversandResource::getUrl('ansehen', ['record' => $versand, 'senden' => 1]));
        }
        $fehler = Serienmail::sofortSenden($versand);
        $staende = $versand->staende();
        $gesendet = $staende[MailversandEmpfaenger::GESENDET] ?? 0;
        $protokoll = Action::make('protokoll')->label('Versandprotokoll ansehen')
            ->url(MailversandResource::getUrl('ansehen', ['record' => $versand]));
        if ($fehler === null) {
            Notification::make()->success()->title($gesendet === 1 ? 'Mail gesendet' : $gesendet.' Mails gesendet')
                ->body($versand->empfaengerkreis)->actions([$protokoll])->send();
        } else {
            Notification::make()->danger()->persistent()
                ->title($gesendet === 0 ? 'Mail nicht gesendet' : $gesendet.' von '.$anzahl.' Mails gesendet')
                ->body('Fehler: '.$fehler.' Im Versandprotokoll lässt sich die Mail erneut senden.')
                ->actions([$protokoll])->send();
        }

        return null;
    }
}
