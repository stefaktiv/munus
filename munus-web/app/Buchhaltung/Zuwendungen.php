<?php

namespace App\Buchhaltung;

use App\Models\Buchung;
use App\Models\Einstellung;
use App\Models\Gemeinde;
use App\Models\Organisation;
use App\Models\Person;
use App\Models\Verband;
use App\Models\Zuwendungsbestaetigung;
use App\Models\ZuwendungsbestaetigungDoppel;
use App\Versand\Anschrift;
use Dompdf\Dompdf;
use Dompdf\Options;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\Relation;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use NumberFormatter;

/**
 * Zuwendungsbestätigungen (Munus 1: SQ_Ausgabe mit den Berichten 402, 421 und 423).
 *
 * Bestätigt werden Buchungen, deren Buchungsart das Merkmal „Spende“ hat, je Spender und Jahr.
 * Spender ist die Organisation der Buchung, sonst die Gemeinde, sonst die Person (bei
 * Spenden ist eine Person Pflicht; bei Organisation oder Gemeinde ist sie der Ansprechpartner). Beim
 * Ausstellen bekommt die Bestätigung eine Nummer, ihre Buchungen werden gesperrt, und das PDF
 * wird als Doppel gespeichert. Neu erzeugt wird nie: Eine Bestätigung wird ersetzt (neue
 * Nummer mit Vermerk) oder mit Begründung zurückgezogen.
 */
class Zuwendungen
{
    public const EINSTELLUNG = 'buchhaltung.zuwendungsbestaetigungen';

    /** Vorlagen nach den amtlichen Mustern */
    public const VORLAGEN = [
        'koerperschaft' => 'Steuerbegünstigte Körperschaft (§ 5 Abs. 1 Nr. 9 KStG, z. B. eingetragener Verein)',
        'oeffentlich' => 'Juristische Person des öffentlichen Rechts oder öffentliche Dienststelle (wie Munus 1)',
    ];

    public const BESCHEIDE = [
        'freistellung' => 'Freistellungsbescheid bzw. Anlage zum Körperschaftsteuerbescheid',
        'feststellung' => 'Feststellung der satzungsmäßigen Voraussetzungen nach § 60a AO',
    ];

    /** Höchstalter des Bescheids in Jahren (§ 63 Abs. 5 AO) */
    private const GUELTIGKEIT = ['freistellung' => 5, 'feststellung' => 3];

    private const VORGABEN = [
        'verband_id' => null, 'vorlage' => 'koerperschaft', 'zwecke' => null, 'finanzamt' => null, 'steuernummer' => null,
        'bescheid' => 'freistellung', 'bescheid_datum' => null, 'veranlagungszeitraum' => null,
        'ort' => null, 'unterzeichner' => null, 'funktion' => null, 'maschinell' => false,
    ];

    /** @return array<string, mixed> */
    public static function einstellungen(): array
    {
        return [...self::VORGABEN, ...array_intersect_key((array) Einstellung::wert(self::EINSTELLUNG), self::VORGABEN)];
    }

    /** @param  array<string, mixed>  $werte */
    public static function einstellungenSpeichern(array $werte): void
    {
        Einstellung::setzen(self::EINSTELLUNG, array_intersect_key([...self::VORGABEN, ...$werte], self::VORGABEN));
    }

