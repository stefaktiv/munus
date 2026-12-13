<?php

namespace App\Filament\Aktionen;

use App\Buchhaltung\Ueberweisung;
use App\Buchhaltung\Ueberweisungen;
use App\Models\Konto;
use App\Models\Person;
use App\Rules\Iban;
use Filament\Actions\Action;
use Filament\Actions\BulkAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Field;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\ToggleButtons;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use InvalidArgumentException;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Überweisungen erzeugen (Munus 1: Onlinebanking, Überweisung aus dem Kontomenü): einzeln an
 * ein Konto oder als Rückzahlungen für Anmeldungen mit Guthaben. Ausgabe als SEPA-Datei oder
 * als GiroCodes; gebucht wird erst, wenn der Umsatz auf dem Konto eingeht.
 */
class Ueberweisungsaktion
{
    public static function darf(): bool
    {
        return (bool) auth()->user()?->darf('buchhaltung.schreiben');
    }

    /** Einzelne Überweisung an ein Konto (in der Kontenliste von Person, Gemeinde, Verband usw.) */
    public static function konto(?Model $inhaber): Action
    {
        return Action::make('ueberweisung')->label('Überweisung')->icon(Heroicon::OutlinedBanknotes)->iconButton()
            ->tooltip('Überweisung an dieses Konto erzeugen')
            ->visible(fn (Konto $record): bool => self::darf() && ! $record->barkonto && Iban::gueltig($record->iban))
            ->modalHeading('Überweisung erzeugen')->modalSubmitActionLabel('Erzeugen')->modalWidth('xl')
            ->fillForm(fn (Konto $record): array => self::vorbelegung() + [
                'empfaenger' => Ueberweisungen::kontoinhaber($record, $inhaber instanceof Person ? $inhaber : null)
                    ?: (method_exists($inhaber, 'protokollhinweis') ? $inhaber->protokollhinweis() : ''),
            ])
            ->schema([
                TextInput::make('empfaenger')->label('Empfänger')->required()->maxLength(70),
                TextInput::make('betrag')->label('Betrag in €')->required()->numeric()->minValue(0.01)->maxValue(999999999.99)->step(0.01),
                TextInput::make('zweck')->label('Verwendungszweck')->required()->maxLength(140),
                ...self::ausgabefelder(),
            ])
            ->action(function (Konto $record, array $data): ?StreamedResponse {
                try {
                    $ueberweisung = new Ueberweisung((string) $data['empfaenger'], (string) $record->iban, Ueberweisungen::bic($record),
                        round((float) $data['betrag'], 2), (string) $data['zweck']);
                } catch (InvalidArgumentException $e) {
                    Notification::make()->danger()->title('Keine Überweisung erzeugt')->body($e->getMessage())->send();

                    return null;
                }

                return self::ausgeben([$ueberweisung], $data, 'Überweisung');
            });
    }

    /** Rückzahlungen für die ausgewählten Anmeldungen (Offene Vorgänge, Reiter „Offene Rückzahlungen“) */
    public static function rueckzahlungen(): BulkAction
    {
        return BulkAction::make('rueckzahlungUeberweisen')->label('Rückzahlungen überweisen')->icon(Heroicon::OutlinedBanknotes)
            ->visible(fn (): bool => self::darf())
            ->modalHeading('Rückzahlungen überweisen')->modalSubmitActionLabel('Erzeugen')->modalWidth('xl')
            ->modalDescription('Überwiesen wird das Guthaben auf das aktuelle Konto des Teilnehmers. Anmeldungen ohne Konto mit gültiger IBAN werden übersprungen. '
                .'Die Rückzahlung wird gebucht, wenn der Umsatz auf dem Konto erscheint.')
            ->fillForm(fn (): array => self::vorbelegung() + ['zweck' => Ueberweisungen::VERWENDUNGSZWECK_RUECKZAHLUNG])
            ->schema([
                TextInput::make('zweck')->label('Verwendungszweck')->required()->maxLength(140)
                    ->helperText('Platzhalter: {Freizeit}, {Teilnehmer}'),
                ...self::ausgabefelder(),
            ])
            ->action(function (Collection $records, array $data): ?StreamedResponse {
                $records->loadMissing(['person', 'freizeit']);
                [$ueberweisungen, $hinweise] = Ueberweisungen::rueckzahlungen($records, (string) $data['zweck']);
                if ($hinweise !== []) {
                    Notification::make()->warning()->persistent()->title(count($hinweise).' Anmeldungen übersprungen')
                        ->body(implode("\n", $hinweise))->send();
                }
                if ($ueberweisungen === []) {
                    return null;
                }

                return self::ausgeben($ueberweisungen, $data, 'Rückzahlungen');
            })
            ->deselectRecordsAfterCompletion();
    }

    /** @return array<string, mixed> */
    private static function vorbelegung(): array
    {
        return ['ausgabe' => 'sepa', 'absender' => Konto::standardkonto()?->id, 'ausfuehrung' => today()->toDateString()];
    }

    /** @return list<Component|Field> */
    private static function ausgabefelder(): array
    {
        $sepa = fn (Get $get): bool => $get('ausgabe') === 'sepa';

        return [
            ToggleButtons::make('ausgabe')->label('Ausgabe')->required()->live()->options(Ueberweisungen::AUSGABEN)
                ->icons(['sepa' => Heroicon::OutlinedDocumentArrowDown, 'girocode' => Heroicon::OutlinedQrCode]),
            Select::make('absender')->label('Von Konto')->native(false)->options(fn (): array => Konto::zahlungskontenAuswahl())
                ->required($sepa)->visible($sepa),
            DatePicker::make('ausfuehrung')->label('Ausführen am')->minDate(today())->required($sepa)->visible($sepa),
        ];
    }

    /** @param  list<Ueberweisung>  $ueberweisungen */
    private static function ausgeben(array $ueberweisungen, array $data, string $anlass): ?StreamedResponse
    {
        if ($data['ausgabe'] === 'girocode') {
            $inhalt = Ueberweisungen::pdf($ueberweisungen, $anlass);
            $mime = 'application/pdf';
        } else {
            $absender = Konto::query()->find($data['absender'] ?? null);
            try {
                if ($absender === null) {
                    throw new InvalidArgumentException('Bitte das Konto angeben, von dem überwiesen wird.');
                }
                $inhalt = Ueberweisungen::sepa($absender, $ueberweisungen, Carbon::parse($data['ausfuehrung'] ?? today()));
            } catch (InvalidArgumentException $e) {
                Notification::make()->danger()->title('Keine SEPA-Datei erzeugt')->body($e->getMessage())->send();

                return null;
            }
            $mime = 'application/xml';
        }
        Notification::make()->success()->title(count($ueberweisungen) === 1 ? 'Überweisung erzeugt' : count($ueberweisungen).' Überweisungen erzeugt')
            ->body($data['ausgabe'] === 'sepa' ? 'Die Datei im Onlinebanking hochladen und dort freigeben.' : null)->send();

        return response()->streamDownload(fn () => print ($inhalt), Ueberweisungen::dateiname($data['ausgabe'], $anlass), ['Content-Type' => $mime]);
    }
}
