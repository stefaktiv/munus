<?php

namespace App\Models;

use App\Models\Pivots\EmailadresseInhaber;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** E-Mail-Adresse (Munus 1: Emailadressen). */
class Emailadresse extends Kontaktdatum
{
    public const ART = 'emailadresse';

    protected $table = 'emailadressen';

    protected $guarded = ['id'];

    public static function zuordnungsklasse(): string
    {
        return EmailadresseInhaber::class;
    }

    protected function casts(): array
    {
        return [
            'dienstlich' => 'boolean', 'privat' => 'boolean', 'verbandsadresse' => 'boolean',
            'aktuell' => 'boolean', 'newslettersperre' => 'boolean',
            'sperre_mitarbeiteraktualisierung' => 'boolean', 'sperre_geburtstagsmails' => 'boolean',
        ];
    }

    public function newsletterabos(): HasMany
    {
        return $this->hasMany(Newsletterabo::class);
    }

    public function bezeichnung(): string
    {
        return $this->adresse;
    }

    /** @return list<string> */
    public function arten(): array
    {
        return array_values(array_filter([
            $this->privat ? 'privat' : null, $this->dienstlich ? 'dienstlich' : null,
            $this->verbandsadresse ? 'Verband' : null,
        ]));
    }
}
