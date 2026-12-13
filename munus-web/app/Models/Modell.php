<?php

namespace App\Models;

use App\Models\Concerns\MitBearbeiter;
use App\Models\Concerns\MitProtokoll;
use Illuminate\Database\Eloquent\Model;

/**
 * Grundlage aller Munus-Modelle: deutsche Namen für Zeitstempel und Bearbeiter; jede Änderung
 * wird protokolliert.
 *
 * Tabellen werden mit $table ausdrücklich benannt, weil Laravel Tabellennamen sonst nach
 * englischen Regeln aus dem Klassennamen bildet.
 */
abstract class Modell extends Model
{
    use MitBearbeiter, MitProtokoll;

    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    /** Spalte für gelöschte Datensätze, falls ein Modell SoftDeletes nutzt. */
    public const DELETED_AT = 'geloescht_am';
}
