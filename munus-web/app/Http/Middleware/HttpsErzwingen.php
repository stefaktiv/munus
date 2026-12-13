<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Leitet http-Aufrufe auf https um, wenn APP_URL mit https beginnt.
 */
class HttpsErzwingen
{
    public function handle(Request $request, Closure $next): Response
    {
        if (! $request->secure() && str_starts_with((string) config('app.url'), 'https://')) {
            return redirect()->secure($request->getRequestUri(), 301);
        }

        return $next($request);
    }
}
