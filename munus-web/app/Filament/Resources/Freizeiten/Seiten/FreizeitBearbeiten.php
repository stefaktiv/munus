<?php

namespace App\Filament\Resources\Freizeiten\Seiten;

use App\Filament\Buchhaltung\Loeschsperre;
use App\Filament\Kontaktdaten\MitKontaktdatenReitern;
use App\Filament\Resources\Freizeiten\Aktionen;
use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Freizeiten\Widgets\Belegung;
use App\Filament\Versand\Sofortversand;
use App\Listen\Ausgabe;
use App\Listen\Freizeitliste;
use App\Listen\TeilnehmerlisteGruppenanmeldung;
use App\Models\Freizeit;
use App\Online\Hochladen;
use App\Online\OnlineFehler;
use App\Online\Verbindung;
use App\Qr\QrCode;
use App\Versand\Freizeitmail;
use App\Versand\Serienmail;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Actions\RestoreAction;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\MarkdownEditor;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\ToggleButtons;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\EditRecord;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;

class FreizeitBearbeiten extends EditRecord
{
    use MitKontaktdatenReitern;

    protected static string $resource = FreizeitResource::class;

    protected function getHeaderWidgets(): array
    {
        return [Belegung::class];
    }

    protected function getHeaderActions(): array
    {
        return [self::listenAktion(), self::mailAktion(), self::gruppenmailAktion(), Aktionen::gruppe(), self::onlineAktion(), self::offlineAktion(), self::qrAktion(),
            DeleteAction::make()->before(fn (DeleteAction $action, Freizeit $record) => Loeschsperre::pruefen($action, $record)),
            RestoreAction::make()];
    }

    /** Freizeit in die Onlinekomponente laden oder dort aktualisieren (vorher wird gespeichert). */
    public static function onlineAktion(): Action
    {
        return Action::make('online')->icon(Heroicon::OutlinedGlobeAlt)->color('gray')
            ->label(fn (Freizeit $record): string => $record->online ? 'Online aktualisieren' : 'Online stellen')
            ->visible(fn (Freizeit $record): bool => Verbindung::eingerichtet() && ! $record->trashed()
                && (bool) auth()->user()?->darf('online.verwalten'))
            ->requiresConfirmation()
            ->modalHeading(fn (Freizeit $record): string => $record->online ? 'Freizeit online aktualisieren' : 'Freizeit online stellen')
            ->modalDescription('Die Freizeit wird gespeichert und mit Optionen, Gruppen, weiteren Veranstaltern und Dokumenten in die Onlinekomponente geladen. Was dort bisher zu dieser Freizeit hinterlegt war, wird ersetzt; online erfasste Anmeldungen bleiben erhalten.')
            ->modalSubmitActionLabel('Hochladen')
            ->action(function (Freizeit $record, EditRecord $livewire): void {
                $livewire->save(shouldRedirect: false, shouldSendSavedNotification: false);
                try {
                    $anzahl = app(Hochladen::class)->freizeit($record->refresh());
                    Notification::make()->title('Die Freizeit ist online')->success()
                        ->body($anzahl.' Einträge übertragen. Anmeldeformular: '.Hochladen::anmeldeadresse($record))->send();
                } catch (OnlineFehler $e) {
                    Notification::make()->title('Hochladen fehlgeschlagen')->body($e->getMessage())->danger()->persistent()->send();
                }
                $livewire->refreshFormData(['online', 'online_am']);
            });
    }

