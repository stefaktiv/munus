<?php

namespace App\Filament\Pages;

use App\Filament\Resources\Mailversaende\MailversandResource;
use App\Filament\Versand\Empfaengerfelder;
use App\Models\Benutzer;
use App\Versand\Empfaenger;
use App\Versand\Empfaengerauswahl;
use App\Versand\Serienmail as Versand;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\MarkdownEditor;
use Filament\Forms\Components\TextInput;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Collection;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use Livewire\Features\SupportFileUploads\TemporaryUploadedFile;
use Symfony\Component\HttpFoundation\StreamedResponse;
use UnitEnum;

/**
 * Serienmail (Munus 1: Newsletter-Modul): Empfänger wählen, Betreff und Text mit Platzhaltern,
 * Anhänge, Vorschau, Testmail an sich selbst, dann Einzelversand an alle mit E-Mail-Adresse.
 * Recht „Newsletter und Versand“.
 *
 * @property-read Schema $form
 */
class Serienmail extends Page
{
    protected static ?string $title = 'Serienmail';

    protected static ?string $slug = 'versand/serienmail';

    protected static string|UnitEnum|null $navigationGroup = 'Versand';

    protected static ?int $navigationSort = 10;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedEnvelope;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('newsletter.versenden');
    }

    public function mount(): void
    {
        $personen = request()->boolean('auswahl') ? (array) session(Empfaengerauswahl::SITZUNG, []) : [];
        $this->form->fill(['kreis' => $personen !== [] ? 'personen' : null, 'personen' => $personen,
            'newslettersperre' => false, 'monat' => now()->month, 'anhaenge' => []]);
    }

    public function form(Schema $schema): Schema
    {
        return $schema->statePath('data')->components([
            Section::make('Empfänger')->columns(2)->schema([
                ...Empfaengerfelder::felder('Als Newsletter senden: E-Mail-Adressen mit Newslettersperre auslassen, Abmeldelink anfügen', true),
                TextEntry::make('vorschau')->label('Ausgewählt')->columnSpanFull()
                    ->state(fn (Get $get): string => self::vorschau(Empfaengerfelder::liste($get)))
                    ->hintActions([Action::make('etiketten')->label('Ohne E-Mail-Adresse als Etiketten drucken')->icon(Heroicon::OutlinedPrinter)
                        ->visible(fn (Get $get): bool => Drucken::canAccess()
                            && Empfaengerfelder::liste($get)->contains(fn (Empfaenger $e) => blank($e->email) && $e->typ === 'person'))
                        ->action(function (Get $get) {
                            session([Empfaengerauswahl::SITZUNG => Empfaengerfelder::liste($get)
                                ->filter(fn (Empfaenger $e) => blank($e->email) && $e->typ === 'person')->map(fn (Empfaenger $e) => $e->id)->values()->all()]);

                            return redirect(Drucken::getUrl(['auswahl' => 1]));
                        }),
                        Action::make('csv')->label('E-Mail-Adressen als CSV')->icon(Heroicon::OutlinedArrowDownTray)
                            ->tooltip('Für ein Newsletterprogramm: E-Mail-Adresse, Anrede, Vorname, Nachname, Gemeinde')
                            ->visible(fn (Get $get): bool => (bool) auth()->user()?->darf('adressen.exportieren')
                                && Empfaengerfelder::liste($get)->contains(fn (Empfaenger $e) => filled($e->email)))
                            ->action(fn (Get $get): StreamedResponse => self::csv(Empfaengerfelder::liste($get))),
                    ]),
            ]),
            Section::make('Nachricht')->schema([
                TextInput::make('betreff')->label('Betreff')->required()->maxLength(200),
                MarkdownEditor::make('text')->label('Text')->required()
                    ->toolbarButtons([['bold', 'italic', 'link'], ['bulletList', 'orderedList'], ['undo', 'redo']])
                    ->helperText('Platzhalter: {Anrede} (z. B. „Lieber Max“, „Liebe Erika“, sonst „Hallo …“), {Vorname}, {Nachname}, {Name}, {Freizeit}. '
                        .'Die Signatur aus Ihrem Profil wird angehängt.'),
                FileUpload::make('anhaenge')->label('Anhänge')->multiple()->storeFiles(false)->maxSize(10240)
                    ->helperText('Zusammen höchstens 10 MB.'),
            ]),
        ]);
    }

    /**
     * Empfänger mit E-Mail-Adresse als CSV (Semikolon, UTF-8 mit BOM) für ein Newsletterprogramm
     * (Munus 1: Bericht „Newsletter Export“); jede Adresse nur einmal.
     *
     * @param  Collection<int, Empfaenger>  $liste
     */
    public static function csv(Collection $liste): StreamedResponse
    {
        $zeilen = $liste->filter(fn (Empfaenger $e) => filled($e->email))
            ->unique(fn (Empfaenger $e): string => mb_strtolower((string) $e->email))->values();

        return response()->streamDownload(function () use ($zeilen): void {
            $handle = fopen('php://output', 'w');
            fwrite($handle, "\u{FEFF}");
            fputcsv($handle, ['E-Mail-Adresse', 'Anrede', 'Vorname', 'Nachname', 'Name', 'Gemeinde'], ';', '"', '');
            foreach ($zeilen as $e) {
                fputcsv($handle, [$e->email, $e->anrede(), $e->vorname, $e->nachname, $e->name, $e->gemeinde], ';', '"', '');
            }
            fclose($handle);
        }, 'mailadressen-'.now()->format('Y-m-d').'.csv', ['Content-Type' => 'text/csv; charset=UTF-8']);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('absenden')
                ->footer([
                    Actions::make([
                        Action::make('vorschauZeigen')->label('Vorschau')->icon(Heroicon::OutlinedEye)->color('gray')
                            ->modalHeading('Vorschau mit dem ersten Empfänger')->modalSubmitAction(false)->modalCancelActionLabel('Schließen')
                            ->modalContent(fn (): HtmlString => $this->vorschauHtml()),
                        Action::make('testmail')->label('Testmail an mich')->icon(Heroicon::OutlinedBeaker)->color('gray')
                            ->action(fn () => $this->testmail()),
                        Action::make('senden')->label('Senden')->icon(Heroicon::OutlinedPaperAirplane)
                            ->requiresConfirmation()->modalHeading('Serienmail senden')
                            ->modalDescription(fn (): string => 'Die Mail geht einzeln an '.$this->mitMail()->count()
                                .' Empfänger. Bitte die Seite danach geöffnet lassen, bis der Versand fertig ist.')
                            ->modalSubmitActionLabel('Jetzt senden')
                            ->action(fn () => $this->senden()),
                    ]),
                ]),
        ]);
    }

    /** Enter im Formular sendet nicht: dafür gibt es die Schaltfläche mit Rückfrage. */
    public function absenden(): void {}

    /** @return Collection<int, Empfaenger> */
    private function mitMail(): Collection
    {
        return blank($this->data['kreis'] ?? null) ? collect()
            : Empfaengerauswahl::empfaenger($this->auswahl())->filter(fn (Empfaenger $e) => filled($e->email))->values();
    }

    /** @return array<string, mixed> */
    private function auswahl(): array
    {
        return array_intersect_key($this->data ?? [], array_flip(Empfaengerfelder::FELDER));
    }

    /** @return list<array{name: string, mime: string, daten: string}> */
    private function dateien(): array
    {
        return array_values(array_map(fn (TemporaryUploadedFile $d): array => ['name' => $d->getClientOriginalName(),
            'mime' => $d->getMimeType() ?: 'application/octet-stream', 'daten' => (string) $d->get()],
            array_filter((array) ($this->data['anhaenge'] ?? []), fn ($d) => $d instanceof TemporaryUploadedFile)));
    }

    private function benutzer(): Benutzer
    {
        /** @var Benutzer */
        return auth()->user();
    }

    public function vorschauHtml(): HtmlString
    {
        $erster = $this->mitMail()->first();
        [$betreff, $html] = Versand::inhalt((string) ($this->data['betreff'] ?? ''), (string) ($this->data['text'] ?? ''),
            $this->benutzer()->signatur, $erster?->platzhalter() ?? [],
            Empfaengerauswahl::istNewsletter($this->auswahl()) ? ($erster?->email ?? $this->benutzer()->emailadresse) : null);
        $an = $erster ? e($erster->name.' <'.$erster->email.'>') : 'kein Empfänger mit E-Mail-Adresse';

        return new HtmlString('<div class="text-sm"><p><strong>An:</strong> '.$an.'<br><strong>Betreff:</strong> '.e($betreff).'</p>'
            .'<hr style="margin:.75rem 0"><div class="prose max-w-none dark:prose-invert">'.$html.'</div></div>');
    }

    public function testmail(): void
    {
        try {
            Versand::testmail((string) ($this->data['betreff'] ?? ''), (string) ($this->data['text'] ?? ''), $this->dateien(),
                $this->mitMail()->first(), $this->benutzer(), Empfaengerauswahl::istNewsletter($this->auswahl()));
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();

            return;
        }
        Notification::make()->success()->title('Testmail an '.(Versand::umleitung() ?? $this->benutzer()->emailadresse).' gesendet.')->send();
    }

    public function senden(): mixed
    {
        $this->form->validate();
        try {
            $versand = Versand::anlegen($this->auswahl(), (string) $this->data['betreff'], (string) $this->data['text'], $this->dateien(), $this->benutzer());
        } catch (ValidationException $fehler) {
            Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();

            return null;
        }

        return redirect(MailversandResource::getUrl('ansehen', ['record' => $versand, 'senden' => 1]));
    }

    /** @param  Collection<int, Empfaenger>  $liste */
    public static function vorschau(Collection $liste): string
    {
        if ($liste->isEmpty()) {
            return 'Keine Empfänger.';
        }
        $ohne = $liste->filter(fn (Empfaenger $e) => blank($e->email));
        $doppelt = $liste->count() - $ohne->count() - $liste->filter(fn (Empfaenger $e) => filled($e->email))
            ->unique(fn (Empfaenger $e) => mb_strtolower((string) $e->email))->count();
        $text = ($liste->count() - $ohne->count()).' Empfänger mit E-Mail-Adresse';
        if ($doppelt > 0) {
            $text .= " (davon {$doppelt} mit schon vorkommender E-Mail-Adresse; jede Adresse erhält die Mail nur einmal)";
        }
        if ($ohne->isNotEmpty()) {
            $text .= ', '.$ohne->count().' ohne E-Mail-Adresse: '.$ohne->take(10)->map(fn (Empfaenger $e) => $e->name)->implode(', ')
                .($ohne->count() > 10 ? ' …' : '');
        }

        return $text.'.';
    }
}
