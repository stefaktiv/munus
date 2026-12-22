<?php

namespace App\Filament\Pages\Auth;

use App\Models\Protokolleintrag;
use App\Sicherheit\Passkeys;
use DanHarrin\LivewireRateLimiting\Exceptions\TooManyRequestsException;
use Filament\Auth\Http\Responses\Contracts\LoginResponse;
use Filament\Auth\Pages\Login;
use Filament\Facades\Filament;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\RenderHook;
use Filament\Schemas\Components\View;
use Filament\Schemas\Schema;
use Filament\View\PanelsRenderHook;
use Illuminate\Validation\ValidationException;
use SensitiveParameter;

/**
 * Anmeldung mit E-Mail-Adresse und Kennwort oder mit Passkey (App\Sicherheit\Passkeys). Die Spalte
 * heißt „emailadresse“, nicht „email“.
 */
class Anmeldung extends Login
{
    public function content(Schema $schema): Schema
    {
        return $schema->components([
            RenderHook::make(PanelsRenderHook::AUTH_LOGIN_FORM_BEFORE),
            $this->getFormContentComponent(),
            $this->getMultiFactorChallengeFormContentComponent(),
            View::make('filament.passkeys.anmelden'),
            RenderHook::make(PanelsRenderHook::AUTH_LOGIN_FORM_AFTER),
        ]);
    }

    /** Optionen mit neuer Herausforderung für den Browser */
    public function passkeyOptionen(): string
    {
        return Passkeys::anmeldeoptionen();
    }

    /**
     * Meldet mit dem Passkey an (gedrosselt wie die Anmeldung mit Kennwort).
     *
     * @return array{fehler: string}|LoginResponse
     */
    public function passkeyAnmelden(string $antwort): array|LoginResponse
    {
        try {
            $this->rateLimit(5);
        } catch (TooManyRequestsException $e) {
            return ['fehler' => 'Zu viele Versuche. Bitte in '.max(1, (int) ceil($e->secondsUntilAvailable / 60)).' Minuten erneut versuchen.'];
        }
        try {
            $benutzer = Passkeys::anmelden($antwort);
        } catch (ValidationException $e) {
            return ['fehler' => $e->getMessage()];
        }
        Filament::auth()->login($benutzer);
        session()->regenerate();
        Protokolleintrag::query()->create(['zeitpunkt' => now(), 'benutzer_id' => $benutzer->id, 'aktion' => Protokolleintrag::ANGEMELDET,
            'tabelle' => 'benutzer', 'datensatz_id' => $benutzer->id, 'hinweis' => 'Anmeldung mit Passkey']);

        return app(LoginResponse::class);
    }

    protected function getEmailFormComponent(): Component
    {
        /** @var TextInput $feld */
        $feld = parent::getEmailFormComponent();

        // „webauthn“ lässt den Browser gespeicherte Passkeys im Feld vorschlagen
        return $feld->label('E-Mail-Adresse')->validationAttribute('E-Mail-Adresse')
            ->extraInputAttributes(['autocomplete' => 'username webauthn']);
    }

    protected function getPasswordFormComponent(): Component
    {
        /** @var TextInput $feld */
        $feld = parent::getPasswordFormComponent();

        return $feld->label('Kennwort')->validationAttribute('Kennwort');
    }

    /**
     * @param  array<string, mixed>  $data
     * @return array<string, mixed>
     */
    protected function getCredentialsFromFormData(#[SensitiveParameter] array $data): array
    {
        return [
            'emailadresse' => $data['email'],
            'password' => $data['password'],
        ];
    }
}
