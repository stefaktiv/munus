<?php

namespace App\Filament\Formular;

use Filament\Forms\Components\Field;
use Filament\Schemas\Components\Utilities\Get;

/**
 * Auswahlliste neben dem Formular (Munus 1: Unterformulare „Einfachtreffer“): zeigt die Einträge
 * des Auswahlfelds, auf das zuletzt geklickt wurde, in dessen Farbe und mit einem Filter. Ein
 * Klick auf einen Eintrag übernimmt ihn in das Feld. Der Zustand ist der Name dieses Felds; er
 * wird nicht gespeichert.
 */
class Auswahlliste extends Field
{
    /** Name des Zustands mit dem Filtertext */
    public const FILTER = 'auswahlfilter';

    protected string $view = 'filament.formular.auswahlliste';

    public static function make(?string $name = null): static
    {
        return parent::make($name ?? Auswahlfeld::LISTE)->hiddenLabel()->dehydrated(false);
    }

    /** Das Auswahlfeld, dessen Einträge gezeigt werden (nur sichtbare und nicht gesperrte) */
    public function getAktivesFeld(): ?Auswahlfeld
    {
        $name = $this->getState();
        if (blank($name)) {
            return null;
        }
        foreach ($this->getRootContainer()->getFlatFields() as $feld) {
            if ($feld instanceof Auswahlfeld && $feld->getName() === $name && ! $feld->isDisabled()) {
                return $feld;
            }
        }

        return null;
    }

    public function getFilter(): string
    {
        return (string) $this->evaluate(fn (Get $get): mixed => $get(self::FILTER));
    }

    public function getFilterPfad(): string
    {
        $pfad = $this->getStatePath();

        return str_contains($pfad, '.') ? substr($pfad, 0, (int) strrpos($pfad, '.')).'.'.self::FILTER : self::FILTER;
    }
}
