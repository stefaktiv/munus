<?php

namespace App\Filament\Pages\Auth;

use App\Models\Benutzer;
use App\Models\Zugangsschluessel;
use App\Rules\Mailadresse;
use App\Sicherheit\Passkeys;
use App\Versand\Fuehrungszeugnisanforderung;
use Closure;
use Filament\Actions\Action;
use Filament\Auth\Pages\EditProfile;
use Filament\Facades\Filament;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\Flex;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\View;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use Livewire\Features\SupportFileUploads\TemporaryUploadedFile;
use SensitiveParameter;

/**
 * Eigenes Profil: Name, E-Mail-Adresse, Signatur für Serienmails, Funktion und Unterschrift für
 * Anschreiben und Kennwort, dazu die Passkeys. Muss der Benutzer sein Kennwort ändern
 * (Startkennwort), ist das Kennwortfeld Pflicht und darf nicht dem bisherigen entsprechen.
 */
class Profil extends EditProfile
{
    /** Optionen für einen neuen Passkey, sobald das Kennwort bestätigt ist */
    public ?string $passkeyOptionen = null;

    public function content(Schema $schema): Schema
    {
        return $schema->components([$this->getFormContentComponent(), $this->passkeyBereich()]);
    }

    /** Bereich „Passkeys“: Liste, Hinzufügen (nach Bestätigung des Kennworts), Umbenennen, Entfernen */
    private function passkeyBereich(): Section
    {
        $zeilen = $this->benutzer()->zugangsschluessel()->get()->map(fn (Zugangsschluessel $z): Flex => Flex::make([
            Text::make($z->bezeichnung)->weight('medium'),
            Text::make('angelegt am '.$z->angelegt_am?->format('d.m.Y').' · '
                .($z->zuletzt_genutzt_am ? 'zuletzt genutzt am '.$z->zuletzt_genutzt_am->format('d.m.Y H:i') : 'noch nicht genutzt'))->color('gray')->grow(),
            Actions::make([
                Action::make('passkeyUmbenennen'.$z->id)->label('Umbenennen')->icon(Heroicon::OutlinedPencilSquare)->iconButton()->color('gray')
                    ->modalHeading('Passkey umbenennen')->fillForm(['bezeichnung' => $z->bezeichnung])
                    ->schema([TextInput::make('bezeichnung')->label('Bezeichnung')->required()->maxLength(100)])
                    ->action(fn (array $data) => $this->eigenerPasskey($z->id)->update(['bezeichnung' => $data['bezeichnung']])),
                Action::make('passkeyEntfernen'.$z->id)->label('Entfernen')->icon(Heroicon::OutlinedTrash)->iconButton()->color('danger')
                    ->requiresConfirmation()->modalHeading('Passkey „'.$z->bezeichnung.'“ entfernen')
                    ->modalDescription('Mit diesem Gerät ist dann keine Anmeldung ohne Kennwort mehr möglich. Den Passkey auf dem Gerät selbst können Sie in dessen Einstellungen löschen.')
                    ->action(fn () => $this->eigenerPasskey($z->id)->delete()),
            ])->key('passkey_'.$z->id),
        ])->verticallyAlignCenter())->all();

        return Section::make('Passkeys')
            ->description('Mit einem Passkey melden Sie sich ohne Kennwort an: über Windows Hello, den Fingerabdruck am Laptop oder Ihr Handy. '
                .'Munus speichert dabei nur einen öffentlichen Schlüssel; Fingerabdruck und Gesicht verlassen Ihr Gerät nie. '
                .'Das Kennwort bleibt für andere Rechner gültig.')
            ->schema([
                ...($zeilen ?: [Text::make('Noch kein Passkey hinterlegt.')->color('gray')]),
                View::make('filament.passkeys.anlegen')->visible(fn (): bool => $this->passkeyOptionen !== null),
                Actions::make([
                    Action::make('passkeyHinzufuegen')->label('Passkey hinzufügen')->icon(Heroicon::OutlinedFingerPrint)
                        ->visible(fn (): bool => $this->passkeyOptionen === null)
                        ->modalHeading('Passkey hinzufügen')->modalSubmitActionLabel('Weiter')->modalWidth('lg')
                        ->schema([
                            TextInput::make('bezeichnung')->label('Bezeichnung')->required()->maxLength(100)
                                ->placeholder('z. B. Laptop Büro, Handy')->helperText('Damit Sie den Passkey später wiedererkennen.'),
                            TextInput::make('kennwort')->label('Aktuelles Kennwort')->password()->revealable(false)->required()
                                ->currentPassword(guard: Filament::getAuthGuard())->autocomplete('current-password')
                                ->validationMessages(['current_password' => 'Das Kennwort stimmt nicht.']),
                        ])
                        ->action(function (array $data): void {
                            session()->put('passkeys.bezeichnung', (string) $data['bezeichnung']);
                            $this->passkeyOptionen = Passkeys::registrierungsoptionen($this->benutzer());
                        }),
                ])->key('passkeyaktionen'),
            ]);
    }

