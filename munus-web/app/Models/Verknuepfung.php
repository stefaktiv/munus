<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Grundlage der Verknüpfungen (Person–Gemeinde, Person–Verband usw.). Jede Verknüpfung ist ein
 * eigener Datensatz mit Angaben und wird protokolliert.
 *
 * Die beiden verknüpften Seiten stehen in SEITEN: Fremdschlüssel => [Modell, Beziehung].
 * Wird „inaktuell“ gesetzt, trägt das Modell inaktuell_seit (falls vorhanden) mit dem
 * heutigen Datum ein; wird es wieder aktuell, wird das Datum geleert.
 */
abstract class Verknuepfung extends Modell
{
    /** @var array<string, array{0: class-string<Model>, 1: string}> */
    public const SEITEN = [];

    protected static function booted(): void
    {
        static::saving(function (Verknuepfung $verknuepfung): void {
            if (! in_array('inaktuell_seit', $verknuepfung->getFillable(), true) || ! $verknuepfung->isDirty('inaktuell')) {
                return;
            }
            $verknuepfung->inaktuell_seit = $verknuepfung->inaktuell ? ($verknuepfung->inaktuell_seit ?? today()) : null;
        });
    }

    /** z. B. „Mustermann, Max – Beispielgemeinde Musterstadt“ */
    public function protokollhinweis(): string
    {
        $teile = [];
        foreach (static::SEITEN as [, $beziehung]) {
            $seite = $this->{$beziehung};
            $teile[] = $seite instanceof Model && method_exists($seite, 'protokollhinweis') ? $seite->protokollhinweis() : '?';
        }

        return implode(' – ', $teile);
    }
}
