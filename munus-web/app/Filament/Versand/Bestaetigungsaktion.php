<?php

namespace App\Filament\Versand;

use App\Briefe\Schreiben;
use App\Briefe\Versand;
use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use Filament\Actions\Action;
use Filament\Actions\BulkAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Toggle;
use Filament\Forms\Components\ToggleButtons;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Collection as EloquentCollection;
use Illuminate\Support\Collection;
use Illuminate\Validation\ValidationException;

/**
 * Bestätigungen und Schreiben zu Anmeldungen (Munus 1: Berichte 200–249) als PDF oder per Mail,
 * für eine Anmeldung (Zeilenaktion) oder mehrere markierte (Sammelaktion).
 */
class Bestaetigungsaktion
{
    public static function darf(): bool
    {
        return (bool) auth()->user()?->darf('daten.aendern');
    }

    public static function einzeln(): Action
    {
        return Action::make('bestaetigung')->label('Bestätigung / Schreiben')->icon(Heroicon::OutlinedDocumentText)
            ->visible(fn (): bool => self::darf())
            ->modalHeading(fn (Anmeldung $record): string => 'Schreiben an '.$record->person->name())
            ->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->fillForm(fn (Anmeldung $record): array => ['schreiben' => Schreiben::vorschlag($record), 'ausgabe' => 'pdf', 'vermerken' => true, 'kopie' => false])
            ->schema(fn (Anmeldung $record): array => self::felder(collect([$record])))
            ->action(fn (Anmeldung $record, array $data): mixed => self::ausfuehren(collect([$record]), $data));
    }

    /** @param  string|\Closure(): string  $vorschlag  vorausgewähltes Schreiben */
    public static function sammel(string|\Closure $vorschlag = Schreiben::ANMELDUNG, string $ausgabe = 'mail'): BulkAction
    {
        return BulkAction::make('bestaetigungen')->label('Bestätigung / Schreiben')->icon(Heroicon::OutlinedDocumentText)
            ->visible(fn (): bool => self::darf())
            ->modalHeading('Schreiben an die ausgewählten Personen')->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->fillForm(fn (): array => ['schreiben' => value($vorschlag), 'ausgabe' => $ausgabe, 'vermerken' => true, 'kopie' => false])
            ->schema(fn (Collection $records): array => self::felder($records))
            ->deselectRecordsAfterCompletion()
            ->action(fn (Collection $records, array $data): mixed => self::ausfuehren($records, $data));
    }

    /** @param  Collection<int, Anmeldung>  $anmeldungen */
    private static function felder(Collection $anmeldungen): array
    {
        $ohne = Versand::nachMailadresse($anmeldungen)['ohne'];
        $mitGruppenleiter = $anmeldungen->contains(fn (Anmeldung $a): bool => Versand::gruppenleiterMail($a) !== null);

        return [
            Select::make('schreiben')->label('Schreiben')->required()->native(false)->live()->options(Schreiben::auswahl()),
            ToggleButtons::make('ausgabe')->label('Ausgabe')->required()->inline()->live()
                ->options(['pdf' => 'PDF (Drucken, Post)', 'mail' => 'Per Mail mit PDF'])
                ->icons(['pdf' => Heroicon::OutlinedDocumentArrowDown, 'mail' => Heroicon::OutlinedEnvelope])
                ->helperText($ohne->isEmpty() ? null : 'Ohne Mailadresse (bekommen keine Mail, bitte als PDF ausgeben): '
                    .$ohne->take(10)->map(fn (Anmeldung $a): string => $a->person->name())->implode(', ').($ohne->count() > 10 ? ' …' : '')),
            Toggle::make('vermerken')->label('An der Anmeldung vermerken')
                ->helperText(fn (Get $get): ?string => match ($get('schreiben')) {
                    Schreiben::ANMELDUNG, Schreiben::MITARBEITER => 'Teilnahmebestätigung mit Datum (beim PDF „per Post“).',
                    Schreiben::ELTERN_ANFORDERN, Schreiben::ELTERN_MAHNEN => 'Elternbestätigung angefordert am heutigen Tag.',
                    Schreiben::STORNIERUNG => 'Stornierung bestätigt am heutigen Tag.',
                    Schreiben::ERINNERUNG => 'Mahnstufe 1 mit dem heutigen Datum.',
                    Schreiben::MAHNUNG => 'Mahnstufe 2 mit dem heutigen Datum.',
                    default => null,
                })
                ->visible(fn (Get $get): bool => Versand::vermerkt((string) $get('schreiben'))),
            Toggle::make('kopie')->label('Kopie an den Gruppenleiter')
                ->helperText('Die Mail geht in Kopie (CC) an den Gruppenleiter der Gruppe, in der die Person angemeldet ist.')
                ->visible(fn (Get $get): bool => $get('ausgabe') === 'mail' && $mitGruppenleiter),
        ];
    }

    /** @param  Collection<int, Anmeldung>  $anmeldungen */
    private static function ausfuehren(Collection $anmeldungen, array $data): mixed
    {
        $schluessel = (string) $data['schreiben'];
        abort_unless(isset(Schreiben::ALLE[$schluessel]) && self::darf(), 403);
        $anmeldungen = (new EloquentCollection($anmeldungen->all()))->load(['person', 'freizeit'])->values();
        $vermerken = (bool) ($data['vermerken'] ?? false) && Versand::vermerkt($schluessel);

        if ($data['ausgabe'] === 'mail') {
            try {
                $versand = Versand::mailAnlegen($anmeldungen, $schluessel, self::benutzer(), $vermerken, (bool) ($data['kopie'] ?? false));
            } catch (ValidationException $fehler) {
                Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();

                return null;
            }

            return redirect(MailversandResource::getUrl('ansehen', ['record' => $versand, 'senden' => 1]));
        }

        $inhalt = Versand::pdf($anmeldungen, $schluessel, self::benutzer());
        if ($vermerken) {
            $anmeldungen->each(fn (Anmeldung $a) => Versand::vermerken($a, $schluessel, true));
        }

        return response()->streamDownload(fn () => print ($inhalt), Versand::dateiname($anmeldungen, $schluessel), ['Content-Type' => 'application/pdf']);
    }

    private static function benutzer(): Benutzer
    {
        /** @var Benutzer */
        return auth()->user();
    }
}
