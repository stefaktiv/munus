<?php

namespace App\Stammdaten;

use App\Models\Gemeinde;
use App\Models\Katalogwert;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Models\PersonOrganisation;

/**
 * Zuordnung aller Personen eines Imports zu einer Gemeinde oder Organisation (Munus 1: Excelimport
 * mit Gemeindemitarbeit oder Organisation).
 *
 * Bestehende Zuordnungen bleiben erhalten und werden nur ergänzt: gewählte Merkmale (Mitglied,
 * Freundesliste, besucht die Gemeinde) kommen hinzu, eine fehlende Aufgabe wird angelegt. Es
 * entsteht nie eine zweite aktuelle Zuordnung derselben Person zur selben Gemeinde bzw. mit
 * derselben Art zur selben Organisation.
 */
final readonly class Importzuordnung
{
    public const GEMEINDE = 'gemeinde';

    public const ORGANISATION = 'organisation';

    public function __construct(
        public string $ziel,
        public int $id,
        public bool $mitglied = false,
        public bool $freundesliste = false,
        public bool $dauerbesuch = false,
        /** Gemeinde: Aufgabe (Katalog 36) und Art der Mitarbeit (Katalog 35) */
        public ?int $funktion = null,
        public ?string $funktionFreitext = null,
        /** Gemeinde: Art der Mitarbeit (Katalog 35); Organisation: Art (Katalog 17) */
        public ?int $art = null,
        /** Organisation: Zusatz */
        public ?string $zusatz = null,
        /** Auch Personen zuordnen, die es schon gibt (genau ein Treffer) */
        public bool $vorhandeneZuordnen = true,
    ) {}

    /**
     * Aus den Feldern der Importseite; null, wenn keine Zuordnung gewählt ist.
     *
     * @param  array<string, mixed>  $daten
     */
    public static function ausFormular(array $daten): ?self
    {
        $zahl = fn (string $feld): ?int => is_numeric($daten[$feld] ?? null) ? (int) $daten[$feld] : null;
        $text = fn (string $feld): ?string => filled($daten[$feld] ?? null) ? trim((string) $daten[$feld]) : null;

        return match ($daten['ziel'] ?? null) {
            self::GEMEINDE => $zahl('gemeinde_id') === null ? null : new self(self::GEMEINDE, (int) $zahl('gemeinde_id'),
                mitglied: (bool) ($daten['mitglied'] ?? false), freundesliste: (bool) ($daten['freundesliste'] ?? false),
                dauerbesuch: (bool) ($daten['dauerbesuch'] ?? false), funktion: $zahl('funktion'),
                funktionFreitext: $zahl('funktion') === PersonGemeindeAufgabe::FUNKTION_FREITEXT ? $text('funktion_freitext') : null,
                art: $zahl('funktion') === null ? null : $zahl('art'), vorhandeneZuordnen: (bool) ($daten['vorhandene'] ?? true)),
            self::ORGANISATION => $zahl('organisation_id') === null ? null : new self(self::ORGANISATION, (int) $zahl('organisation_id'),
                art: $zahl('organisation_art'), zusatz: $text('zusatz'), vorhandeneZuordnen: (bool) ($daten['vorhandene'] ?? true)),
            default => null,
        };
    }

    /** z. B. „Gemeinde am Markt Musterstadt (Mitglied, Jugendarbeit (ehrenamtlich))“ */
    public function beschreibung(): string
    {
        if ($this->ziel === self::GEMEINDE) {
            $merkmale = array_keys(array_filter(['Mitglied' => $this->mitglied, 'Freundesliste' => $this->freundesliste,
                'besucht die Gemeinde' => $this->dauerbesuch]));
            if ($this->funktion !== null) {
                $merkmale[] = $this->aufgabe()->bezeichnung();
            }

            return (Gemeinde::withTrashed()->find($this->id)?->bezeichnung() ?? 'Gemeinde '.$this->id)
                .($merkmale !== [] ? ' ('.implode(', ', $merkmale).')' : '');
        }
        $art = Katalogwert::klartext(PersonOrganisation::KATALOG_ART, $this->art);

        return (Organisation::withTrashed()->find($this->id)?->name ?? 'Organisation '.$this->id)
            .($art !== null || $this->zusatz !== null ? ' ('.implode(', ', array_filter([$art, $this->zusatz])).')' : '');
    }

    /** Ordnet die Person zu; true, wenn dabei etwas neu angelegt oder ergänzt wurde. */
    public function zuordnen(Person $person): bool
    {
        return $this->ziel === self::GEMEINDE ? $this->gemeinde($person) : $this->organisation($person);
    }

    private function gemeinde(Person $person): bool
    {
        $zuordnung = PersonGemeinde::query()->where('person_id', $person->id)->where('gemeinde_id', $this->id)
            ->where('inaktuell', false)->orderBy('id')->first()
            ?? new PersonGemeinde(['person_id' => $person->id, 'gemeinde_id' => $this->id, 'quelle' => Personenimport::QUELLE]);
        foreach (['mitglied', 'freundesliste', 'dauerbesuch'] as $merkmal) {
            if ($this->{$merkmal}) {
                $zuordnung->{$merkmal} = true;
            }
        }
        $geaendert = ! $zuordnung->exists || $zuordnung->isDirty();
        $zuordnung->save();

        if ($this->funktion !== null && $this->art !== null) {
            $vorhanden = $zuordnung->aufgaben()->where('inaktuell', false)->whereNull('ende')
                ->where('funktion', $this->funktion)->where('art', $this->art)
                ->when($this->funktionFreitext !== null, fn ($q) => $q->where('funktion_freitext', $this->funktionFreitext))
                ->exists();
            if (! $vorhanden) {
                $zuordnung->aufgaben()->save($this->aufgabe());
                $geaendert = true;
            }
        }

        return $geaendert;
    }

    private function organisation(Person $person): bool
    {
        $vorhanden = PersonOrganisation::query()->where('person_id', $person->id)->where('organisation_id', $this->id)
            ->where('inaktuell', false)
            ->where(fn ($q) => $this->art === null ? $q->whereNull('art') : $q->where('art', $this->art))
            ->exists();
        if ($vorhanden) {
            return false;
        }
        PersonOrganisation::query()->create(['person_id' => $person->id, 'organisation_id' => $this->id,
            'art' => $this->art, 'zusatz' => $this->zusatz]);

        return true;
    }

    private function aufgabe(): PersonGemeindeAufgabe
    {
        return new PersonGemeindeAufgabe(['funktion' => $this->funktion, 'funktion_freitext' => $this->funktionFreitext,
            'art' => $this->art, 'beginn' => today()]);
    }
}