    /** Was für das Ausstellen fehlt, als Meldungen; leer, wenn alles passt. @return list<string> */
    public static function maengel(?Carbon $stichtag = null): array
    {
        $e = self::einstellungen();
        $stichtag ??= today();
        $fehlt = [];
        if (! Verband::query()->whereKey($e['verband_id'])->exists()) {
            $fehlt[] = 'Der Aussteller (Verband) ist nicht gewählt.';
        }
        if (blank($e['zwecke'])) {
            $fehlt[] = 'Der begünstigte Zweck fehlt.';
        }
        if (blank($e['ort'])) {
            $fehlt[] = 'Der Ort der Ausstellung fehlt.';
        }
        if (! $e['maschinell'] && blank($e['unterzeichner'])) {
            $fehlt[] = 'Der Unterzeichner fehlt.';
        }
        if ($e['vorlage'] === 'koerperschaft') {
            if (blank($e['finanzamt']) || blank($e['steuernummer']) || blank($e['bescheid_datum'])) {
                $fehlt[] = 'Finanzamt, Steuernummer und Datum des Bescheids sind anzugeben.';
            } elseif (Carbon::parse($e['bescheid_datum'])->addYears(self::GUELTIGKEIT[$e['bescheid']] ?? 5)->lt($stichtag)) {
                $fehlt[] = 'Der Bescheid ist älter als '.(self::GUELTIGKEIT[$e['bescheid']] ?? 5).' Jahre; Bestätigungen werden dann nicht anerkannt (§ 63 Abs. 5 AO).';
            }
            if ($e['bescheid'] === 'freistellung' && blank($e['veranlagungszeitraum'])) {
                $fehlt[] = 'Der Veranlagungszeitraum des Freistellungsbescheids fehlt.';
            }
        }

        return $fehlt;
    }

    /** Spendenbuchungen eines Jahres, die noch in keiner gültigen Bestätigung stehen. @return Builder<Buchung> */
    public static function offeneBuchungen(int $jahr): Builder
    {
        return Buchung::query()
            ->whereHas('buchungsart', fn (Builder $a) => $a->where('spendenquittung', true))
            ->whereYear('datum', $jahr)
            ->where('betrag', '>', 0)
            ->whereNull('storno_von_id')->whereDoesntHave('storno')
            ->whereDoesntHave('zuwendungsbestaetigungen', fn (Builder $z) => $z->where('stand', Zuwendungsbestaetigung::GUELTIG));
    }

    /** Spender einer Buchung als [typ, id] oder null. @return array{string, int}|null */
    public static function spender(Buchung $buchung): ?array
    {
        return match (true) {
            $buchung->organisation_id !== null => ['organisation', $buchung->organisation_id],
            $buchung->gemeinde_id !== null => ['gemeinde', $buchung->gemeinde_id],
            $buchung->person_id !== null => ['person', $buchung->person_id],
            default => null,
        };
    }

    /**
     * Offene Zuwendungen eines Jahres je Spender.
     *
     * @return Collection<string, array{typ: string, id: int, name: string, anschrift: ?string, anzahl: int, summe: float}>
     */
    public static function offene(int $jahr): Collection
    {
        return self::offeneBuchungen($jahr)->get()
            ->filter(fn (Buchung $b): bool => self::spender($b) !== null)
            ->groupBy(fn (Buchung $b): string => implode(':', self::spender($b)))
            ->map(function (Collection $buchungen, string $schluessel): array {
                [$typ, $id] = explode(':', $schluessel);
                $inhaber = self::inhaber($typ, (int) $id);

                return ['typ' => $typ, 'id' => (int) $id, 'name' => $inhaber ? self::name($inhaber) : '?',
                    'anschrift' => $inhaber ? self::anschrift($inhaber) : null,
                    'anzahl' => $buchungen->count(), 'summe' => round((float) $buchungen->sum('betrag'), 2)];
            })
            ->sortBy('name', SORT_NATURAL | SORT_FLAG_CASE);
    }

    public static function inhaber(string $typ, int $id): Person|Organisation|Gemeinde|null
    {
        $klasse = Relation::getMorphedModel($typ);

        return in_array($klasse, [Person::class, Organisation::class, Gemeinde::class], true)
            ? $klasse::withTrashed()->find($id) : null;
    }

    public static function name(Model $inhaber): string
    {
        return match (true) {
            $inhaber instanceof Person => trim($inhaber->vorname.' '.$inhaber->nachname),
            $inhaber instanceof Gemeinde => $inhaber->bezeichnung(),
            default => (string) $inhaber->name,
        };
    }

