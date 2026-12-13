<?php

namespace App\Listen;

use App\Models\Anmeldung;
use App\Models\Freizeit;

/**
 * Munus 1: Bericht 56 „Mitarbeiter Schulungsliste“: je Mitarbeiter die besuchten Schulungen
 * (Freizeiten der Art Schulung, bei denen er Teilnehmer war und nicht abgesagt hat), auf Wunsch
 * nur Schulungen, deren Titel einen Suchbegriff enthält. Freizeitleiter in lila Schrift.
 */
class MitarbeiterSchulungsliste extends MitarbeiterlisteGrundlage
{
    public static function nummer(): ?int
    {
        return 56;
    }

    public static function titel(): string
    {
        return 'Mitarbeiter Schulungsliste';
    }

    public static function wertfeld(): ?array
    {
        return ['bezeichnung' => 'Nur Schulungen mit diesem Begriff im Titel', 'optionen' => null, 'pflicht' => false];
    }

    public function farbe(array $datensatz): ?string
    {
        return $this->leiterfarbe($datensatz, self::LILA);
    }

    public function fussnote(): ?string
    {
        return 'Freizeitleiter in lila Schrift'.($this->wert !== null ? ' · Schulungen mit „'.$this->wert.'“ im Titel' : '');
    }

    public function datensaetze(): array
    {
        $datensaetze = [];
        foreach ($this->anmeldungen() as $anmeldung) {
            $d = $this->personendaten($anmeldung);
            $schulungen = Anmeldung::query()->where('person_id', $anmeldung->person_id)
                ->where('status', '<', Anmeldung::STATUS_BEGLEITPERSON)->where('absage', false)
                ->whereHas('freizeit', fn ($f) => $f->where('art', Freizeit::ART_SCHULUNG)
                    ->when($this->wert !== null, fn ($f) => $f->where('titel', 'like', '%'.addcslashes($this->wert, '%_\\').'%')))
                ->with('freizeit')->get()->pluck('freizeit')->sortBy('beginn');

            if ($schulungen->isEmpty()) {
                $datensaetze[] = $d + ['Schulung' => null, 'Schulungsort' => null, 'Schulungsbeginn' => null, 'Schulungsende' => null, 'Sortierung' => ''];
            }
            foreach ($schulungen as $schulung) {
                $datensaetze[] = $d + [
                    'Schulung' => $schulung->bezeichnung(),
                    'Schulungsort' => $schulung->ort,
                    'Schulungsbeginn' => $schulung->beginn?->format('d.m.Y'),
                    'Schulungsende' => $schulung->ende?->format('d.m.Y'),
                    'Sortierung' => $schulung->beginn?->format('Y-m-d') ?? '',
                ];
            }
        }

        return $this->sortieren($datensaetze, ['Nachname', 'Vorname', 'Person-ID', 'Sortierung']);
    }

    public function spalten(): array
    {
        return [
            Spalte::nummer(540),
            new Spalte('Nachname, Vorname', 2730, 'Name'),
            new Spalte('Geb.dat.', 1170, 'Geburtsdatum'),
            new Spalte('Besuchte Schulung', 4440, 'Schulung'),
            new Spalte('in (Ort)', 3345, 'Schulungsort'),
            new Spalte('Beginn', 1305, 'Schulungsbeginn'),
            new Spalte('Ende', 1305, 'Schulungsende'),
        ];
    }
}