    public static function offlineAktion(): Action
    {
        return Action::make('offline')->label('Online entfernen')->icon(Heroicon::OutlinedNoSymbol)->color('gray')
            ->visible(fn (Freizeit $record): bool => $record->online && Verbindung::eingerichtet()
                && (bool) auth()->user()?->darf('online.verwalten'))
            ->requiresConfirmation()->modalHeading('Freizeit aus der Onlinekomponente entfernen')
            ->modalDescription('Danach sind keine Anmeldungen über das Formular mehr möglich. Noch nicht abgeholte Anmeldungen zu dieser Freizeit bleiben online erhalten, bis sie abgeholt sind.')
            ->modalSubmitActionLabel('Entfernen')->modalSubmitAction(fn (Action $a) => $a->color('danger'))
            ->action(function (Freizeit $record, EditRecord $livewire): void {
                try {
                    app(Hochladen::class)->freizeitEntfernen($record);
                    Notification::make()->title('Die Freizeit ist nicht mehr online')->success()->send();
                } catch (OnlineFehler $e) {
                    Notification::make()->title('Entfernen fehlgeschlagen')->body($e->getMessage())->danger()->persistent()->send();
                }
                $livewire->refreshFormData(['online', 'online_am']);
            });
    }

    /**
     * QR-Code des Anmeldeformulars zum Herunterladen, z. B. für Flyer und Plakate (Munus 1:
     * „Link_QR_Code“ und „Link_GA_QR“ im Freizeitmenü). Anmeldungen darüber tragen die Quelle „qr“.
     */
    public static function qrAktion(): Action
    {
        $adresse = fn (Freizeit $record, ?string $link): ?string => Hochladen::qrAdresse($record, $link === 'gruppenanmeldung');

        return Action::make('qrcode')->label('QR-Code')->icon(Heroicon::OutlinedQrCode)->color('gray')
            ->visible(fn (Freizeit $record): bool => ! $record->trashed() && Hochladen::qrAdresse($record) !== null)
            ->modalHeading('QR-Code des Anmeldeformulars')->modalSubmitActionLabel('Herunterladen')->modalWidth('lg')
            ->fillForm(['link' => 'anmeldung', 'format' => QrCode::pngMoeglich() ? 'png' : 'svg'])
            ->schema([
                ToggleButtons::make('link')->label('Formular')->required()->inline()->live()
                    ->options(fn (Freizeit $record): array => ['anmeldung' => 'Anmeldung']
                        + ($record->online_gruppenanmeldung && Hochladen::qrAdresse($record, true) !== null ? ['gruppenanmeldung' => 'Gruppenanmeldung'] : [])),
                ToggleButtons::make('format')->label('Format')->required()->inline()
                    ->options(QrCode::pngMoeglich() ? QrCode::FORMATE : ['svg' => QrCode::FORMATE['svg']]),
                TextEntry::make('vorschau')->hiddenLabel()->html()
                    ->state(function (Freizeit $record, Get $get) use ($adresse): HtmlString {
                        $ziel = $adresse($record, $get('link'));
                        if ($ziel === null) {
                            return new HtmlString('');
                        }

                        return new HtmlString('<img src="'.e(QrCode::datenUrl($ziel)).'" alt="QR-Code" style="width:12rem;height:12rem">'
                            .'<div style="word-break:break-all;font-size:0.8rem">'.e($ziel).'</div>');
                    }),
            ])
            ->action(function (array $data, Freizeit $record) use ($adresse): StreamedResponse {
                $ziel = $adresse($record, $data['link']);
                abort_if($ziel === null, 422);
                $png = $data['format'] === 'png' && QrCode::pngMoeglich();
                $inhalt = $png ? QrCode::png($ziel) : QrCode::svg($ziel);
                $dateiname = 'QR-Code '.($data['link'] === 'gruppenanmeldung' ? 'Gruppenanmeldung' : 'Anmeldung').' '.$record->id.($png ? '.png' : '.svg');

                return response()->streamDownload(fn () => print ($inhalt), $dateiname, ['Content-Type' => $png ? 'image/png' : 'image/svg+xml']);
            });
    }