    /** Aktuelle Anschrift in Zeilen (Straße, Ort) oder null. */
    public static function anschrift(Model $inhaber): ?string
    {
        $adresse = Anschrift::adresse($inhaber);
        if ($adresse === null || blank($adresse->ortszeile())) {
            return null;
        }

        return implode("\n", array_filter([$adresse->strasseUndNummer(), $adresse->ortszeile()]));
    }

    /** Stellt die Bestätigung für alle offenen Zuwendungen eines Spenders im Jahr aus. */
    public static function ausstellen(string $typ, int $id, int $jahr): Zuwendungsbestaetigung
    {
        return DB::transaction(function () use ($typ, $id, $jahr): Zuwendungsbestaetigung {
            $buchungen = self::offeneBuchungen($jahr)->lockForUpdate()->get()
                ->filter(fn (Buchung $b): bool => self::spender($b) === [$typ, $id]);

            return self::erzeugen($typ, $id, $jahr, $buchungen);
        });
    }

    /** Stellt für alle Spender eines Jahres aus; Spender ohne Anschrift werden übergangen. @return array{list<Zuwendungsbestaetigung>, list<string>} */
    public static function alleAusstellen(int $jahr): array
    {
        $erstellt = [];
        $uebergangen = [];
        foreach (self::offene($jahr) as $spender) {
            if ($spender['anschrift'] === null) {
                $uebergangen[] = $spender['name'];

                continue;
            }
            $erstellt[] = self::ausstellen($spender['typ'], $spender['id'], $jahr);
        }

        return [$erstellt, $uebergangen];
    }

    /** Ersetzt eine gültige Bestätigung durch eine neue mit neuer Nummer und aktueller Anschrift. */
    public static function ersetzen(Zuwendungsbestaetigung $alt): Zuwendungsbestaetigung
    {
        return DB::transaction(function () use ($alt): Zuwendungsbestaetigung {
            $alt = Zuwendungsbestaetigung::query()->lockForUpdate()->findOrFail($alt->id);
            if (! $alt->istGueltig()) {
                throw ValidationException::withMessages(['zuwendungsbestaetigung' => 'Nur eine gültige Bestätigung lässt sich ersetzen.']);
            }
            $alt->stand = Zuwendungsbestaetigung::ERSETZT;
            $alt->save();

            return self::erzeugen($alt->empfaenger_typ, $alt->empfaenger_id, $alt->jahr,
                $alt->buchungen()->withoutTrashed()->get(), $alt);
        });
    }

    /** Zieht eine gültige Bestätigung zurück; ihre Buchungen werden in offenen Jahren entsperrt. */
    public static function zurueckziehen(Zuwendungsbestaetigung $bestaetigung, string $grund): void
    {
        if (blank($grund)) {
            throw ValidationException::withMessages(['grund' => 'Bitte einen Grund angeben.']);
        }
        DB::transaction(function () use ($bestaetigung, $grund): void {
            $bestaetigung = Zuwendungsbestaetigung::query()->lockForUpdate()->findOrFail($bestaetigung->id);
            if (! $bestaetigung->istGueltig()) {
                throw ValidationException::withMessages(['zuwendungsbestaetigung' => 'Nur eine gültige Bestätigung lässt sich zurückziehen.']);
            }
            $bestaetigung->stand = Zuwendungsbestaetigung::ZURUECKGEZOGEN;
            $bestaetigung->zurueckgezogen_am = now();
            $bestaetigung->zurueckgezogen_grund = mb_substr(trim($grund), 0, 500);
            $bestaetigung->save();
            foreach ($bestaetigung->buchungen()->withoutTrashed()->get() as $buchung) {
                $buchung->entsperren();
            }
        });
    }

