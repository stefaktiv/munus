<?php

namespace App\Stammdaten;

use App\Filament\Resources\Gemeinden\GemeindeResource;
use App\Filament\Resources\Jugendringe\JugendringResource;
use App\Filament\Resources\Organisationen\OrganisationResource;
use App\Filament\Resources\Personen\PersonResource;
use App\Filament\Resources\Verbaende\VerbandResource;
use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Kontaktdatum;
use App\Models\Konto;
use App\Models\Rufnummer;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Recherche (Munus 1: Suche nach Adresse, E-Mail-Adresse, Konto und Rufnummer): Wem gehört eine
 * Angabe? Gesucht wird in den Kontaktdaten; zu jedem Treffer erscheinen alle Inhaber.
 */
class Recherche
{
    public const ARTEN = [
        'rufnummer' => 'Rufnummer',
        'emailadresse' => 'E-Mail-Adresse',
        'adresse' => 'Adresse',
        'konto' => 'Konto',
    ];

    /** Felder je Art */
    public const FELDER = [
        'rufnummer' => ['begriff'],
        'emailadresse' => ['begriff'],
        'adresse' => ['strasse', 'hausnummer', 'plz', 'ort'],
        'konto' => ['begriff'],
    ];

    public const HOECHSTENS = 200;

    private const KLASSEN = [
        'rufnummer' => Rufnummer::class,
        'emailadresse' => Emailadresse::class,
        'adresse' => Adresse::class,
        'konto' => Konto::class,
    ];

    private const RESSOURCEN = [
        'person' => PersonResource::class,
        'gemeinde' => GemeindeResource::class,
        'verband' => VerbandResource::class,
        'jugendring' => JugendringResource::class,
        'organisation' => OrganisationResource::class,
    ];

    /** Sind genug Angaben für eine Suche vorhanden? */
    public static function ausreichend(string $art, array $angaben): bool
    {
        return match ($art) {
            'rufnummer' => strlen(self::ziffern((string) ($angaben['begriff'] ?? ''))) >= 4,
            'emailadresse', 'konto' => mb_strlen(trim((string) ($angaben['begriff'] ?? ''))) >= 3,
            'adresse' => mb_strlen(trim((string) ($angaben['strasse'] ?? ''))) >= 3 || mb_strlen(trim((string) ($angaben['ort'] ?? ''))) >= 2
                || strlen(trim((string) ($angaben['plz'] ?? ''))) >= 3,
            default => false,
        };
    }

    /**
     * Treffer mit ihren Inhabern, eine Zeile je Kontaktdatum und Inhaber. Kontaktdaten ohne
     * Inhaber erscheinen mit leerem Inhaber.
     *
     * @return list<array{key: string, angabe: string, angabe_aktuell: bool, typ: string, inhaber: ?string, url: ?string, zuordnung_aktuell: bool, inaktuell_seit: ?string}>
     */
    public static function suchen(string $art, array $angaben, bool $auchInaktuelle = false): array
    {
        $klasse = self::KLASSEN[$art] ?? null;
        if ($klasse === null || ! self::ausreichend($art, $angaben)) {
            return [];
        }

        $abfrage = $klasse::query()->when(! $auchInaktuelle, fn (Builder $q) => $q->where('aktuell', true));
        self::bedingungen($art, $abfrage, $angaben);
        /** @var Collection<int, Kontaktdatum> $treffer */
        $treffer = $abfrage->orderBy('id')->limit(self::HOECHSTENS)->get();
        if ($treffer->isEmpty()) {
            return [];
        }

        $zuordnungen = DB::table($klasse::zuordnungstabelle())->whereIn($art.'_id', $treffer->modelKeys())
            ->when(! $auchInaktuelle, fn ($q) => $q->where('inaktuell', false))
            ->orderBy('inhaber_typ')->orderBy('inhaber_id')
            ->get([$art.'_id as kontakt_id', 'inhaber_typ', 'inhaber_id', 'inaktuell', 'inaktuell_seit'])
            ->groupBy('kontakt_id');

        $inhaber = [];
        foreach ($zuordnungen->flatten(1)->groupBy('inhaber_typ') as $typ => $zeilen) {
            $modell = Relation::getMorphedModel($typ);
            if ($modell !== null) {
                $inhaber[$typ] = $modell::query()->whereIn('id', $zeilen->pluck('inhaber_id')->unique())->get()->keyBy('id');
            }
        }

        $ergebnis = [];
        foreach ($treffer as $kontakt) {
            $zeilen = $zuordnungen->get($kontakt->getKey(), collect());
            if ($zeilen->isEmpty()) {
                if ($auchInaktuelle) {
                    $ergebnis[] = self::zeile($kontakt, null, null, true, null);
                }

                continue;
            }
            foreach ($zeilen as $zeile) {
                $datensatz = $inhaber[$zeile->inhaber_typ][$zeile->inhaber_id] ?? null;
                if ($datensatz === null) {
                    continue; // gelöscht (Papierkorb) oder unbekannter Typ
                }
                $ressource = self::RESSOURCEN[$zeile->inhaber_typ] ?? null;
                $ergebnis[] = self::zeile($kontakt, $zeile->inhaber_typ, $datensatz,
                    ! $zeile->inaktuell, $zeile->inaktuell_seit ? date('d.m.Y', strtotime((string) $zeile->inaktuell_seit)) : null,
                    $ressource ? $ressource::getUrl('edit', ['record' => $datensatz]) : null);
            }
        }

        return $ergebnis;
    }

