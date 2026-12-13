<?php

namespace App\Filament\Pages\Auth;

use App\Models\Benutzer;
use App\Rules\Mailadresse;
use App\Versand\Fuehrungszeugnisanforderung;
use Closure;
use Filament\Auth\Pages\EditProfile;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\HtmlString;
use Livewire\Features\SupportFileUploads\TemporaryUploadedFile;
use SensitiveParameter;

/**
 * Eigenes Profil: Name, Mailadresse, Signatur für Serienmails, Funktion und Unterschrift für
 * Anschreiben und Kennwort. Muss der Benutzer sein Kennwort ändern
 * (Startkennwort), ist das Kennwortfeld Pflicht und darf nicht dem bisherigen entsprechen.
 */
class Profil extends EditProfile
{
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
            ->label('Mailadresse')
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
