<?php

namespace App\Filament\Versand;

use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Models\Benutzer;
use App\Models\Person;
use App\Versand\Fuehrungszeugnisanforderung;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\BulkAction;
use Filament\Notifications\Notification;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Collection;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Aktionen „Führungszeugnis per Mail anfordern“ (Recht „Führungszeugnisse: E-Mails versenden“)
 * und „Anschreiben als PDF“ (für Personen ohne E-Mail-Adresse, zum Ausdrucken).
 */
class Fuehrungszeugnisaktion
{
    public static function darf(): bool
    {
        return (bool) auth()->user()?->darf('fuehrungszeugnisse.email');
    }

    /** Einzeln; $person liefert die Person (Filament reicht $record, $livewire usw. durch). */
    public static function einzeln(Closure $person, string $name = 'fuehrungszeugnisAnfordern'): Action
    {
        return Action::make($name)->label('Per Mail anfordern')->icon(Heroicon::OutlinedEnvelope)->color('gray')
            ->visible(fn (): bool => self::darf())
            ->requiresConfirmation()->modalIcon(Heroicon::OutlinedEnvelope)->modalHeading('Führungszeugnis per Mail anfordern')
            ->modalDescription(fn (Action $action): string => self::beschreibung(collect([$action->evaluate($person)])->filter()))
            ->modalSubmitActionLabel('Jetzt senden')
            ->action(fn (Action $action) => self::senden(collect([$action->evaluate($person)])->filter()));
    }

    /** Für mehrere markierte Datensätze; $personen bildet die Datensätze auf Personen ab. @param  Closure(Collection<int, mixed>): Collection<int, Person>  $personen */
    public static function sammel(Closure $personen): BulkAction
    {
        return BulkAction::make('fuehrungszeugnisseAnfordern')->label('Führungszeugnis per Mail anfordern')->icon(Heroicon::OutlinedEnvelope)
            ->visible(fn (): bool => self::darf())
            ->requiresConfirmation()->modalIcon(Heroicon::OutlinedEnvelope)->modalHeading('Führungszeugnisse per Mail anfordern')
            ->modalDescription(fn (Collection $records): string => self::beschreibung(self::eindeutig($personen($records))))
            ->modalSubmitActionLabel('Jetzt senden')
            ->deselectRecordsAfterCompletion()
            ->action(fn (Collection $records) => self::senden(self::eindeutig($personen($records))));
    }

    /** Anschreiben mit Bescheinigung zum Herunterladen (für den Postweg) */
    public static function pdf(Closure $person, string $name = 'fuehrungszeugnisPdf'): Action
    {
        return Action::make($name)->label('Anschreiben als PDF')->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')
            ->visible(fn (): bool => self::darf())
            ->action(function (Action $action) use ($person): StreamedResponse {
                /** @var Person $p */
                $p = $action->evaluate($person);

                return response()->streamDownload(fn () => print (Fuehrungszeugnisanforderung::pdf($p, self::benutzer())),
                    Fuehrungszeugnisanforderung::dateiname($p), ['Content-Type' => 'application/pdf']);
            });
    }

    /** @param  Collection<int, Person|null>  $personen @return Collection<int, Person> */
    private static function eindeutig(Collection $personen): Collection
    {
        return $personen->filter()->unique('id')->values();
    }

    /** @param  Collection<int, Person>  $personen */
    public static function beschreibung(Collection $personen): string
    {
        $empfaenger = Fuehrungszeugnisanforderung::empfaenger($personen);
        $mit = $empfaenger->filter(fn ($e) => filled($e->email));
        $ohne = $empfaenger->filter(fn ($e) => blank($e->email));
        $text = $mit->count() === 1
            ? $mit->first()->name.' erhält eine Mail mit einem Anschreiben und der Bescheinigung für die kostenfreie Beantragung (PDF).'
            : $mit->count().' Personen erhalten je eine Mail mit einem Anschreiben und der Bescheinigung für die kostenfreie Beantragung (PDF).';
        if ($ohne->isNotEmpty()) {
            $text .= ' Ohne E-Mail-Adresse (bitte das Anschreiben als PDF ausdrucken): '.$ohne->take(10)->map(fn ($e) => $e->name)->implode(', ')
                .($ohne->count() > 10 ? ' …' : '').'.';
        }
        if (Fuehrungszeugnisanforderung::verband() === null) {
            $text .= ' Achtung: In den Einstellungen ist kein Absender-Verband festgelegt; Anschreiben und Bescheinigung nennen dann keinen Verband.';
        }
        if (Fuehrungszeugnisanforderung::unterschrift(self::benutzer()) === null) {
            $text .= ' In Ihrem Profil ist keine Unterschrift hinterlegt; Anschreiben und Bescheinigung tragen dann nur Ihren Namen.';
        }

        return $text.' Bitte die Seite nach dem Senden geöffnet lassen, bis der Versand fertig ist.';
    }

    /** @param  Collection<int, Person>  $personen */
    private static function senden(Collection $personen): mixed
    {
        try {
            $versand = Fuehrungszeugnisanforderung::anlegen($personen, self::benutzer());
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();

            return null;
        }

        return redirect(MailversandResource::getUrl('ansehen', ['record' => $versand, 'senden' => 1]));
    }

    private static function benutzer(): Benutzer
    {
        /** @var Benutzer */
        return auth()->user();
    }
}