    /** @param  Collection<int, Buchung>  $buchungen */
    private static function erzeugen(string $typ, int $id, int $jahr, Collection $buchungen, ?Zuwendungsbestaetigung $ersetzt = null): Zuwendungsbestaetigung
    {
        if (($maengel = self::maengel()) !== []) {
            throw ValidationException::withMessages(['einstellungen' => 'Die Angaben für Zuwendungsbestätigungen sind unvollständig: '.implode(' ', $maengel)]);
        }
        if ($buchungen->isEmpty()) {
            throw ValidationException::withMessages(['buchungen' => 'Für diesen Spender gibt es im Jahr '.$jahr.' keine offenen Zuwendungen.']);
        }
        $inhaber = self::inhaber($typ, $id);
        $anschrift = $inhaber ? self::anschrift($inhaber) : null;
        if ($inhaber === null || $anschrift === null) {
            throw ValidationException::withMessages(['anschrift' => 'Für '.($inhaber ? self::name($inhaber) : 'den Spender').' ist keine gültige Anschrift hinterlegt.']);
        }

        $laufnummer = (int) Zuwendungsbestaetigung::query()->where('jahr', $jahr)->lockForUpdate()->max('laufnummer') + 1;
        $bestaetigung = Zuwendungsbestaetigung::query()->create([
            'jahr' => $jahr, 'laufnummer' => $laufnummer, 'nummer' => sprintf('%d-%04d', $jahr, $laufnummer),
            'empfaenger_typ' => $typ, 'empfaenger_id' => $id, 'empfaenger_name' => self::name($inhaber), 'empfaenger_anschrift' => $anschrift,
            'beginn' => $buchungen->min('datum'), 'ende' => $buchungen->max('datum'),
            'betrag' => round((float) $buchungen->sum('betrag'), 2), 'einzelbestaetigung' => $buchungen->count() === 1,
            'vorlage' => self::einstellungen()['vorlage'], 'ersetzt_id' => $ersetzt?->id,
        ]);
        $bestaetigung->buchungen()->attach($buchungen->modelKeys());
        foreach ($buchungen as $buchung) {
            if (! $buchung->gesperrt) {
                $buchung->sperren();
            }
        }
        ZuwendungsbestaetigungDoppel::speichern($bestaetigung, self::pdf($bestaetigung));

        return $bestaetigung;
    }

    /** Erzeugt das PDF (nur beim Ausstellen; danach gilt das Doppel). */
    private static function pdf(Zuwendungsbestaetigung $bestaetigung): string
    {
        $e = self::einstellungen();
        $verband = Verband::query()->find($e['verband_id']);
        $optionen = new Options;
        $optionen->setDefaultFont('DejaVu Sans');
        $optionen->setIsRemoteEnabled(false);
        $optionen->setTempDir(sys_get_temp_dir());
        $pdf = new Dompdf($optionen);
        $pdf->loadHtml(view('zuwendungen.bestaetigung', [
            'z' => $bestaetigung, 'e' => $e, 'verband' => $verband,
            'verbandAnschrift' => $verband ? self::anschrift($verband) : null,
            'buchungen' => $bestaetigung->buchungen()->with('buchungsart')->get(),
            'inWorten' => self::inWorten((float) $bestaetigung->betrag),
            'ersetzt' => $bestaetigung->ersetzt,
        ])->render());
        $pdf->setPaper('A4');
        $pdf->render();

        return (string) $pdf->output();
    }

    /** z. B. „einhundertfünfzig Euro und fünfzig Cent“ */
    public static function inWorten(float $betrag): string
    {
        $format = new NumberFormatter('de', NumberFormatter::SPELLOUT);
        $wort = fn (int $zahl): string => $zahl === 1 ? 'ein' : str_replace("\u{00AD}", '', (string) $format->format($zahl));
        $euro = (int) floor(round($betrag, 2));
        $cent = (int) round(($betrag - $euro) * 100);

        return $wort($euro).' Euro'.($cent > 0 ? ' und '.$wort($cent).' Cent' : '');
    }

    public static function euro(float|string $betrag): string
    {
        return number_format((float) $betrag, 2, ',', '.').' €';
    }
}
