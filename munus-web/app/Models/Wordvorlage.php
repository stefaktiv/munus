<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Storage;

/**
 * Wordvorlage (DOCX) mit Platzhaltern wie ${Name}: für Schreiben an eine Person (offizielles
 * Schreiben, Fahrtkostenabrechnung) oder zu einer Anmeldung (Freizeitticket). Munus 1 nutzte
 * dafür Dokumentvorlagen im Programmordner.
 *
 * @property int $id
 * @property string $art
 * @property string $bezeichnung
 * @property int|null $freizeit_id
 * @property string $datei
 * @property string $dateiname
 * @property int $groesse
 * @property string|null $hinweistext
 */
class Wordvorlage extends Modell
{
    public const ARTEN = ['person' => 'Schreiben an eine Person', 'anmeldung' => 'Schreiben zu einer Anmeldung (z. B. Freizeitticket)'];

    public const ORDNER = 'wordvorlagen';

    public const MIME = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';

    protected $table = 'wordvorlagen';

    protected $fillable = ['art', 'bezeichnung', 'freizeit_id', 'datei', 'dateiname', 'groesse', 'hinweistext'];

    protected function casts(): array
    {
        return ['freizeit_id' => 'integer', 'groesse' => 'integer'];
    }

    protected static function booted(): void
    {
        static::saving(function (self $vorlage): void {
            if ($vorlage->art !== 'anmeldung') {
                $vorlage->freizeit_id = null;
            }
            if ($vorlage->isDirty('datei') && Storage::disk('local')->exists($vorlage->datei)) {
                $vorlage->groesse = (int) Storage::disk('local')->size($vorlage->datei);
            }
        });
        static::updated(function (self $vorlage): void {
            if ($vorlage->wasChanged('datei') && filled($vorlage->getOriginal('datei'))) {
                Storage::disk('local')->delete((string) $vorlage->getOriginal('datei'));
            }
        });
        static::deleted(fn (self $vorlage) => Storage::disk('local')->delete($vorlage->datei));
    }

    public function freizeit(): BelongsTo
    {
        return $this->belongsTo(Freizeit::class)->withTrashed();
    }

    public function inhalt(): ?string
    {
        return Storage::disk('local')->get($this->datei);
    }

    /** Vorlagen einer Art; bei Anmeldungen die allgemeinen und die der Freizeit @return array<int, string> */
    public static function auswahl(string $art, ?int $freizeitId = null): array
    {
        return static::query()->where('art', $art)
            ->when($art === 'anmeldung', fn (Builder $q) => $q->where(fn (Builder $b) => $b->whereNull('freizeit_id')->orWhere('freizeit_id', $freizeitId)))
            ->orderBy('bezeichnung')->pluck('bezeichnung', 'id')->all();
    }

    public function protokollhinweis(): string
    {
        return 'Wordvorlage „'.$this->bezeichnung.'“';
    }
}
