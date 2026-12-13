<?php

namespace App\Http\Middleware;

use App\Support\Tagesaufgaben as Aufgaben;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Stößt die täglichen Aufgaben nach der Antwort an (es gibt keinen Cron-Eintrag). */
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
        }
    }
}
