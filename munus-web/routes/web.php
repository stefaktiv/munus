<?php

use App\Http\Controllers\FreizeitlisteController;
use Illuminate\Support\Facades\Route;

// Die Verwaltungsoberfläche (Filament) liegt auf der Hauptadresse und registriert ihre Routen
// selbst (App\Providers\Filament\VerwaltungPanelProvider).

Route::get('/freizeiten/{freizeit}/listen/{liste}/{format}', FreizeitlisteController::class)
    ->name('freizeiten.liste');
