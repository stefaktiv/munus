<?php

namespace App\Filament\Pages\Auth;

use Filament\Auth\Pages\Login;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Component;
use SensitiveParameter;

/**
 * Anmeldung mit Mailadresse und Kennwort. Die Spalte heißt „emailadresse“, nicht „email“.
 */
class Anmeldung extends Login
{
    protected function getEmailFormComponent(): Component
    {
        /** @var TextInput $feld */
        $feld = parent::getEmailFormComponent();

        return $feld->label('Mailadresse')->validationAttribute('Mailadresse');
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
