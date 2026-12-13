<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Carbon;

/**
 * Eine Serienmail mit ihren Empfängern und Anhängen (Versandprotokoll). Text, Signatur und
 * Anhänge erscheinen im Änderungsprotokoll nur als „geändert“ und werden nach einem Jahr
 * gelöscht (Versand::aufraeumen).
 *
 * @property int $id
 * @property int|null $benutzer_id
 * @property string $anlass
 * @property int|null $freizeit_id
 * @property string $betreff
 * @property string|null $text
 * @property string|null $signatur
 * @property string $empfaengerkreis
 * @property string $absender_name
 * @property string $absender_adresse
 * @property string|null $antwort_adresse
 * @property Carbon|null $inhalt_geloescht_am
 * @property Carbon|null $angelegt_am
 */
class Mailversand extends Modell
{
    public const SERIENMAIL = 'serienmail';

    public const FREIZEIT = 'freizeit';

    public const FUEHRUNGSZEUGNIS = 'fuehrungszeugnis';

    public const BESTAETIGUNG = 'bestaetigung';

    public const DATENSCHUTZ = 'datenschutz';

    /** Hinweis an die Angemeldeten, z. B. nach einer Absage oder Preisänderung */
    public const HINWEIS = 'hinweis';

    /** Bitte an Gemeindemitarbeiter, ihre Angaben zu prüfen (Rückmeldelinks) */
    public const MITARBEITER = 'mitarbeiter';

    /** Anlass => Bezeichnung */
    public const ANLAESSE = [
        self::SERIENMAIL => 'Serienmail',
        self::FREIZEIT => 'Listen an die Freizeitleitung',
        self::FUEHRUNGSZEUGNIS => 'Führungszeugnis anfordern',
        self::BESTAETIGUNG => 'Bestätigung zur Anmeldung',
        self::DATENSCHUTZ => 'Datenschutz',
        self::HINWEIS => 'Hinweis zur Freizeit',
        self::MITARBEITER => 'Aktualisierung der Gemeindemitarbeiter',
    ];

    protected $table = 'mailversaende';

    protected $fillable = ['benutzer_id', 'anlass', 'newsletter', 'freizeit_id', 'betreff', 'text', 'signatur', 'empfaengerkreis', 'absender_name', 'absender_adresse', 'antwort_adresse'];

    protected $hidden = ['text', 'signatur'];

    protected function casts(): array
    {
        return ['inhalt_geloescht_am' => 'datetime', 'newsletter' => 'boolean'];
    }

    public function benutzer(): BelongsTo
    {
        return $this->belongsTo(Benutzer::class);
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    /**
     * Darf der Benutzer den Versand sehen? Eigene immer; sonst Serienmails und Freizeitmails mit
     * „Newsletter und Versand“, Anforderungen von Führungszeugnissen mit „Führungszeugnisse sehen“.
     */
    public function sichtbarFuer(?Benutzer $benutzer): bool
    {
        if ($benutzer === null) {
            return false;
        }

        return $this->benutzer_id === $benutzer->id || match ($this->anlass) {
            self::FUEHRUNGSZEUGNIS => $benutzer->darf('fuehrungszeugnisse.sehen'),
            default => $benutzer->darf('newsletter.versenden'),
        };
    }

    public function empfaenger(): HasMany
    {
        return $this->hasMany(MailversandEmpfaenger::class);
    }

    public function anhaenge(): HasMany
    {
        return $this->hasMany(MailversandAnhang::class);
    }

    /** Anzahl je Stand, z. B. ['gesendet' => 10, 'wartend' => 5] @return array<string, int> */
    public function staende(): array
    {
        return array_map('intval', $this->empfaenger()->toBase()->groupBy('stand')->selectRaw('stand, count(*) as anzahl')
            ->pluck('anzahl', 'stand')->all());
    }

    public function offen(): int
    {
        return $this->empfaenger()->whereIn('stand', [MailversandEmpfaenger::WARTEND, MailversandEmpfaenger::IN_ARBEIT])->count();
    }

    public function protokollhinweis(): string
    {
        return (self::ANLAESSE[$this->anlass] ?? 'Mail').' „'.$this->betreff.'“';
    }
}
