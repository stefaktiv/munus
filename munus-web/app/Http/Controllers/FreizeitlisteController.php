<?php

namespace App\Http\Controllers;

use App\Listen\Ausgabe;
use App\Listen\Freizeitliste;
use App\Models\Freizeit;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpFoundation\Response;

/** Liefert eine Freizeitliste als Datei zum Herunterladen. */
class FreizeitlisteController
{
    public function __invoke(Freizeit $freizeit, string $liste, string $format): Response
    {
        abort_unless(auth()->check(), 403);
        Gate::authorize('view', $freizeit);
        $klasse = Freizeitliste::klasse($liste);
        abort_unless($klasse !== null && $klasse::erlaubt(auth()->user()) && array_key_exists($format, Ausgabe::FORMATE), 404);

        $wert = Freizeitliste::wertPruefen($klasse, request()->query('wert'));
        abort_if($wert === false, 404);

        return Ausgabe::antwort(new $klasse($freizeit, $wert), $format);
    }
}
