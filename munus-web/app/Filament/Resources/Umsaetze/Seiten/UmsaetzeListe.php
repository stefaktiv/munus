<?php

namespace App\Filament\Resources\Umsaetze\Seiten;

use App\Buchhaltung\Hibiscus;
use App\Buchhaltung\Kontoauszug;
use App\Filament\Resources\Buchungen\BuchungResource;
use App\Filament\Resources\Umsaetze\UmsatzResource;
use App\Filament\Stammdaten\OhnePfad;
use App\Models\Konto;
use App\Models\Umsatz;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Validation\ValidationException;
use Livewire\Features\SupportFileUploads\TemporaryUploadedFile;
use RuntimeException;

class UmsaetzeListe extends ListRecords
{
    use OhnePfad;

    protected static string $resource = UmsatzResource::class;

    public function getTabs(): array
    {
        $verbucht = Umsatz::verbuchtSql();
        $ohneGeloeschte = fn (Builder $q) => $q->whereNull('umsaetze.geloescht_am')->where('umsaetze.anfangsbestand', false);

        return [
            'alle' => Tab::make('Alle'),
            'offen' => Tab::make('Offen')->modifyQueryUsing(fn (Builder $query) => $ohneGeloeschte($query)->whereRaw("{$verbucht} = 0")),
            'teilweise' => Tab::make('Teilweise verbucht')->modifyQueryUsing(fn (Builder $query) => $ohneGeloeschte($query)
                ->whereRaw("{$verbucht} <> 0")->whereRaw("{$verbucht} <> umsaetze.betrag")),
            'verbucht' => Tab::make('Verbucht')->modifyQueryUsing(fn (Builder $query) => $ohneGeloeschte($query)->whereRaw("{$verbucht} = umsaetze.betrag")),
        ];
    }

