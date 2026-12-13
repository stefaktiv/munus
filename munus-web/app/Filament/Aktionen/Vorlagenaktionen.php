<?php

namespace App\Filament\Aktionen;

use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Person;
use App\Models\Wordvorlage;
use App\Versand\Empfaengerauswahl;
use App\Vorlagen\Belegaufkleber;
use App\Vorlagen\Fahrtkostenabrechnung;
use App\Vorlagen\Formbrief;
use App\Vorlagen\Platzhalter;
use App\Vorlagen\Worddokument;
use Filament\Actions\Action;
use Filament\Actions\ActionGroup;
use Filament\Actions\BulkAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Fieldset;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;
use InvalidArgumentException;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Vorlagen (Munus 1: Formbrief, Wordvorlagen, Fahrtkostenabrechnung, Belegaufkleber):
 * Schreiben an eine Person, Wordvorlagen zu Anmeldungen und Belegaufkleber zu Buchungen.
 */
class Vorlagenaktionen
{
    /** Menü „Schreiben“ auf der Seite einer Person */
    public static function person(): ActionGroup
    {
        return ActionGroup::make([self::formbrief(), self::fahrtkosten(), self::wordvorlagePerson()])
            ->label('Schreiben')->icon(Heroicon::OutlinedEnvelope)->button()->color('gray');
    }

    public static function formbrief(): Action
    {
        return Action::make('formbrief')->label('Brief')->icon(Heroicon::OutlinedDocumentText)
            ->modalHeading('Brief schreiben')->modalSubmitActionLabel('Erstellen')->modalWidth('2xl')
            ->fillForm(fn (Person $record): array => ['anrede' => Empfaengerauswahl::person($record)->anrede().',', 'gruss' => 'Viele Grüße'])
            ->schema([
                TextInput::make('betreff')->label('Betreff')->required()->maxLength(150),
                TextInput::make('anrede')->label('Anrede')->maxLength(100),
                Textarea::make('text')->label('Text')->required()->rows(10)->helperText('Absätze durch eine Leerzeile trennen.'),
                TextInput::make('gruss')->label('Grußformel')->maxLength(100),
                Fieldset::make('GiroCode für eine Zahlung an den Verband (freiwillig)')->columns(2)->schema([
                    TextInput::make('betrag')->label('Betrag in €')->numeric()->minValue(0.01)->maxValue(999999.99)->step(0.01),
                    TextInput::make('zweck')->label('Verwendungszweck')->maxLength(140),
                ]),
                Select::make('wordvorlage')->label('Ausgabe')->native(false)->placeholder('PDF')
                    ->options(fn (): array => Wordvorlage::auswahl('person'))
                    ->helperText('Mit einer Wordvorlage entsteht ein Word-Dokument; Betreff und Text stehen dort in ${Betreff} und ${Text}.')
                    ->visible(fn (): bool => Wordvorlage::auswahl('person') !== []),
            ])
            ->action(function (Person $record, array $data): ?StreamedResponse {
                $benutzer = self::benutzer();
                if (filled($data['wordvorlage'] ?? null)) {
                    return self::wordPerson($record, (int) $data['wordvorlage'], [
                        'Betreff' => (string) $data['betreff'], 'Text' => (string) $data['text'],
                    ]);
                }
                $inhalt = Formbrief::pdf($record, $benutzer, $data);

                return response()->streamDownload(fn () => print ($inhalt), Formbrief::dateiname($record, (string) $data['betreff']), ['Content-Type' => 'application/pdf']);
            });
    }

    public static function fahrtkosten(): Action
    {
        return Action::make('fahrtkosten')->label('Fahrtkostenabrechnung')->icon(Heroicon::OutlinedTruck)
            ->modalHeading('Fahrtkostenabrechnung')->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->modalDescription('Formular mit Name, Anschrift und Bankverbindung; Fahrten und Auslagen trägt die Person ein.')
            ->fillForm(['kilometersatz' => Fahrtkostenabrechnung::KILOMETERSATZ])
            ->schema([
                TextInput::make('anlass')->label('Anlass')->maxLength(150)->placeholder('z. B. Vorbereitungstreffen Sommerfreizeit'),
                TextInput::make('kilometersatz')->label('Kilometersatz in €')->numeric()->required()->minValue(0)->maxValue(5)->step(0.01),
            ])
            ->action(function (Person $record, array $data): StreamedResponse {
                $inhalt = Fahrtkostenabrechnung::pdf($record, $data['anlass'] ?? null, (float) $data['kilometersatz']);

                return response()->streamDownload(fn () => print ($inhalt), Fahrtkostenabrechnung::dateiname($record), ['Content-Type' => 'application/pdf']);
            });
    }

