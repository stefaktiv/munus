<?php

namespace App\Providers\Filament;

use App\Filament\Avatare\Initialen;
use App\Filament\Pages\Auth\Anmeldung;
use App\Filament\Pages\Auth\Profil;
use App\Http\Middleware\KennwortAendern;
use App\Http\Middleware\Tagesaufgaben;
use Filament\Http\Middleware\Authenticate;
use Filament\Http\Middleware\AuthenticateSession;
use Filament\Http\Middleware\DisableBladeIconComponents;
use Filament\Http\Middleware\DispatchServingFilamentEvent;
use Filament\Panel;
use Filament\PanelProvider;
use Filament\Support\Enums\Width;
use Filament\View\PanelsRenderHook;
use Illuminate\Contracts\Support\Htmlable;
use Illuminate\Contracts\View\View;
use Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse;
use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\PreventRequestForgery;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Illuminate\Session\Middleware\StartSession;
use Illuminate\Support\HtmlString;
use Illuminate\View\Middleware\ShareErrorsFromSession;

/**
 * Verwaltungsoberfläche von Munus (Filament). Sie liegt auf der Hauptadresse.
 */
class VerwaltungPanelProvider extends PanelProvider
{
    /** Farbtöne nach dem Gold des Munus-Logos (500 = #b78546). */
    public const GOLD = [
        50 => '#faf6ee', 100 => '#f3e9d6', 200 => '#e6d1aa', 300 => '#d7b77f', 400 => '#c79e5f',
        500 => '#b78546', 600 => '#9a6c36', 700 => '#7d562d', 800 => '#664628', 900 => '#553b24',
        950 => '#2f1f12',
    ];

    public function panel(Panel $panel): Panel
    {
        return $panel
            ->default()
            ->id('verwaltung')
            ->path('')
            ->brandName('Munus')
            ->login(Anmeldung::class)
            ->navigationGroups(['Freizeiten', 'Stammdaten', 'Buchhaltung', 'Versand', 'Kalender', 'Sonderfunktionen', 'Verwaltung'])
            ->topNavigation()
            ->maxContentWidth(Width::Full)
            ->profile(Profil::class, isSimple: false)
            ->colors(['primary' => self::GOLD])
            // Kopfzeile: Geschenk und Schriftzug; Anmeldeseite: das vollständige Logo.
            ->brandLogo(fn (): Htmlable|string => auth()->check()
                ? new HtmlString(view('marke')->render())
                : asset('bilder/munus-logo.png'))
            ->brandLogoHeight(fn (): string => auth()->check() ? '2.4rem' : '9rem')
            ->favicon(asset('favicon.ico'))
            ->renderHook(PanelsRenderHook::HEAD_END, fn (): View => view('kopf'))
            ->defaultAvatarProvider(Initialen::class)
            ->databaseTransactions()
            ->discoverResources(in: app_path('Filament/Resources'), for: 'App\Filament\Resources')
            ->discoverPages(in: app_path('Filament/Pages'), for: 'App\Filament\Pages')
            ->discoverWidgets(in: app_path('Filament/Widgets'), for: 'App\Filament\Widgets')
            ->widgets([])
            ->renderHook(PanelsRenderHook::FOOTER, fn (): View => view('fuss'))
            ->middleware([
                DisableBladeIconComponents::class,
                EncryptCookies::class,
                AddQueuedCookiesToResponse::class,
                StartSession::class,
                ShareErrorsFromSession::class,
                PreventRequestForgery::class,
                AuthenticateSession::class,
                SubstituteBindings::class,
                DispatchServingFilamentEvent::class,
            ])
            ->authMiddleware([
                Authenticate::class,
                KennwortAendern::class,
                Tagesaufgaben::class,
            ]);
    }
}