    /** Rufnummer ohne Landesvorwahl und führende Null, nur Ziffern (+49 171 1234 → 1711234) */
    public static function rufnummerNormalisiert(string $eingabe): string
    {
        $eingabe = trim($eingabe);
        $ziffern = self::ziffern($eingabe);
        if (str_starts_with($eingabe, '+') || str_starts_with($ziffern, '00')) {
            $ziffern = (string) preg_replace('/^(00)?49/', '', $ziffern);
        }

        return ltrim($ziffern, '0');
    }

    private static function bedingungen(string $art, Builder $abfrage, array $angaben): void
    {
        $begriff = trim((string) ($angaben['begriff'] ?? ''));
        $like = fn (string $wert): string => '%'.addcslashes(mb_strtolower($wert), '%_\\').'%';

        match ($art) {
            'rufnummer' => $abfrage->whereRaw("TRIM(LEADING '0' FROM ".self::sqlZiffern("CONCAT(COALESCE(vorwahl, ''), COALESCE(rufnummer, ''), COALESCE(durchwahl, ''))").') LIKE ?',
                ['%'.self::rufnummerNormalisiert($begriff).'%']),
            'emailadresse' => $abfrage->whereRaw('LOWER(adresse) LIKE ?', [$like($begriff)]),
            'konto' => $abfrage->where(function (Builder $q) use ($begriff, $like): void {
                $kompakt = strtoupper((string) preg_replace('/\s+/', '', $begriff));
                $q->where('iban', 'like', '%'.addcslashes($kompakt, '%_\\').'%')
                    ->orWhereRaw('LOWER(inhaber) LIKE ?', [$like($begriff)])
                    ->orWhere('kontonummer', 'like', '%'.addcslashes(ltrim($kompakt, '0'), '%_\\').'%');
            }),
            'adresse' => self::adressbedingungen($abfrage, $angaben, $like),
        };
    }

    private static function adressbedingungen(Builder $abfrage, array $angaben, \Closure $like): void
    {
        $strasse = trim((string) ($angaben['strasse'] ?? ''));
        if ($strasse !== '') {
            // „Str.“ und „Straße“ gleich behandeln
            $kern = (string) preg_replace('/(str\.?|straße|strasse)$/iu', '', $strasse);
            $abfrage->whereRaw('LOWER(strasse) LIKE ?', [$like($kern !== '' ? $kern : $strasse)]);
        }
        $nummer = (int) ($angaben['hausnummer'] ?? 0);
        if ($nummer > 0) {
            $abfrage->where(fn (Builder $q) => $q->where('hausnummer_von', $nummer)
                ->orWhere(fn (Builder $b) => $b->where('hausnummer_von', '<=', $nummer)->where('hausnummer_bis', '>=', $nummer)));
        }
        if (filled($angaben['plz'] ?? null)) {
            $abfrage->where('plz', 'like', addcslashes(trim((string) $angaben['plz']), '%_\\').'%');
        }
        if (filled($angaben['ort'] ?? null)) {
            $abfrage->whereRaw('LOWER(ort) LIKE ?', [$like(trim((string) $angaben['ort']))]);
        }
    }

    /** Entfernt übliche Trennzeichen aus einem SQL-Ausdruck (läuft auf MariaDB und MySQL). */
    private static function sqlZiffern(string $ausdruck): string
    {
        foreach ([' ', '-', '/', '(', ')', '.', '+'] as $zeichen) {
            $ausdruck = "REPLACE({$ausdruck}, '{$zeichen}', '')";
        }

        return $ausdruck;
    }

    private static function ziffern(string $text): string
    {
        return (string) preg_replace('/\D+/', '', $text);
    }

    private static function zeile(Kontaktdatum $kontakt, ?string $typ, mixed $inhaber, bool $aktuell, ?string $seit, ?string $url = null): array
    {
        return [
            'key' => $kontakt::ART.'-'.$kontakt->getKey().'-'.($typ ?? 'ohne').'-'.($inhaber?->getKey() ?? 0),
            'angabe' => $kontakt->bezeichnung(),
            'angabe_aktuell' => (bool) $kontakt->aktuell,
            'typ' => $typ ? config('munus.inhabertypen.'.$typ, $typ) : '–',
            'inhaber' => $inhaber?->protokollhinweis() ?? 'niemandem zugeordnet',
            'url' => $url,
            'zuordnung_aktuell' => $aktuell,
            'inaktuell_seit' => $seit,
        ];
    }
}