    public static function wordvorlagePerson(): Action
    {
        return Action::make('wordvorlage')->label('Wordvorlage ausfüllen')->icon(Heroicon::OutlinedDocument)
            ->visible(fn (): bool => Wordvorlage::auswahl('person') !== [])
            ->modalHeading('Wordvorlage ausfüllen')->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->schema([
                Select::make('vorlage')->label('Vorlage')->required()->native(false)->options(fn (): array => Wordvorlage::auswahl('person')),
            ])
            ->action(fn (Person $record, array $data): ?StreamedResponse => self::wordPerson($record, (int) $data['vorlage']));
    }

    /** Wordvorlage für die ausgewählten Anmeldungen einer Freizeit (z. B. Freizeitticket) */
    public static function anmeldungen(Freizeit $freizeit): BulkAction
    {
        return BulkAction::make('wordvorlage')->label('Wordvorlage ausfüllen')->icon(Heroicon::OutlinedDocument)
            ->visible(fn (): bool => Wordvorlage::auswahl('anmeldung', $freizeit->id) !== [])
            ->modalHeading('Wordvorlage ausfüllen')->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->modalDescription('Je Anmeldung ein Word-Dokument; bei mehreren als ZIP-Datei.')
            ->schema([
                Select::make('vorlage')->label('Vorlage')->required()->native(false)
                    ->options(fn (): array => Wordvorlage::auswahl('anmeldung', $freizeit->id)),
            ])
            ->action(function (Collection $records, array $data) use ($freizeit): ?StreamedResponse {
                $vorlage = Wordvorlage::query()->where('art', 'anmeldung')->find((int) $data['vorlage']);
                if ($vorlage === null || ($vorlage->freizeit_id !== null && $vorlage->freizeit_id !== $freizeit->id)) {
                    return null;
                }
                $benutzer = self::benutzer();
                $dokumente = [];
                try {
                    foreach ($records->loadMissing(['person', 'freizeit', 'ressourcen']) as $anmeldung) {
                        /** @var Anmeldung $anmeldung */
                        $name = Worddokument::dateiname($vorlage->bezeichnung, trim($anmeldung->person->vorname.' '.$anmeldung->person->nachname).' '.$anmeldung->id);
                        $dokumente[$name] = Worddokument::fuellen($vorlage, Platzhalter::anmeldung($anmeldung, $benutzer));
                    }
                } catch (InvalidArgumentException $e) {
                    Notification::make()->danger()->title('Nicht erstellt')->body($e->getMessage())->send();

                    return null;
                }
                if (count($dokumente) === 1) {
                    $inhalt = reset($dokumente);

                    return response()->streamDownload(fn () => print ($inhalt), (string) array_key_first($dokumente), ['Content-Type' => Wordvorlage::MIME]);
                }
                $zip = Worddokument::zip($dokumente);

                return response()->streamDownload(fn () => print ($zip), Str::slug($vorlage->bezeichnung.' '.count($dokumente).' Anmeldungen', '-', 'de').'.zip',
                    ['Content-Type' => 'application/zip']);
            })
            ->deselectRecordsAfterCompletion();
    }

    public static function belegaufkleber(): Action
    {
        return Action::make('belegaufkleber')->label('Belegaufkleber')->icon(Heroicon::OutlinedTag)->iconButton()->color('gray')
            ->tooltip('Belegaufkleber (PDF, 62 × 29 mm)')
            ->action(fn (Buchung $record): StreamedResponse => self::aufkleber(collect([$record])));
    }

    public static function belegaufkleberSammel(): BulkAction
    {
        return BulkAction::make('belegaufkleber')->label('Belegaufkleber')->icon(Heroicon::OutlinedTag)
            ->action(fn (Collection $records): StreamedResponse => self::aufkleber($records))
            ->deselectRecordsAfterCompletion();
    }

    /** @param  Collection<int, Buchung>  $buchungen */
    private static function aufkleber(Collection $buchungen): StreamedResponse
    {
        $inhalt = Belegaufkleber::pdf($buchungen);

        return response()->streamDownload(fn () => print ($inhalt), Belegaufkleber::dateiname($buchungen), ['Content-Type' => 'application/pdf']);
    }

    /** @param  array<string, string>  $zusatz */
    private static function wordPerson(Person $person, int $vorlageId, array $zusatz = []): ?StreamedResponse
    {
        $vorlage = Wordvorlage::query()->where('art', 'person')->find($vorlageId);
        if ($vorlage === null) {
            return null;
        }
        try {
            $inhalt = Worddokument::fuellen($vorlage, [...Platzhalter::person($person, self::benutzer()), ...$zusatz]);
        } catch (InvalidArgumentException $e) {
            Notification::make()->danger()->title('Nicht erstellt')->body($e->getMessage())->send();

            return null;
        }

        return response()->streamDownload(fn () => print ($inhalt), Worddokument::dateiname($vorlage->bezeichnung, $person->vorname.' '.$person->nachname),
            ['Content-Type' => Wordvorlage::MIME]);
    }

    private static function benutzer(): Benutzer
    {
        /** @var Benutzer */
        return auth()->user();
    }
}
