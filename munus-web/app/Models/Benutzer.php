<?php

namespace App\Models;

use App\Models\Concerns\MitBearbeiter;
use App\Models\Concerns\MitProtokoll;
use App\Models\Pivots\BenutzerRecht;
use App\Models\Pivots\BenutzerRolle;
use Database\Factories\BenutzerFactory;
use Filament\Models\Contracts\FilamentUser;
use Filament\Models\Contracts\HasName;
use Filament\Panel;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Collection;

/**
 * Benutzer der Anwendung (Mitarbeiter in der Verwaltung).
 *
 * @property int $id
 * @property string $vorname
 * @property string $nachname
 * @property string $emailadresse
 * @property bool $aktiv
 * @property bool $kennwort_aendern
 * @property string|null $signatur
 * @property string|null $funktion
 * @property string|null $unterschrift Bild als data-URL (verschlüsselt)
 */
class Benutzer extends Authenticatable implements FilamentUser, HasName
{
    /** @use HasFactory<BenutzerFactory> */
    use HasFactory, MitBearbeiter, MitProtokoll, Notifiable;

    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    protected $table = 'benutzer';

    /** Spalte mit dem Kennwort-Hash (Laravel erwartet sonst „password“). */
    protected $authPasswordName = 'kennwort';

    /** Spalte für „angemeldet bleiben“ (Laravel erwartet sonst „remember_token“). */
    protected $rememberTokenName = 'angemeldet_bleiben_token';

    protected $fillable = ['vorname', 'nachname', 'emailadresse', 'kennwort', 'kennwort_aendern', 'aktiv', 'signatur', 'funktion', 'unterschrift'];

    /** @var Collection<int, string>|null Kürzel der wirksamen Rechte (je Anfrage zwischengespeichert) */
    private ?Collection $wirksameRechte = null;

    protected $hidden = ['kennwort', 'angemeldet_bleiben_token', 'unterschrift'];

    protected function casts(): array
    {
        return [
            'emailadresse_bestaetigt_am' => 'datetime',
            'kennwort' => 'hashed',
            'unterschrift' => 'encrypted',
            'kennwort_aendern' => 'boolean',
            'aktiv' => 'boolean',
        ];
    }

    public function name(): string
    {
        return trim($this->vorname.' '.$this->nachname);
    }

    /** Adresse für Benachrichtigungen per Mail. */
    public function routeNotificationForMail(): string
    {
        return $this->emailadresse;
    }

    /** Adresse für das Zurücksetzen des Kennworts. */
    public function getEmailForPasswordReset(): string
    {
        return $this->emailadresse;
    }

    public function getFilamentName(): string
    {
        return $this->name();
    }

    /** Nur aktive Benutzer dürfen sich anmelden. */
    public function canAccessPanel(Panel $panel): bool
    {
        return $this->aktiv;
    }

    /** Passkeys zur Anmeldung ohne Kennwort */
    public function zugangsschluessel(): HasMany
    {
        return $this->hasMany(Zugangsschluessel::class)->orderBy('bezeichnung');
    }

    public function rollen(): BelongsToMany
    {
        return $this->belongsToMany(Rolle::class, 'benutzer_rolle', 'benutzer_id', 'rolle_id')->using(BenutzerRolle::class);
    }

    /** Einzelrechte, die dem Benutzer direkt zugeordnet sind. */
    public function rechte(): BelongsToMany
    {
        return $this->belongsToMany(Recht::class, 'benutzer_recht', 'benutzer_id', 'recht_id')->using(BenutzerRecht::class);
    }

    /**
     * Darf der Benutzer das? Wirksam ist die Summe aus Einzelrechten und den Rechten seiner
     * Rollen; inaktuelle Rechte und Rollen wirken nicht. Alle Prüfungen laufen hierüber, damit
     * sich später ein Geltungsbereich (z. B. nur ein Verband) an einer Stelle ergänzen lässt.
     */
    public function darf(string $recht): bool
    {
        return $this->aktiv && $this->wirksameRechte()->contains($recht);
    }

    /** @return Collection<int, string> */
    public function wirksameRechte(): Collection
    {
        return $this->wirksameRechte ??= Recht::query()
            ->aktuell()
            ->where(fn (Builder $abfrage) => $abfrage
                ->whereHas('benutzer', fn (Builder $b) => $b->whereKey($this->getKey()))
                ->orWhereHas('rollen', fn (Builder $r) => $r->aktuell()
                    ->whereHas('benutzer', fn (Builder $b) => $b->whereKey($this->getKey()))))
            ->orderBy('wert')
            ->pluck('kuerzel');
    }

    /** Nach Änderungen an Rollen oder Rechten neu ermitteln. */
    public function rechteNeuLaden(): static
    {
        $this->wirksameRechte = null;

        return $this;
    }

    /**
     * Aktive Benutzer mit einem bestimmten Recht (direkt oder über eine aktuelle Rolle).
     *
     * @param  Builder<static>  $abfrage
     */
    public function scopeMitRecht(Builder $abfrage, string $recht): void
    {
        $abfrage->where('aktiv', true)->where(fn (Builder $b) => $b
            ->whereHas('rechte', fn (Builder $r) => $r->aktuell()->where('kuerzel', $recht))
            ->orWhereHas('rollen', fn (Builder $r) => $r->aktuell()
                ->whereHas('rechte', fn (Builder $re) => $re->aktuell()->where('kuerzel', $recht))));
    }

    public function protokollhinweis(): string
    {
        return $this->name();
    }
}