    /**
     * Speichert den Passkey, den der Browser angelegt hat.
     *
     * @return array{fehler: string}|null
     */
    public function passkeySpeichern(string $antwort): ?array
    {
        if ($this->passkeyOptionen === null) {
            return ['fehler' => 'Bitte zuerst „Passkey hinzufügen“ wählen.'];
        }
        try {
            $schluessel = Passkeys::registrieren($this->benutzer(), $antwort, (string) session()->pull('passkeys.bezeichnung', 'Passkey'));
        } catch (ValidationException $e) {
            $this->passkeyOptionen = null;

            return ['fehler' => $e->getMessage()];
        }
        $this->passkeyOptionen = null;
        Notification::make()->success()->title('Passkey „'.$schluessel->bezeichnung.'“ hinzugefügt')
            ->body('Ab jetzt können Sie sich auf der Anmeldeseite mit „Mit Passkey anmelden“ ohne Kennwort anmelden.')->send();

        return null;
    }

    private function eigenerPasskey(int $id): Zugangsschluessel
    {
        return $this->benutzer()->zugangsschluessel()->whereKey($id)->firstOrFail();
    }

    public function form(Schema $schema): Schema
    {
        return $schema->components([
            Text::make('Bitte ändern Sie Ihr Startkennwort, bevor Sie weiterarbeiten.')
                ->color('danger')
                ->visible(fn (): bool => (bool) $this->benutzer()->kennwort_aendern),
            TextInput::make('vorname')->label('Vorname')->required()->maxLength(50),
            TextInput::make('nachname')->label('Nachname')->required()->maxLength(100),
            $this->getEmailFormComponent(),
            Textarea::make('signatur')->label('Signatur für Serienmails')->rows(4)->maxLength(1000)
                ->helperText('Steht unter jeder Serienmail, die Sie versenden.'),
            TextInput::make('funktion')->label('Funktion')->maxLength(100)->placeholder('z. B. Geschäftsführer')
                ->helperText('Steht unter Ihrem Namen in Anschreiben, z. B. bei der Anforderung eines Führungszeugnisses.'),
            Section::make('Unterschrift für Anschreiben')->compact()->schema([
                Text::make(fn (): HtmlString => ($bild = Fuehrungszeugnisanforderung::unterschrift($this->benutzer()))
                    ? new HtmlString('<img src="'.e($bild).'" alt="Unterschrift" style="max-height:4rem;background:#fff;padding:.25rem">')
                    : new HtmlString('Keine Unterschrift hinterlegt.')),
                FileUpload::make('unterschrift_bild')->label('Neue Unterschrift')->image()->storeFiles(false)->maxSize(500)
                    ->acceptedFileTypes(['image/png', 'image/jpeg'])
                    ->helperText('Bild (PNG oder JPEG, höchstens 500 KB) mit Ihrer Unterschrift auf weißem Grund. Es wird verschlüsselt gespeichert.'),
                Toggle::make('unterschrift_entfernen')->label('Gespeicherte Unterschrift entfernen')
                    ->visible(fn (): bool => filled($this->benutzer()->unterschrift)),
            ]),
            $this->getPasswordFormComponent(),
            $this->getPasswordConfirmationFormComponent(),
            $this->getCurrentPasswordFormComponent(),
        ]);
    }

