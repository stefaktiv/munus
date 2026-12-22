<?php

namespace App\Filament\Stammdaten;

use App\Filament\Buchhaltung\Loeschsperre;
use App\Filament\Kontaktdaten\AdressenRelationManager;
use App\Filament\Kontaktdaten\EmailadressenRelationManager;
use App\Filament\Kontaktdaten\KontenRelationManager;
use App\Filament\Kontaktdaten\RufnummernRelationManager;
use App\Models\Katalogwert;
use Closure;
use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Actions\RestoreAction;
use Filament\Actions\RestoreBulkAction;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Filters\TrashedFilter;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Collection;

/**
 * Wiederkehrende Felder, Spalten, Filter und Aktionen der Stammdaten.
 */
class Bausteine
{
    /**
     * Regel für das Feld „Höchstens weiblich“: Zusammen mit „Höchstens männlich“ dürfen es nicht
     * mehr Plätze sein als insgesamt (Munus 1). Ohne Gesamtzahl gibt es keine Grenze.
     */
    public static function platzsumme(string $gesamt, string $maennlich): Closure
    {
        return fn (Get $get): Closure => function (string $attribute, mixed $wert, Closure $fehler) use ($get, $gesamt, $maennlich): void {
            if (filled($get($gesamt)) && (int) $wert + (int) $get($maennlich) > (int) $get($gesamt)) {
                $fehler('Männliche und weibliche Plätze zusammen dürfen nicht mehr sein als die Höchstzahl ('.(int) $get($gesamt).').');
            }
        };
    }

    /** Auswahlfeld mit den aktuellen Werten eines Katalogs (plus dem gespeicherten Wert). */
    public static function katalogfeld(string $feld, string $beschriftung, int $katalog): Select
    {
        // Gespeicherter Wert als Zahl (verschlüsselte Felder liefern Text).
        $gespeichert = fn (?Model $record): ?int => is_numeric($record?->getAttribute($feld)) ? (int) $record->getAttribute($feld) : null;

        return Select::make($feld)->label($beschriftung)
            ->options(fn (?Model $record): array => Katalogwert::auswahl($katalog, $gespeichert($record)))
            ->in(fn (?Model $record): array => array_keys(Katalogwert::auswahl($katalog, $gespeichert($record))))
            ->searchable()->preload();
    }

    /** Tabellenspalte mit dem Klartext eines Katalogwerts. */
    public static function katalogspalte(string $feld, string $beschriftung, int $katalog): TextColumn
    {
        return TextColumn::make($feld)->label($beschriftung)
            ->formatStateUsing(fn (?int $state): ?string => Katalogwert::klartext($katalog, $state))
            ->sortable();
    }

    /** Filter auf einen Katalogwert (alle Werte, auch inaktuelle). */
    public static function katalogfilter(string $feld, string $beschriftung, int $katalog): SelectFilter
    {
        return SelectFilter::make($feld)->label($beschriftung)
            ->options(fn (): array => Katalogwert::query()->withoutGlobalScopes()->where('katalog', $katalog)
                ->orderBy('klartext')->pluck('klartext', 'wert')->all());
    }

    /**
     * Filter auf eine aktuelle Verknüpfung, z. B. Personen einer Gemeinde.
     *
     * @param  callable(): array<int, string>  $optionen
     */
    public static function verknuepfungsfilter(string $name, string $beschriftung, string $beziehung, callable $optionen): SelectFilter
    {
        $spalte = $name.'_id';

        return SelectFilter::make($name)->label($beschriftung)->options($optionen)->searchable()
            ->query(fn (Builder $query, array $data): Builder => blank($data['value'] ?? null) ? $query
                : $query->whereHas($beziehung, fn (Builder $q) => $q->where($spalte, $data['value'])->where('inaktuell', false)));
    }

    public static function homepage(): TextInput
    {
        return TextInput::make('homepage')->label('Homepage')->url()->maxLength(255)
            ->placeholder('https://www.example.org');
    }

    /**
     * Weltkugel, wenn eine Homepage eingetragen ist; Klick öffnet sie in einem neuen Reiter.
     * Nur http- und https-Adressen werden verlinkt, Angaben ohne Schema (z. B. aus Munus 1
     * „www.example.org“) bekommen https:// vorangestellt.
     */
    public static function homepagespalte(): IconColumn
    {
        return IconColumn::make('homepage')->label('Web')
            ->icon(fn (?string $state): ?Heroicon => self::webadresse($state) ? Heroicon::OutlinedGlobeAlt : null)
            ->color('primary')
            ->tooltip(fn (?string $state): ?string => self::webadresse($state))
            ->url(fn (Model $record): ?string => self::webadresse($record->getAttribute('homepage')), shouldOpenInNewTab: true);
    }

    /** Verlinkbare Webadresse oder null. */
    public static function webadresse(?string $eingabe): ?string
    {
        $eingabe = trim((string) $eingabe);
        if ($eingabe === '') {
            return null;
        }
        if (! preg_match('~^[a-z][a-z0-9+.-]*:~i', $eingabe)) {
            $eingabe = 'https://'.ltrim($eingabe, '/');
        }
        $schema = strtolower((string) parse_url($eingabe, PHP_URL_SCHEME));

        return in_array($schema, ['http', 'https'], true) && parse_url($eingabe, PHP_URL_HOST) ? $eingabe : null;
    }

    public static function aktuellspalte(): IconColumn
    {
        return IconColumn::make('aktuell')->label('Aktuell')->boolean()->sortable();
    }

    /** Standardmäßig nur aktuelle Datensätze. */
    public static function aktuellfilter(): TernaryFilter
    {
        return TernaryFilter::make('aktuell')->label('Aktuell')->default(true)
            ->trueLabel('Nur aktuelle')->falseLabel('Nur nicht aktuelle')->placeholder('Alle');
    }

    public static function geloeschtfilter(): TrashedFilter
    {
        return TrashedFilter::make()->label('Gelöschte')
            ->placeholder('Ohne gelöschte')->trueLabel('Mit gelöschten')->falseLabel('Nur gelöschte');
    }

    /** @return array<int, mixed> */
    public static function zeilenaktionen(): array
    {
        return [ViewAction::make()->iconButton()->hidden(fn (Model $record): bool => (bool) auth()->user()?->can('update', $record)), EditAction::make()->iconButton(), DeleteAction::make()->iconButton(), RestoreAction::make()->iconButton()];
    }

    /** @return array<int, mixed> */
    public static function sammelaktionen(): array
    {
        return [BulkActionGroup::make([
            DeleteBulkAction::make()->before(fn (DeleteBulkAction $action, Collection $records) => Loeschsperre::pruefen($action, $records)),
            RestoreBulkAction::make(),
        ])];
    }

    /**
     * Adressen, Rufnummern, E-Mail-Adressen und Konten als Reiter unter dem Formular.
     *
     * @return list<class-string>
     */
    public static function kontaktdaten(): array
    {
        return [
            AdressenRelationManager::class, RufnummernRelationManager::class,
            EmailadressenRelationManager::class, KontenRelationManager::class,
        ];
    }

    /** Auch gelöschte Datensätze lassen sich öffnen (zum Wiederherstellen). */
    public static function mitGeloeschten(Builder $query): Builder
    {
        return $query->withTrashed();
    }
}
