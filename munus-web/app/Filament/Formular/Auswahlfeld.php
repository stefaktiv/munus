<?php

namespace App\Filament\Formular;

use Closure;
use Filament\Forms\Components\Field;
use Filament\Schemas\Components\Utilities\Get;

/**
 * Farbiges Auswahlfeld wie in den Formularen von Munus 1: Es zeigt den gewählten Eintrag; ein
 * Klick öffnet rechts die Auswahlliste (Auswahlliste) mit den passenden Einträgen, ✕ leert es.
 *
 * Die Einträge liefert optionen(fn (..., string $suche): array<int, string>), den Text des
 * gewählten Eintrags text(fn ($wert): ?string); ohne text() wird er in den Einträgen gesucht.
 */
class Auswahlfeld extends Field
{
    /** Name des Zustands, der festhält, welches Feld die Auswahlliste gerade zeigt */
    public const LISTE = 'auswahlliste';

    /** Höchstzahl der Einträge in der Liste; mehr lassen sich über den Filter finden */
    public const HOECHSTENS = 100;

    protected string $view = 'filament.formular.auswahlfeld';

    protected string $farbe = 'grau';

    protected ?Closure $optionen = null;

    protected ?Closure $text = null;

    public function farbe(string $farbe): static
    {
        $this->farbe = $farbe;

        return $this;
    }

    public function optionen(Closure $optionen): static
    {
        $this->optionen = $optionen;

        return $this;
    }

    public function text(Closure $text): static
    {
        $this->text = $text;

        return $this;
    }

    public function getFarbe(): string
    {
        return $this->farbe;
    }

    /** @return array<int|string, string> */
    public function getOptionen(string $suche = ''): array
    {
        return $this->optionen === null ? [] : (array) $this->evaluate($this->optionen, ['suche' => trim($suche)]);
    }

    /** Text des gewählten Eintrags oder null */
    public function getText(): ?string
    {
        $wert = $this->getState();
        if (blank($wert)) {
            return null;
        }
        if ($this->text !== null) {
            return $this->evaluate($this->text, ['wert' => $wert]);
        }

        return $this->getOptionen()[$wert] ?? (string) $wert;
    }

    /** Zustandspfad der Auswahlliste (gleiche Ebene wie dieses Feld) */
    public function getListenPfad(): string
    {
        $pfad = $this->getStatePath();

        return str_contains($pfad, '.') ? substr($pfad, 0, (int) strrpos($pfad, '.')).'.'.self::LISTE : self::LISTE;
    }

    /** Zustandspfad des Filtertexts der Auswahlliste */
    public function getFilterPfad(): string
    {
        $pfad = $this->getListenPfad();

        return substr($pfad, 0, -strlen(self::LISTE)).Auswahlliste::FILTER;
    }

    /** Zeigt die Auswahlliste gerade die Einträge dieses Feldes? */
    public function isAktiv(): bool
    {
        return $this->evaluate(fn (Get $get): mixed => $get(self::LISTE)) === $this->getName();
    }
}
