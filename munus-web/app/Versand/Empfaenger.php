<?php

namespace App\Versand;

/** Ein Empfänger für Etiketten, Umschläge und (später) Serienmails. */
final readonly class Empfaenger
{
    /**
     * @param  'person'|'gemeinde'|'emailadresse'  $typ
     * @param  list<string>|null  $anschrift  null ohne gültige Anschrift
     */
    public function __construct(
        public string $typ,
        public int $id,
        public string $name,
        public ?array $anschrift,
        public ?string $vorname = null,
        public ?string $nachname = null,
        public ?string $gemeinde = null,
        public ?string $zusatz = null,
        public ?string $email = null,
        public ?int $geschlecht = null,
    ) {}

    /** Wie Munus 1: „Lieber Max“, „Liebe Erika“; sonst „Hallo …“. */
    public function anrede(): string
    {
        return match ($this->geschlecht) {
            10 => 'Lieber '.($this->vorname ?: $this->name),
            20 => 'Liebe '.($this->vorname ?: $this->name),
            default => 'Hallo '.($this->vorname ?: $this->name),
        };
    }

    /** Werte für die Platzhalter einer Serienmail @return array<string, string|null> */
    public function platzhalter(): array
    {
        return ['Anrede' => $this->anrede(), 'Vorname' => $this->vorname, 'Nachname' => $this->nachname ?? $this->name,
            'Name' => $this->name, 'Freizeit' => $this->zusatz];
    }

    public function schluessel(): string
    {
        return $this->typ.':'.$this->id;
    }
}
