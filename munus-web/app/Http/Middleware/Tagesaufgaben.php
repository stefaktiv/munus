<?php

namespace App\Http\Middleware;

use App\Online\AutomatischesAbholen;
use App\Support\Tagesaufgaben as Aufgaben;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Stößt nach der Antwort die täglichen Aufgaben und das automatische Abholen an (ohne Cron-Eintrag). */
class Tagesaufgaben
{
    public function handle(Request $request, Closure $next): Response
    {
        return $next($request);
    }

    public function terminate(Request $request, Response $response): void
    {
        if ($request->user() !== null) {
            Aufgaben::ausfuehren();
            AutomatischesAbholen::nachAnfrage($request->user());
        }
    }
}
