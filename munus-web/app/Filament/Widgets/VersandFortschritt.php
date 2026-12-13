<?php

namespace App\Filament\Widgets;

use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Versand\Serienmail;
use Filament\Notifications\Notification;
use Filament\Widgets\Widget;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Validation\ValidationException;

/**
 * Fortschritt einer Serienmail. Ohne Cron sendet diese Anzeige die Mails paketweise, solange
 * die Seite offen ist; danach lässt sich der Versand fortsetzen.
 */
class VersandFortschritt extends Widget
{
    protected static bool $isDiscovered = false;

    protected static bool $isLazy = false;

    protected int|string|array $columnSpan = 'full';

    protected string $view = 'widgets.versand-fortschritt';

    public ?Model $record = null;

    public bool $starten = false;

    public bool $laeuft = false;

    public function mount(): void
    {
        $this->laeuft = $this->starten && $this->darf() && $this->versand()->offen() > 0;
    }

    private function versand(): Mailversand
    {
        /** @var Mailversand */
        return $this->record;
    }

    private function darf(): bool
    {
        return $this->versand()->sichtbarFuer(auth()->user());
    }

    public function paket(): void
    {
        if (! $this->laeuft || ! $this->darf()) {
            $this->laeuft = false;

            return;
        }
        if (Serienmail::paket($this->versand()) === 0 || $this->versand()->offen() === 0) {
            $this->laeuft = false;
            $fehler = $this->versand()->staende()[MailversandEmpfaenger::FEHLER] ?? 0;
            Notification::make()->{$fehler > 0 ? 'warning' : 'success'}()
                ->title($fehler > 0 ? "Versand beendet, {$fehler} Mails mit Fehler." : 'Versand beendet.')->send();
        }
        $this->dispatch('versand-aktualisiert');
    }

    public function fortsetzen(): void
    {
        $this->laeuft = $this->darf() && $this->versand()->offen() > 0;
    }

    public function anhalten(): void
    {
        $this->laeuft = false;
    }

    public function erneut(): void
    {
        abort_unless($this->darf(), 403);
        try {
            Serienmail::erneut($this->versand());
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();

            return;
        }
        $this->fortsetzen();
        $this->dispatch('versand-aktualisiert');
    }

    /** @return array{gesamt: int, gesendet: int, fehler: int, offen: int, prozent: int} */
    public function zahlen(): array
    {
        $staende = $this->versand()->staende();
        $gesamt = array_sum($staende);
        $gesendet = $staende[MailversandEmpfaenger::GESENDET] ?? 0;
        $fehler = $staende[MailversandEmpfaenger::FEHLER] ?? 0;

        return ['gesamt' => $gesamt, 'gesendet' => $gesendet, 'fehler' => $fehler, 'offen' => $gesamt - $gesendet - $fehler,
            'prozent' => $gesamt > 0 ? (int) floor(($gesendet + $fehler) * 100 / $gesamt) : 100];
    }

    public function umleitung(): ?string
    {
        return Serienmail::umleitung();
    }

    public function inhaltGeloescht(): bool
    {
        return $this->versand()->inhalt_geloescht_am !== null;
    }
}