    protected function getEmailFormComponent(): Component
    {
        return TextInput::make('emailadresse')
            ->label('E-Mail-Adresse')
            ->rule(new Mailadresse)
            ->required()
            ->maxLength(150)
            ->unique(ignoreRecord: true)
            ->live(debounce: 500);
    }

    protected function getPasswordFormComponent(): Component
    {
        /** @var TextInput $feld */
        $feld = parent::getPasswordFormComponent();

        return $feld
            ->label(fn (): string => $this->benutzer()->kennwort_aendern ? 'Neues Kennwort' : 'Neues Kennwort (nur bei Änderung)')
            ->validationAttribute('Neues Kennwort')
            ->helperText('Mindestens 8 Zeichen.')
            ->required(fn (): bool => (bool) $this->benutzer()->kennwort_aendern)
            ->rule(fn (): Closure => function (string $attribut, mixed $wert, Closure $fehler): void {
                if (is_string($wert) && Hash::check($wert, $this->benutzer()->getAuthPassword())) {
                    $fehler('Das neue Kennwort muss sich vom bisherigen unterscheiden.');
                }
            });
    }

    protected function getPasswordConfirmationFormComponent(): Component
    {
        /** @var TextInput $feld */
        $feld = parent::getPasswordConfirmationFormComponent();

        return $feld->label('Neues Kennwort wiederholen')->validationAttribute('Wiederholung des neuen Kennworts');
    }

    protected function getCurrentPasswordFormComponent(): Component
    {
        /** @var TextInput $feld */
        $feld = parent::getCurrentPasswordFormComponent();

        return $feld
            ->label('Bisheriges Kennwort')
            ->validationAttribute('Bisheriges Kennwort')
            ->belowContent('Zur Sicherheit bitte das bisherige Kennwort eingeben.')
            ->visible(fn (Get $get): bool => filled($get('password'))
            || $get('emailadresse') !== $this->benutzer()->emailadresse);
    }

    /**
     * @param  array<string, mixed>  $data
     */
    protected function handleRecordUpdate(Model $record, #[SensitiveParameter] array $data): Model
    {
        // Ein einzelnes Bild kommt als Datei, nicht als Liste
        $bild = $data['unterschrift_bild'] ?? null;
        $bild = $bild instanceof TemporaryUploadedFile ? $bild : collect(is_array($bild) ? $bild : [])->first(fn ($d) => $d instanceof TemporaryUploadedFile);
        $inhalt = $bild instanceof TemporaryUploadedFile ? (string) $bild->get() : '';
        $mime = $inhalt !== '' ? (new \finfo(FILEINFO_MIME_TYPE))->buffer($inhalt) : null;
        if (in_array($mime, ['image/png', 'image/jpeg'], true)) {
            $data['unterschrift'] = 'data:'.$mime.';base64,'.base64_encode($inhalt);
        } elseif ($data['unterschrift_entfernen'] ?? false) {
            $data['unterschrift'] = null;
        }
        unset($data['unterschrift_bild'], $data['unterschrift_entfernen']);

        if (array_key_exists('password', $data)) {
            $data['kennwort'] = $data['password'];
            $data['kennwort_aendern'] = false;
            unset($data['password']);
        }

        $record->fill($data)->save();

        return $record;
    }

    protected function getRedirectUrl(): ?string
    {
        return filament()->getUrl();
    }

    private function benutzer(): Benutzer
    {
        /** @var Benutzer */
        return $this->getUser();
    }
}
