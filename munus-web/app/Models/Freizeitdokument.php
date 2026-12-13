<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Storage;

/**
 * Bild oder Flyer einer Freizeit für die Onlinekomponente (Munus 1: Dokumentenspeicher mit
 * Verwendungszweck 310, 311 oder 320). Die Datei liegt im privaten Speicher (Disk „local“).
 *
 * @property int $id
 * @property int $freizeit_id
 * @property int $zweck
 * @property string $datei
 * @property string $dateiname
 * @property int $groesse
 * @property string|null $hashwert
 * @property string|null $copyright
 * @property string|null $copyright_link
 */
class Freizeitdokument extends Modell
{
    public const ZWECKE = [310 => 'Titelbild', 311 => 'Weiteres Bild', 320 => 'Flyer oder Informationsblatt'];

    /** Erlaubte Dateitypen wie in der Onlinekomponente (dokumentenspeicher_insert.php) */
    public const TYPEN = ['pdf' => 'application/pdf', 'jpg' => 'image/jpeg', 'jpeg' => 'image/jpeg', 'png' => 'image/png',
        'gif' => 'image/gif', 'webp' => 'image/webp'];

    public const ORDNER = 'freizeitdokumente';

    protected $table = 'freizeitdokumente';

    protected $fillable = ['freizeit_id', 'zweck', 'datei', 'dateiname', 'groesse', 'hashwert', 'copyright', 'copyright_link'];

    protected function casts(): array
    {
        return ['zweck' => 'integer', 'groesse' => 'integer'];
    }

    protected static function booted(): void
    {
        static::saving(function (self $dokument): void {
            if ($dokument->isDirty('datei') && Storage::disk('local')->exists($dokument->datei)) {
                $inhalt = (string) Storage::disk('local')->get($dokument->datei);
                $dokument->groesse = strlen($inhalt);
                $dokument->hashwert = hash('sha256', $inhalt);
            }
        });
        static::deleted(function (self $dokument): void {
            Storage::disk('local')->delete($dokument->datei);
        });
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function inhalt(): ?string
    {
        return Storage::disk('local')->get($this->datei);
    }

    /** Dateiendung in Kleinbuchstaben, z. B. „pdf“ */
    public function endung(): string
    {
        return strtolower(pathinfo($this->dateiname, PATHINFO_EXTENSION));
    }

    public function protokollhinweis(): string
    {
        return $this->dateiname;
    }
}
