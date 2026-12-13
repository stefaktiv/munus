<?php

namespace App\Filament\Resources\Buchungsjahre\Seiten;

use App\Filament\Resources\Buchungsjahre\BuchungsjahrResource;
use App\Models\Buchungsjahr;
use Filament\Actions\Action;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Filament\Support\Icons\Heroicon;

class BuchungsjahreVerwalten extends ManageRecords
{
    protected static string $resource = BuchungsjahrResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('abschliessen')->label('Jahr abschließen')->icon(Heroicon::OutlinedLockClosed)
                ->authorize(fn (): bool => (bool) auth()->user()?->can('create', Buchungsjahr::class))
                ->modalHeading('Buchungsjahr abschließen')
                ->modalDescription('Buchungen des Jahres lassen sich danach nicht mehr ändern, nur noch stornieren.')
                ->schema([
                    TextInput::make('jahr')->label('Jahr')->integer()->required()
                        ->minValue(1990)->maxValue(fn (): int => (int) today()->subYear()->year)
                        ->validationMessages(['max' => 'Das laufende Jahr lässt sich nicht abschließen.'])
                        ->default(fn (): int => (int) today()->subYear()->year)
                        ->rule(fn () => function (string $attribute, mixed $value, \Closure $fail): void {
                            if (Buchungsjahr::istGesperrt((int) $value)) {
                                $fail("Das Buchungsjahr {$value} ist bereits abgeschlossen.");
                            }
                        }),
                    Textarea::make('begruendung')->label('Begründung (freiwillig)')->maxLength(255),
                ])
                ->modalSubmitActionLabel('Abschließen')
                ->action(function (array $data): void {
                    Buchungsjahr::sperren((int) $data['jahr'], $data['begruendung'] ?? null);
                    Notification::make()->success()->title("Buchungsjahr {$data['jahr']} abgeschlossen")->send();
                }),
        ];
    }
}
