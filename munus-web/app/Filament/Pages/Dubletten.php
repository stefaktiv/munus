<?php

namespace App\Filament\Pages;

use App\Datenschutz\Dubletten as Suche;
use App\Datenschutz\Zusammenfuehren;
use App\Filament\Resources\Personen\PersonResource;
use App\Models\Kontaktdatum;
use App\Models\Person;
use App\Versand\Anschrift;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Radio;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Text;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\HtmlString;
use Illuminate\Validation\ValidationException;
use UnitEnum;

/**
 * Dubletten (Munus 1: Qualitätssicherung; Recht „Daten löschen“): doppelte Personen prüfen und
 * zusammenführen, doppelte Kontaktdaten zusammenführen und Kontaktdaten ohne Inhaber löschen.
 */
class Dubletten extends Page implements HasTable
{
    use InteractsWithTable;

    public const REITER = ['personen' => 'Personen', 'kontaktdaten' => 'Kontaktdaten'];

    protected static ?string $title = 'Dubletten';

    protected static ?string $slug = 'dubletten';

    protected static string|UnitEnum|null $navigationGroup = 'Sonderfunktionen';

    protected static ?int $navigationSort = 30;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentDuplicate;

    public string $reiter = 'personen';

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('daten.loeschen');
    }

    public function reiterWechseln(string $reiter): void
    {
        if (isset(self::REITER[$reiter])) {
            $this->reiter = $reiter;
            $this->resetTable();
        }
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Actions::make(collect(self::REITER)->map(fn (string $titel, string $schluessel): Action => Action::make('reiter_'.$schluessel)
                ->label($titel)->color(fn (): string => $this->reiter === $schluessel ? 'primary' : 'gray')
                ->action(fn () => $this->reiterWechseln($schluessel)))->values()->all()),
            Text::make(fn (): string => $this->reiter === 'personen'
                ? 'Personen mit gleichem Geburtsdatum und gleichem Nachnamen oder Vornamen. Paare, die beide als Zwilling markiert sind oder als '
                    .'„kein Doppel“ geprüft wurden, erscheinen nicht. Beim Zusammenführen gehen Kontaktdaten, Zuordnungen, Anmeldungen, Buchungen '
                    .'und alles Weitere auf die bleibende Person über; die andere wird endgültig gelöscht.'
                : 'Gleiche Adressen, Rufnummern, E-Mail-Adressen und Konten, die mehrfach gespeichert sind, und Kontaktdaten, die niemandem mehr '
                    .'zugeordnet sind. Beim Zusammenführen bleibt der älteste Datensatz; alle Inhaber werden ihm zugeordnet.'),
            EmbeddedTable::make(),
        ]);
    }

    public function table(Table $table): Table
    {
        return $this->reiter === 'kontaktdaten' ? $this->kontakttabelle($table) : $this->personentabelle($table);
    }

    private function personentabelle(Table $table): Table
    {
        return $table
            ->records(function (int|string $page, int|string $recordsPerPage): LengthAwarePaginator {
                $paare = Suche::personenpaare();
                $proSeite = (int) $recordsPerPage ?: 25;
                $seite = array_slice($paare, ((int) $page - 1) * $proSeite, $proSeite);
                $personen = Person::query()->whereIn('id', collect($seite)->flatMap(fn (array $p): array => [$p['a'], $p['b']]))
                    ->withCount('anmeldungen')->get()->keyBy('id');
                $zeilen = [];
                foreach ($seite as $paar) {
                    $a = $personen[$paar['a']] ?? null;
                    $b = $personen[$paar['b']] ?? null;
                    if ($a && $b) {
                        $zeilen[$paar['a'].'-'.$paar['b']] = ['key' => $paar['a'].'-'.$paar['b'], 'a' => $a->id, 'b' => $b->id,
                            'geburtsdatum' => $a->geburtsdatum?->format('d.m.Y'),
                            'person_a' => self::kurz($a), 'person_b' => self::kurz($b)];
                    }
                }

                return new LengthAwarePaginator($zeilen, count($paare), $proSeite, (int) $page);
            })
            ->emptyStateHeading('Keine möglichen Dubletten')
            ->columns([
                TextColumn::make('geburtsdatum')->label('Geburtsdatum'),
                TextColumn::make('person_a')->label('Person')->html(),
                TextColumn::make('person_b')->label('Mögliches Doppel')->html(),
            ])
            ->recordActions([
                Action::make('zusammenfuehren')->label('Zusammenführen')->icon(Heroicon::OutlinedArrowsPointingIn)->button()
                    ->modalHeading('Personen zusammenführen')->modalWidth('2xl')->modalSubmitActionLabel('Endgültig zusammenführen')
                    ->fillForm(fn (array $record): array => ['bleibt' => (string) $record['a']])
                    ->schema(fn (array $record): array => [
                        Radio::make('bleibt')->label('Diese Person bleibt')->required()->live()
                            ->options([(string) $record['a'] => self::auswahl($record['a']), (string) $record['b'] => self::auswahl($record['b'])]),
                        Text::make(fn (Get $get): HtmlString => new HtmlString(self::vorschau($record, (string) $get('bleibt')))),
                    ])
                    ->action(function (array $record, array $data): void {
                        [$bleibt, $geht] = self::paar($record, (string) $data['bleibt']);
                        try {
                            Zusammenfuehren::ausfuehren($bleibt, $geht);
                        } catch (ValidationException $v) {
                            Notification::make()->danger()->persistent()->title('Nicht zusammengeführt')
                                ->body(collect($v->errors())->flatten()->implode("\n"))->send();

                            return;
                        }
                        Notification::make()->success()->title('Zusammengeführt: '.$bleibt->name())
                            ->actions([Action::make('oeffnen')->label('Person öffnen')->url(PersonResource::getUrl('edit', ['record' => $bleibt]))])
                            ->send();
                        $this->resetTable();
                    }),
                Action::make('keinDoppel')->label('Kein Doppel')->icon(Heroicon::OutlinedHandThumbUp)->color('gray')
                    ->requiresConfirmation()->modalHeading('Kein Doppel')
                    ->modalDescription('Das Paar wird als geprüft vermerkt und erscheint nicht mehr in der Liste.')
                    ->action(function (array $record): void {
                        Suche::keinDoppel((int) $record['a'], (int) $record['b']);
                        Notification::make()->success()->title('Als „kein Doppel“ vermerkt')->send();
                        $this->resetTable();
                    }),
            ])
            ->paginated([25, 50, 100]);
    }

    private function kontakttabelle(Table $table): Table
    {
        return $table
            ->records(function (): array {
                $zeilen = [];
                foreach (Suche::KONTAKTARTEN as $art => [$klasse, $bezeichnung]) {
                    foreach (Suche::kontaktgruppen($art) as $ids) {
                        /** @var Kontaktdatum|null $kontakt */
                        $kontakt = $klasse::query()->find($ids[0]);
                        $key = $art.':'.implode(',', $ids);
                        $zeilen[$key] = ['key' => $key, 'art' => $art, 'ids' => $ids, 'bereich' => $bezeichnung,
                            'angabe' => (string) $kontakt?->bezeichnung(), 'anzahl' => count($ids).' Datensätze',
                            'inhaber' => collect($ids)->flatMap(fn (int $id): array => $klasse::query()->find($id)?->inhaberliste() ?? [])
                                ->unique()->implode("\n")];
                    }
                    $verwaist = Suche::verwaist($art);
                    if ($verwaist !== []) {
                        $key = 'verwaist:'.$art;
                        $zeilen[$key] = ['key' => $key, 'art' => $art, 'ids' => $verwaist, 'bereich' => $bezeichnung,
                            'angabe' => 'ohne Inhaber', 'anzahl' => count($verwaist).' Datensätze', 'inhaber' => ''];
                    }
                }

                return $zeilen;
            })
            ->emptyStateHeading('Keine doppelten oder verwaisten Kontaktdaten')
            ->columns([
                TextColumn::make('bereich')->label('Art'),
                TextColumn::make('angabe')->label('Angabe')->wrap(),
                TextColumn::make('anzahl')->label('Anzahl'),
                TextColumn::make('inhaber')->label('Inhaber')->wrap()
                    ->formatStateUsing(fn (?string $state): HtmlString => new HtmlString(nl2br(e((string) $state)))),
            ])
            ->recordActions([
                Action::make('kontakteZusammenfuehren')->label('Zusammenführen')->icon(Heroicon::OutlinedArrowsPointingIn)->button()
                    ->visible(fn (array $record): bool => ! str_starts_with($record['key'], 'verwaist:'))
                    ->requiresConfirmation()->modalHeading('Kontaktdaten zusammenführen')
                    ->modalDescription('Der älteste Datensatz bleibt, alle Inhaber werden ihm zugeordnet; die übrigen werden gelöscht. '
                        .'Unterscheiden sich die Datensätze in weiteren Angaben (z. B. „aktuell“ oder Hinweistext), gelten die des ältesten.')
                    ->action(function (array $record): void {
                        $anzahl = Suche::kontakteZusammenfuehren($record['art'], array_map('intval', $record['ids']));
                        Notification::make()->success()->title($anzahl.' doppelte(n) Datensatz/Datensätze entfernt')->send();
                        $this->resetTable();
                    }),
                Action::make('verwaisteLoeschen')->label('Löschen')->icon(Heroicon::OutlinedTrash)->color('danger')->button()
                    ->visible(fn (array $record): bool => str_starts_with($record['key'], 'verwaist:'))
                    ->requiresConfirmation()->modalHeading('Kontaktdaten ohne Inhaber löschen')
                    ->action(function (array $record): void {
                        $anzahl = Suche::verwaisteLoeschen($record['art']);
                        Notification::make()->success()->title($anzahl.' Datensätze gelöscht')->send();
                        $this->resetTable();
                    }),
            ])
            ->paginated(false);
    }

    /** Name mit Link, Adresse und Zahl der Anmeldungen */
    private static function kurz(Person $person): string
    {
        $adresse = Anschrift::adresse($person)?->bezeichnung();

        return '<a class="font-medium text-primary-600 hover:underline" href="'.e(PersonResource::getUrl('edit', ['record' => $person])).'">'
            .e($person->name()).'</a> <span class="text-gray-500">Nr. '.$person->id.'</span>'
            .($adresse ? '<br>'.e($adresse) : '')
            .'<br><span class="text-gray-500">'.$person->anmeldungen_count.' Anmeldung(en)</span>';
    }

    private static function auswahl(int $id): string
    {
        $person = Person::query()->find($id);

        return $person ? $person->name().' (Nr. '.$person->id.', angelegt '.$person->angelegt_am?->format('d.m.Y').')' : 'Nr. '.$id;
    }

    /** @param  array<string, mixed>  $record @return array{0: Person, 1: Person} */
    private static function paar(array $record, string $bleibt): array
    {
        $a = Person::query()->findOrFail((int) $record['a']);
        $b = Person::query()->findOrFail((int) $record['b']);

        return $bleibt === (string) $b->id ? [$b, $a] : [$a, $b];
    }

    /** @param  array<string, mixed>  $record */
    private static function vorschau(array $record, string $bleibt): string
    {
        [$bleibtPerson, $geht] = self::paar($record, $bleibt);
        $hindernisse = Zusammenfuehren::hindernisse($bleibtPerson, $geht);
        if ($hindernisse !== []) {
            return '<ul class="list-disc ps-5 text-sm text-danger-600 font-medium">'
                .collect($hindernisse)->map(fn (string $h): string => '<li>'.e($h).'</li>')->implode('').'</ul>';
        }
        $vorschau = Zusammenfuehren::vorschau($geht);
        $html = '<p class="text-sm">Von '.e($geht->name()).' (Nr. '.$geht->id.') werden übernommen:</p><ul class="list-disc ps-5 text-sm">';
        foreach ($vorschau as $was => $anzahl) {
            $html .= '<li>'.e($was).': '.$anzahl.'</li>';
        }
        if ($vorschau === []) {
            $html .= '<li>keine verknüpften Daten</li>';
        }

        return $html.'</ul><p class="text-sm mt-2">Leere Angaben der bleibenden Person werden ergänzt. Danach wird '.e($geht->name())
            .' endgültig gelöscht. Das lässt sich nicht rückgängig machen.</p>';
    }
}