    /** Listen zur Freizeit wie im Freizeitmenü von Munus 1: PDF, Excel, Rohdaten oder Word. */
    public static function listenAktion(): Action
    {
        return Action::make('listen')->label('Listen')->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')
            ->modalHeading('Liste erstellen')->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->schema([
                Select::make('liste')->label('Liste')->required()->native(false)->searchable()
                    ->options(fn (): array => Freizeitliste::auswahl(auth()->user()))->live(),
                // Zusätzliche Angabe einiger Listen, z. B. die Qualifikationsart (Liste 59)
                Select::make('wert_auswahl')->native(false)->searchable()
                    ->label(fn (Get $get): ?string => self::wertfeld($get)['bezeichnung'] ?? null)
                    ->options(fn (Get $get): array => self::wertfeld($get)['optionen'] ?? [])
                    ->required(fn (Get $get): bool => self::wertfeld($get)['pflicht'] ?? false)
                    ->visible(fn (Get $get): bool => (self::wertfeld($get)['optionen'] ?? null) !== null),
                TextInput::make('wert_text')->maxLength(100)
                    ->label(fn (Get $get): ?string => self::wertfeld($get)['bezeichnung'] ?? null)
                    ->required(fn (Get $get): bool => self::wertfeld($get)['pflicht'] ?? false)
                    ->visible(fn (Get $get): bool => ($feld = self::wertfeld($get)) !== null && $feld['optionen'] === null),
                ToggleButtons::make('format')->label('Ausgabe')->required()->inline()->default('pdf')
                    ->options(Ausgabe::FORMATE)
                    ->icons(['pdf' => Heroicon::OutlinedDocumentText,
                        'xlsx' => Heroicon::OutlinedTableCells, 'rohdaten' => Heroicon::OutlinedCircleStack, 'docx' => Heroicon::OutlinedDocument]),
            ])
            ->action(function (array $data, EditRecord $livewire): StreamedResponse {
                $klasse = Freizeitliste::klasse($data['liste']);
                abort_unless($klasse !== null && $klasse::erlaubt(auth()->user()), 403);
                $freizeit = $livewire->getRecord();
                $wert = Freizeitliste::wertPruefen($klasse, $data['wert_auswahl'] ?? $data['wert_text'] ?? null);
                abort_if($wert === false, 422);

                [$inhalt, $dateiname, $mime] = Ausgabe::erzeugen(new $klasse($freizeit, $wert), $data['format']);

                return response()->streamDownload(fn () => print ($inhalt), $dateiname, ['Content-Type' => $mime]);
            });
    }

    /**
     * Listen per Mail an die Freizeitleitung (Munus 1: Liste 50 „Infopaket für Freizeitleiter“
     * und der Versand einzelner Listen). Vorausgewählt sind die Freizeitleiter und das Infopaket.
     */
    public static function mailAktion(): Action
    {
        return Action::make('mailFreizeitleitung')->label('Mail an die Freizeitleitung')->icon(Heroicon::OutlinedEnvelope)->color('gray')
            ->modalHeading('Listen per Mail an die Freizeitleitung')->modalSubmitActionLabel('Senden')->modalWidth('3xl')
            ->fillForm(fn (EditRecord $livewire): array => [
                'empfaenger' => Freizeitmail::freizeitleiter($livewire->getRecord()),
                'listen' => Freizeitmail::infopaket(auth()->user()),
                'betreff' => Freizeitmail::betreff($livewire->getRecord()),
                'text' => Freizeitmail::text($livewire->getRecord()),
            ])
            ->schema(fn (EditRecord $livewire): array => [
                CheckboxList::make('empfaenger')->label('Empfänger')->required()
                    ->options(Freizeitmail::empfaengerOptionen($livewire->getRecord()))
                    ->disableOptionWhen(fn (string $label): bool => str_ends_with($label, '– keine E-Mail-Adresse'))
                    ->helperText('Mitarbeiter der Freizeit; vorausgewählt sind die Freizeitleiter.')
                    ->validationMessages(['required' => 'Bitte mindestens einen Empfänger auswählen.']),
                Select::make('listen')->label('Listen (als PDF)')->multiple()->required()->native(false)
                    ->options(Freizeitmail::listenOptionen(auth()->user()))
                    ->helperText('Vorausgewählt ist das Infopaket wie in Munus 1. Leere Listen werden nicht angehängt. '
                        .'Die Anhänge werden nach '.Serienmail::AUFBEWAHRUNG_LISTEN_MONATE.' Monaten aus dem Versandprotokoll gelöscht.')
                    ->validationMessages(['required' => 'Bitte mindestens eine Liste auswählen.']),
                TextInput::make('betreff')->label('Betreff')->required()->maxLength(200),
                MarkdownEditor::make('text')->label('Text')->required()
                    ->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList'], ['undo', 'redo']])
                    ->helperText('{Anrede} wird je Empfänger ersetzt (z. B. „Lieber Max“). Die Signatur aus Ihrem Profil wird angehängt.'),
            ])
            ->action(function (array $data, EditRecord $livewire, Action $action) {
                try {
                    [$versand, $leer] = Freizeitmail::anlegen($livewire->getRecord(), array_map('intval', (array) $data['empfaenger']),
                        array_values((array) $data['listen']), (string) $data['betreff'], (string) $data['text'], auth()->user());
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return null;
                }
                if ($leer !== []) {
                    Notification::make()->warning()->title('Nicht angehängt, weil leer: '.implode(', ', $leer))->persistent()->send();
                }

                return Sofortversand::abschliessen($versand);
            });
    }

