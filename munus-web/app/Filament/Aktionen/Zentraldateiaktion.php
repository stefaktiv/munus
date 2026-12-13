<?php

namespace App\Filament\Aktionen;

use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Qualifikation;
use App\Zentraldatei\Zentraldatei;
use Filament\Actions\Action;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\Select;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Support\Icons\Heroicon;
use InvalidArgumentException;

/**
 * Übernahme aus der Zentraldatei (Munus 1: „FÜZ Suchtreffer zentral“, „QF Suchtreffer zentral“):
 * Treffer anderer Verbände zur Person anzeigen und einen davon in die eigene Datenbank übernehmen.
 */
class Zentraldateiaktion
{
    public static function fuehrungszeugnisse(): Action
    {
        return self::basis('fuehrungszeugnisse')
            ->visible(fn (): bool => Zentraldatei::eingerichtet() && (bool) auth()->user()?->can('create', Fuehrungszeugnis::class))
            ->schema(fn (RelationManager $livewire): array => [
                Radio::make('eintrag')->label('Treffer')->required()
                    ->options(fn (): array => collect(self::treffer($livewire, 'fuehrungszeugnisse'))->mapWithKeys(fn (array $t): array => [
                        $t['id'] => $t['verband'].': ausgestellt am '.self::datum($t['ausgestellt_am'])
                            .($t['eingesehen_am'] ? ', eingesehen am '.self::datum($t['eingesehen_am']) : ''),
                    ])->all())
                    ->descriptions(fn (): array => collect(self::treffer($livewire, 'fuehrungszeugnisse'))
                        ->mapWithKeys(fn (array $t): array => [$t['id'] => 'Treffer '.Zentraldatei::TREFFERARTEN[$t['trefferart']]])->all()),
            ])
            ->action(function (array $data, RelationManager $livewire): void {
                try {
                    Zentraldatei::fuehrungszeugnisUebernehmen(self::person($livewire), (int) $data['eintrag']);
                } catch (InvalidArgumentException $e) {
                    Notification::make()->danger()->title('Nicht übernommen')->body($e->getMessage())->send();

                    return;
                }
                Notification::make()->success()->title('Führungszeugnis übernommen')->send();
            });
    }

    public static function qualifikationen(): Action
    {
        return self::basis('qualifikationen')
            ->visible(fn (RelationManager $livewire): bool => Zentraldatei::eingerichtet() && ! $livewire->isReadOnly()
                && (bool) auth()->user()?->can('create', Qualifikation::class))
            ->schema(fn (RelationManager $livewire): array => [
                Radio::make('eintrag')->label('Treffer')->required()->live()
                    ->options(fn (): array => collect(self::treffer($livewire, 'qualifikationen'))->mapWithKeys(fn (array $t): array => [
                        $t['id'] => $t['verband'].': '.$t['art'].($t['stufe'] ? ' ('.$t['stufe'].')' : '').self::gueltig($t),
                    ])->all())
                    ->descriptions(fn (): array => collect(self::treffer($livewire, 'qualifikationen'))
                        ->mapWithKeys(fn (array $t): array => [$t['id'] => 'Treffer '.Zentraldatei::TREFFERARTEN[$t['trefferart']]])->all())
                    ->afterStateUpdated(function (?string $state, Set $set) use ($livewire): void {
                        $t = collect(self::treffer($livewire, 'qualifikationen'))->firstWhere('id', (int) $state);
                        $set('art', Zentraldatei::katalogwert(Qualifikation::KATALOG_ART, $t['art'] ?? null));
                        $set('stufe', Zentraldatei::katalogwert(Qualifikation::KATALOG_STUFE, $t['stufe'] ?? null));
                    }),
                Select::make('art')->label('Als Qualifikation')->required()->native(false)
                    ->options(fn (): array => Katalogwert::auswahl(Qualifikation::KATALOG_ART))
                    ->helperText('Die Kataloge der Verbände können sich unterscheiden; bei gleichem Namen ist die Qualifikation vorgewählt.')
                    ->visible(fn (Get $get): bool => filled($get('eintrag'))),
                Select::make('stufe')->label('Stufe')->native(false)
                    ->options(fn (): array => Katalogwert::auswahl(Qualifikation::KATALOG_STUFE))
                    ->visible(fn (Get $get): bool => filled($get('eintrag'))),
            ])
            ->action(function (array $data, RelationManager $livewire): void {
                try {
                    Zentraldatei::qualifikationUebernehmen(self::person($livewire), (int) $data['eintrag'], (int) $data['art'],
                        filled($data['stufe'] ?? null) ? (int) $data['stufe'] : null);
                } catch (InvalidArgumentException $e) {
                    Notification::make()->danger()->title('Nicht übernommen')->body($e->getMessage())->send();

                    return;
                }
                Notification::make()->success()->title('Qualifikation übernommen')->send();
            });
    }

    /** @param  'fuehrungszeugnisse'|'qualifikationen'  $art */
    private static function basis(string $art): Action
    {
        return Action::make('zentraldatei')->label('Aus der Zentraldatei')->icon(Heroicon::OutlinedCircleStack)->color('gray')
            ->badge(fn (RelationManager $livewire): ?int => ($n = count(self::treffer($livewire, $art))) > 0 ? $n : null)
            ->modalHeading($art === 'fuehrungszeugnisse' ? 'Führungszeugnis aus der Zentraldatei übernehmen' : 'Qualifikation aus der Zentraldatei übernehmen')
            ->modalDescription(fn (RelationManager $livewire): string => self::treffer($livewire, $art) === []
                ? 'Bei anderen Verbänden ist zu dieser Person nichts gespeichert'.($art === 'fuehrungszeugnisse' ? ', das noch gültig ist.' : '.')
                : 'Gesucht wird anhand von Nachname, Vorname und Geburtsdatum. Bitte bei möglichen Treffern prüfen, ob es wirklich dieselbe Person ist.')
            ->modalSubmitActionLabel('Übernehmen')
            ->modalSubmitAction(fn (Action $aktion, RelationManager $livewire) => $aktion->visible(self::treffer($livewire, $art) !== []))
            ->modalWidth('2xl');
    }

    /** Treffer je Seitenaufruf nur einmal abfragen @return list<array<string, mixed>> */
    private static function treffer(RelationManager $livewire, string $art): array
    {
        static $zwischenspeicher = new \WeakMap;
        $zwischenspeicher[$livewire] ??= [];
        if (! array_key_exists($art, $zwischenspeicher[$livewire])) {
            try {
                $liste = Zentraldatei::suchen(self::person($livewire), $art);
            } catch (\Throwable) {
                $liste = [];
            }
            $zwischenspeicher[$livewire] = [...$zwischenspeicher[$livewire], $art => $liste];
        }

        return $zwischenspeicher[$livewire][$art];
    }

    private static function person(RelationManager $livewire): Person
    {
        /** @var Person */
        return $livewire->getOwnerRecord();
    }

    private static function datum(?string $datum): string
    {
        return $datum ? date('d.m.Y', strtotime($datum)) : '';
    }

    private static function gueltig(array $t): string
    {
        return match (true) {
            (bool) $t['gueltig_bis'] => ', gültig bis '.self::datum($t['gueltig_bis']),
            (bool) $t['gueltig_von'] => ', gültig ab '.self::datum($t['gueltig_von']),
            default => '',
        };
    }
}
