<?php

namespace App\Http\Middleware;

use App\Models\Benutzer;
use Closure;
use Filament\Facades\Filament;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Leitet Benutzer mit Startkennwort auf ihr Profil um, bis sie das Kennwort geändert haben.
 */
class KennwortAendern
{
    public function handle(Request $request, Closure $next): Response
    {
        $benutzer = $request->user();
        $profil = Filament::getProfileUrl();

        if ($benutzer instanceof Benutzer && $benutzer->kennwort_aendern && $profil !== null
            && $request->url() !== $profil && ! $request->is('livewire*', 'logout')) {
            return redirect()->to($profil);
        }

        return $next($request);
    }
}
