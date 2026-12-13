<?php

namespace App\Filament\Aktionen;

use App\Listen\Ausgabe;
use App\Listen\Stammdaten\Stammdatenliste;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\ToggleButtons;
use Filament\Resources\Pages\EditRecord;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Model;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** Aktion „Listen“ auf den Seiten von Gemeinde, Verband, Organisation und Person. */
class Stammdatenlisten
{
    /** @param  class-string<Model>  $modell */
    public static function aktion(string $modell): Action
    {
        $wertfeld = function (Get $get) use ($modell): ?array {
            $klasse = filled($get('liste')) ? Stammdatenliste::klasse($modell, (string) $get('liste')) : null;

            return $klasse ? $klasse::wertfeld() : null;
        };

        return Action::make('listen')->label('Listen')->icon(Heroicon::OutlinedDocumentArrowDown)->color('gray')
            ->modalHeading('Liste erstellen')->modalSubmitActionLabel('Erstellen')->modalWidth('lg')
            ->visible(fn (): bool => Stammdatenliste::auswahl($modell, auth()->user()) !== [])
            ->schema([
                Select::make('liste')->label('Liste')->required()->native(false)
                    ->options(fn (): array => Stammdatenliste::auswahl($modell, auth()->user()))->live(),
                Select::make('wert')->native(false)
                    ->label(fn (Get $get): ?string => $wertfeld($get)['bezeichnung'] ?? null)
                    ->options(fn (Get $get): array => $wertfeld($get)['optionen'] ?? [])
                    ->required(fn (Get $get): bool => $wertfeld($get)['pflicht'] ?? false)
                    ->visible(fn (Get $get): bool => $wertfeld($get) !== null),
                ToggleButtons::make('format')->label('Ausgabe')->required()->inline()->default('pdf')
                    ->options(Ausgabe::FORMATE)
                    ->icons(['pdf' => Heroicon::OutlinedDocumentText,
                        'xlsx' => Heroicon::OutlinedTableCells, 'rohdaten' => Heroicon::OutlinedCircleStack, 'docx' => Heroicon::OutlinedDocument]),
            ])
            ->action(function (array $data, EditRecord $livewire) use ($modell): StreamedResponse {
                $klasse = Stammdatenliste::klasse($modell, (string) $data['liste']);
                abort_unless($klasse !== null && $klasse::erlaubt(auth()->user()), 403);
                $wert = Stammdatenliste::wertPruefen($klasse, $data['wert'] ?? null);
                abort_if($wert === false, 422);

                [$inhalt, $dateiname, $mime] = Ausgabe::erzeugen(new $klasse($livewire->getRecord(), $wert), $data['format']);

                return response()->streamDownload(fn () => print ($inhalt), $dateiname, ['Content-Type' => $mime]);
            });
    }
}
