<?php

namespace App\Filament\Resources\Buchungskonten\Seiten;

use App\Buchhaltung\Kostenrahmen;
use App\Filament\Resources\Buchungskonten\BuchungskontoResource;
use App\Models\Buchung;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Filament\Support\Icons\Heroicon;
use Illuminate\Validation\ValidationException;

class BuchungskontenVerwalten extends ManageRecords
{
    protected static string $resource = BuchungskontoResource::class;

    protected function getHeaderActions(): array
    {
        return [self::kostenrahmenAktion(), CreateAction::make()->label('Konto anlegen')->createAnother(false)];
    }

    /** Munus 1: „Kostenrahmen übernehmen“ aus dem Ist oder dem Kostenrahmen eines früheren Jahres. */
    public static function kostenrahmenAktion(): Action
    {
        return Action::make('kostenrahmen')->label('Kostenrahmen übernehmen')->icon(Heroicon::OutlinedDocumentDuplicate)->color('gray')
            ->authorize(fn (): bool => (bool) auth()->user()?->can('create', Buchung::class))
            ->modalHeading('Kostenrahmen übernehmen')->modalSubmitActionLabel('Übernehmen')
            ->modalDescription('Der Kostenrahmen des Zieljahres entsteht aus einem früheren Jahr. Übernommen werden nur Buchungskonten mit einem Wert; '
                .'ein vorhandener Kostenrahmen dieser Konten im Zieljahr wird überschrieben.')
            ->fillForm(fn (): array => ['quelljahr' => today()->year - 1, 'zieljahr' => today()->year, 'basis' => Kostenrahmen::SOLL])
            ->schema([
                TextInput::make('quelljahr')->label('Aus dem Jahr')->integer()->required()->minValue(2000)->maxValue(2100),
                TextInput::make('zieljahr')->label('Für das Jahr')->integer()->required()->minValue(2000)->maxValue(2100),
                Radio::make('basis')->label('Grundlage')->required()->options(Kostenrahmen::BASEN)
                    ->descriptions([Kostenrahmen::IST => 'Die tatsächlichen Werte; sie können ungerade sein.',
                        Kostenrahmen::SOLL => 'Die Planung des früheren Jahres, unabhängig davon, ob sie eingehalten wurde.']),
            ])
            ->action(function (array $data, Action $action): void {
                try {
                    $anzahl = Kostenrahmen::uebernehmen((int) $data['quelljahr'], (int) $data['zieljahr'], (string) $data['basis']);
                } catch (ValidationException $fehler) {
                    Notification::make()->danger()->title(implode(' ', $fehler->validator->errors()->all()))->send();
                    $action->halt();

                    return;
                }
                Notification::make()->success()->title("Kostenrahmen {$data['zieljahr']} für {$anzahl} Buchungskonten übernommen")->send();
            });
    }
}