    /** Munus 1, Bericht 10: Jeder Gruppenleiter erhält die Teilnehmerliste seiner Gruppe per Mail. */
    public static function gruppenmailAktion(): Action
    {
        return Action::make('mailGruppenleiter')->label('Gruppenlisten an die Gruppenleiter')->icon(Heroicon::OutlinedUserGroup)->color('gray')
            ->visible(fn (EditRecord $livewire): bool => TeilnehmerlisteGruppenanmeldung::erlaubt(auth()->user())
                && Freizeitmail::gruppenMitLeiter($livewire->getRecord()) !== [])
            ->modalHeading('Teilnehmerliste je Gruppe an den Gruppenleiter')->modalSubmitActionLabel('Senden')->modalWidth('3xl')
            ->fillForm(fn (EditRecord $livewire): array => [
                'gruppen' => array_keys(array_filter(Freizeitmail::gruppenMitLeiter($livewire->getRecord()),
                    fn (string $label): bool => ! str_ends_with($label, '(keine E-Mail-Adresse)'))),
                'betreff' => mb_substr('Teilnehmerliste Deiner Gruppe für '.Freizeitmail::bezeichnung($livewire->getRecord()), 0, 200),
                'text' => Freizeitmail::gruppentext($livewire->getRecord()),
            ])
            ->schema(fn (EditRecord $livewire): array => [
                CheckboxList::make('gruppen')->label('Gruppen')->required()
                    ->options(Freizeitmail::gruppenMitLeiter($livewire->getRecord()))
                    ->disableOptionWhen(fn (string $label): bool => str_ends_with($label, '(keine E-Mail-Adresse)'))
                    ->helperText('Jeder Gruppenleiter erhält die Liste seiner Gruppe als PDF; Gruppen ohne Mitglieder entfallen.')
                    ->validationMessages(['required' => 'Bitte mindestens eine Gruppe auswählen.']),
                TextInput::make('betreff')->label('Betreff')->required()->maxLength(200),
                MarkdownEditor::make('text')->label('Text')->required()
                    ->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList'], ['undo', 'redo']])
                    ->helperText('{Anrede} wird je Empfänger ersetzt (z. B. „Lieber Max“). Die Signatur aus Ihrem Profil wird angehängt.'),
            ])
            ->action(function (array $data, EditRecord $livewire, Action $action) {
                try {
                    $versand = Freizeitmail::gruppenlisten($livewire->getRecord(), array_map('intval', (array) $data['gruppen']),
                        (string) $data['betreff'], (string) $data['text'], auth()->user());
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return null;
                }

                return Sofortversand::abschliessen($versand);
            });
    }

    /** Angabe, die die gewählte Liste verlangt. @return array{bezeichnung: string, optionen: array<string, string>|null, pflicht: bool}|null */
    private static function wertfeld(Get $get): ?array
    {
        $klasse = Freizeitliste::klasse((string) $get('liste'));

        return $klasse ? $klasse::wertfeld() : null;
    }
}