    /** Finanzkonten ohne Anfangsbestand und ohne Umsätze. @return array<int, string> */
    public static function kontenOhneAnfangsbestand(): array
    {
        return Umsatz::finanzkonten()->whereDoesntHave('umsaetze')->get()
            ->mapWithKeys(fn (Konto $k): array => [$k->id => Umsatz::kontobezeichnung($k)])->all();
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('einlesen')->label('Kontoauszug einlesen')->icon(Heroicon::OutlinedArrowUpTray)
                ->visible(fn (): bool => (bool) auth()->user()?->can('create', Umsatz::class))
                ->modalDescription('Kontoauszüge im Format CAMT.053 als XML-Datei oder als ZIP-Datei mit mehreren Auszügen. '
                    .'Das Konto muss als Bankverbindung mit „Onlinebanking“ angelegt sein. Schon vorhandene Umsätze werden übersprungen.')
                ->schema([
                    FileUpload::make('datei')->label('Datei')->required()->storeFiles(false)
                        ->acceptedFileTypes(['text/xml', 'application/xml', 'application/zip', 'application/x-zip-compressed', '.xml', '.zip'])
                        ->maxSize(20480),
                ])
                ->modalSubmitActionLabel('Einlesen')
                ->action(function (array $data, Action $action): void {
                    /** @var TemporaryUploadedFile $datei */
                    $datei = $data['datei'];
                    try {
                        $auszug = (new Kontoauszug)->datei($datei->getRealPath(), $datei->getClientOriginalName());
                    } catch (RuntimeException|ValidationException $fehler) {
                        Notification::make()->danger()->title('Nicht eingelesen')->persistent()
                            ->body($fehler instanceof ValidationException ? implode(' ', $fehler->validator->errors()->all()) : $fehler->getMessage())->send();
                        $action->halt();

                        return;
                    }
                    Notification::make()->success()->title('Kontoauszug eingelesen')->persistent()
                        ->body(implode(' ', array_filter([
                            $auszug->eingelesen === 1 ? '1 Umsatz eingelesen.' : "{$auszug->eingelesen} Umsätze eingelesen.",
                            $auszug->doppelt > 0 ? ($auszug->doppelt === 1 ? '1 Umsatz war schon vorhanden.' : "{$auszug->doppelt} Umsätze waren schon vorhanden.") : '',
                            $auszug->uebergangen > 0 ? ($auszug->uebergangen === 1 ? '1 Umsatz wurde nicht eingelesen:' : "{$auszug->uebergangen} Umsätze wurden nicht eingelesen:") : '',
                            ...$auszug->hinweise,
                        ])))->send();
                }),
            Action::make('hibiscus')->label('Umsätze aus Hibiscus holen')->icon(Heroicon::OutlinedArrowDownTray)->color('gray')
                ->visible(fn (): bool => Hibiscus::eingerichtet() && (bool) auth()->user()?->can('create', Umsatz::class))
                ->requiresConfirmation()->modalIcon(Heroicon::OutlinedArrowDownTray)->modalHeading('Umsätze aus Hibiscus holen')
                ->modalDescription('Munus holt die neuen Umsätze aller Konten, die als Bankverbindung mit „Onlinebanking“ angelegt sind. '
                    .'Vormerkbuchungen und schon übernommene Umsätze werden übersprungen.')
                ->modalSubmitActionLabel('Holen')
                ->action(function (): void {
                    try {
                        $abruf = (new Hibiscus)->abholen();
                    } catch (RuntimeException $fehler) {
                        Notification::make()->danger()->title('Nicht abgeholt')->persistent()->body($fehler->getMessage())->send();

                        return;
                    }
                    Notification::make()->success()->title('Umsätze aus Hibiscus')->persistent()
                        ->body(implode(' ', array_filter([
                            $abruf->eingelesen === 0 ? 'Keine neuen Umsätze.' : ($abruf->eingelesen === 1 ? '1 Umsatz übernommen.' : "{$abruf->eingelesen} Umsätze übernommen."),
                            $abruf->doppelt > 0 ? ($abruf->doppelt === 1 ? '1 Umsatz war schon vorhanden.' : "{$abruf->doppelt} Umsätze waren schon vorhanden.") : '',
                            $abruf->uebergangen > 0 ? ($abruf->uebergangen === 1 ? '1 Umsatz wurde nicht übernommen:' : "{$abruf->uebergangen} Umsätze wurden nicht übernommen:") : '',
                            ...$abruf->hinweise,
                        ])))->send();
                }),
            CreateAction::make()->label('Umsatz erfassen')->modalHeading('Umsatz erfassen')->modalSubmitActionLabel('Speichern')->createAnother(false)
                ->modalDescription('Für Barkassen und für Bankumsätze, die nicht eingelesen werden können.')
                ->using(fn (array $data, CreateAction $action): Umsatz => BuchungResource::sicher($action, fn (): Umsatz => Umsatz::query()->create($data))),
            Action::make('anfangsbestand')->label('Anfangsbestand erfassen')->icon(Heroicon::OutlinedFlag)->color('gray')
                ->visible(fn (): bool => (bool) auth()->user()?->can('create', Umsatz::class) && self::kontenOhneAnfangsbestand() !== [])
                ->modalDescription('Stand eines Finanzkontos beim Start mit Munus. Er ist der früheste Umsatz des Kontos, wird nicht verbucht und lässt sich nur ändern, solange das Konto keine weiteren Umsätze hat. Beim Einlesen des ersten Kontoauszugs wird er aus dem Anfangssaldo übernommen.')
                ->schema([
                    Select::make('konto_id')->label('Finanzkonto')->required()->native(false)->options(fn (): array => self::kontenOhneAnfangsbestand()),
                    DatePicker::make('buchungstag')->label('Stand am')->required()->default(fn (): string => today()->startOfYear()->toDateString()),
                    TextInput::make('betrag')->label('Betrag')->required()->numeric()->suffix('€'),
                ])
                ->modalSubmitActionLabel('Speichern')
                ->action(function (array $data, Action $action): void {
                    BuchungResource::sicher($action, fn (): Umsatz => Umsatz::anfangsbestandErfassen((int) $data['konto_id'], $data['buchungstag'], (float) $data['betrag']));
                    Notification::make()->success()->title('Anfangsbestand gespeichert')->send();
                }),
        ];
    }
}
