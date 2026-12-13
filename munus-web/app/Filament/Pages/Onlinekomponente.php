<?php

namespace App\Filament\Pages;

use App\Models\Freizeit;
use App\Models\OnlineAbgleich;
use App\Online\Hochladen;
use App\Online\OnlineFehler;
use App\Online\Verbindung;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/**
 * Verbindung zur Onlinekomponente (Recht „online.verwalten“): Verbindungstest, Katalogwerte und
 * Verbandsliste hochladen, alle Freizeiten aktualisieren, Protokoll der Abgleiche.
 */
class Onlinekomponente extends Page implements HasTable
{
    use InteractsWithTable;

    protected static ?string $title = 'Onlinekomponente';

    protected static ?string $slug = 'onlinekomponente';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 85;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedGlobeAlt;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->darf('online.verwalten');
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Verbindung')
                ->description('Die Onlinekomponente ist der öffentliche Teil von Munus mit dem Anmeldeformular. Die Verwaltung lädt Freizeiten und Kataloge dorthin hoch und holt Anmeldungen ab; die Verbindung baut immer die Verwaltung auf.')
                ->columns(3)
                ->schema([
                    TextEntry::make('adresse')->label('Adresse')
                        ->state(fn (): string => Verbindung::eingerichtet() ? Verbindung::adresse() : 'Nicht eingerichtet')
                        ->url(fn (): ?string => Verbindung::eingerichtet() ? Verbindung::adresse().'/freizeitliste.php' : null, true)
                        ->helperText(fn (): ?string => Verbindung::eingerichtet() ? null
                            : 'Adresse und Schlüssel werden in den Einstellungen des Servers eingetragen (MUNUS_ONLINE_ADRESSE, MUNUS_ONLINE_SCHLUESSEL, siehe docs/onlinekomponente.md).'),
                    TextEntry::make('letzter_test')->label('Letzter Verbindungstest')
                        ->state(fn (): string => $this->letzter('verbindungstest')),
                    TextEntry::make('freizeiten')->label('Freizeiten online')
                        ->state(fn (): string => (string) Freizeit::query()->where('online', true)->count()),
                ]),
            EmbeddedTable::make(),
        ]);
    }

    /** @return list<Action> */
    protected function getHeaderActions(): array
    {
        $bereit = fn (): bool => Verbindung::eingerichtet();

        return [
            Action::make('verbindungstest')->label('Verbindung testen')->icon(Heroicon::OutlinedSignal)->visible($bereit)
                ->action(fn () => $this->ausfuehren(function (Hochladen $h): string {
                    $e = $h->verbindungstest();
                    $text = 'Die Verbindung funktioniert. Online sind '.$e['freizeiten'].' Freizeiten und '.$e['katalogwerte'].' Katalogwerte hinterlegt.';
                    if ($e['abweichung'] !== null && abs($e['abweichung']) > 60) {
                        $text .= ' Achtung: Die Uhr der Onlinekomponente weicht um '.$e['abweichung'].' Sekunden ab (erlaubt sind 300).';
                    }

                    return $text;
                })),
            Action::make('kataloge')->label('Katalogwerte hochladen')->icon(Heroicon::OutlinedArrowUpTray)->visible($bereit)
                ->requiresConfirmation()->modalHeading('Katalogwerte hochladen')
                ->modalDescription('Die Katalogwerte der Onlinekomponente werden durch die aktuellen ersetzt. Das ist nötig, wenn sich Kataloge geändert haben, die das Anmeldeformular nutzt (z. B. Art, Status, Religion, Geschlecht).')
                ->action(fn () => $this->ausfuehren(fn (Hochladen $h): string => $h->kataloge().' Katalogwerte hochgeladen.')),
            Action::make('freizeiten')->label('Freizeiten aktualisieren')->icon(Heroicon::OutlinedArrowPath)->visible($bereit)
                ->requiresConfirmation()->modalHeading('Alle Freizeiten aktualisieren')
                ->modalDescription('Alle Freizeiten, die online sind, werden mit ihren Optionen, Gruppen und Dokumenten erneut hochgeladen.')
                ->action(fn () => $this->ausfuehren(function (Hochladen $h): string {
                    $anzahl = 0;
                    foreach (Freizeit::query()->where('online', true)->orderBy('beginn')->get() as $freizeit) {
                        $h->freizeit($freizeit);
                        $anzahl++;
                    }

                    return $anzahl.' Freizeiten aktualisiert.';
                })),
            Action::make('verbandsliste')->label('Verbandsliste hochladen')->icon(Heroicon::OutlinedListBullet)->visible($bereit)
                ->requiresConfirmation()->modalHeading('Verbandsliste der App hochladen')
                ->modalDescription('Die Verbandsliste der App „Munus Freizeitanmeldung“ wird durch alle Verbände mit „In der App anzeigen“ und eingetragener Adresse ihrer Onlinekomponente ersetzt. Das gilt nur für die zentrale Onlinekomponente, die die Liste für alle Verbände führt.')
                ->action(fn () => $this->ausfuehren(fn (Hochladen $h): string => $h->verbandsliste().' Verbände in der Verbandsliste.')),
        ];
    }

    public function table(Table $table): Table
    {
        return $table
            ->heading('Protokoll der Abgleiche')
            ->query(OnlineAbgleich::query()->with(['freizeit', 'benutzer']))
            ->defaultSort('id', 'desc')
            ->columns([
                TextColumn::make('angelegt_am')->label('Zeitpunkt')->dateTime('d.m.Y H:i:s'),
                TextColumn::make('art')->label('Abgleich')->formatStateUsing(fn (string $state): string => OnlineAbgleich::ARTEN[$state] ?? $state),
                TextColumn::make('freizeit.titel')->label('Freizeit')->placeholder('–'),
                IconColumn::make('erfolgreich')->label('Erfolgreich')->boolean(),
                TextColumn::make('anzahl')->label('Einträge')->numeric(),
                TextColumn::make('meldung')->label('Meldung')->wrap()->placeholder('–'),
                TextColumn::make('benutzer.vorname')->label('Benutzer')
                    ->formatStateUsing(fn (OnlineAbgleich $record): string => (string) $record->benutzer?->name()),
            ])
            ->filters([
                SelectFilter::make('art')->label('Abgleich')->options(OnlineAbgleich::ARTEN),
                SelectFilter::make('erfolgreich')->label('Ergebnis')->options(['1' => 'Erfolgreich', '0' => 'Mit Fehler'])
                    ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                        : $query->where('erfolgreich', $data['value'] === '1')),
            ])
            ->paginated([25, 50, 100]);
    }

    private function letzter(string $art): string
    {
        $abgleich = OnlineAbgleich::query()->where('art', $art)->latest('id')->first();

        return $abgleich === null ? 'Noch nie'
            : $abgleich->angelegt_am->format('d.m.Y H:i').($abgleich->erfolgreich ? ', erfolgreich' : ', mit Fehler');
    }

    /** @param  callable(Hochladen): string  $aufgabe */
    private function ausfuehren(callable $aufgabe): void
    {
        try {
            $text = $aufgabe(app(Hochladen::class));
            Notification::make()->title($text)->success()->send();
        } catch (OnlineFehler $e) {
            Notification::make()->title('Abgleich fehlgeschlagen')->body($e->getMessage())->danger()->persistent()->send();
        }
        $this->resetTable();
    }
}
