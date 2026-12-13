<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Vorgeschalteter Kennwortschutz (HTTP-Basic) für Testumgebungen. Nur aktiv, wenn
 * TESTZUGANG_BENUTZER gesetzt ist. Ersetzt nicht die Anmeldung in Munus.
 */
class Testzugang
{
    public function handle(Request $request, Closure $next): Response
    {
        $benutzer = (string) config('munus.testzugang.benutzer');
        $kennwort = (string) config('munus.testzugang.kennwort');

        if ($benutzer === '') {
            return $next($request);
        }

        $gueltig = $kennwort !== ''
            && hash_equals($benutzer, (string) $request->getUser())
            && hash_equals($kennwort, (string) $request->getPassword());

        if (! $gueltig) {
            return response('Zugang nur für berechtigte Benutzer.', 401, [
                'WWW-Authenticate' => 'Basic realm="Munus Testumgebung", charset="UTF-8"',
                'X-Robots-Tag' => 'noindex, nofollow',
                'Content-Type' => 'text/plain; charset=UTF-8',
            ]);
        }

        $antwort = $next($request);
        $antwort->headers->set('X-Robots-Tag', 'noindex, nofollow');

        return $antwort;
    }
}
