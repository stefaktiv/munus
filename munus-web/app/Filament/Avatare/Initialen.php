<?php

namespace App\Filament\Avatare;

use Filament\AvatarProviders\Contracts\AvatarProvider;
use Filament\Facades\Filament;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/**
 * Avatar mit den Initialen, ohne externen Dienst (Filament lädt sonst Bilder von
 * ui-avatars.com und gibt dabei Namen an Dritte weiter).
 */
class Initialen implements AvatarProvider
{
    public function get(Model $record): string
    {
        $initialen = Str::of(Filament::getNameForDefaultAvatar($record))
            ->squish()->explode(' ')
            ->map(fn (string $teil): string => mb_strtoupper(mb_substr($teil, 0, 1)))
            ->take(2)->implode('');

        $svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" fill="#9a6c36"/>'
            .'<text x="50%" y="50%" dy=".35em" text-anchor="middle" font-family="sans-serif" font-size="26" fill="#fff">'
            .e($initialen).'</text></svg>';

        return 'data:image/svg+xml;base64,'.base64_encode($svg);
    }
}
