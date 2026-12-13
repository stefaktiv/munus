<?php

namespace App\Versand;

use App\Models\Anmeldung;
use App\Models\Freizeit;
use App\Models\Gemeinde;
use App\Models\Katalogwert;
use App\Models\Newsletter;
use App\Models\Newsletterabo;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\PersonGemeindeAufgabe;
use App\Models\PersonVerband;
use App\Models\Verband;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

/**
 * Empfängerkreise für Druck und Versand (Munus 1: Druckmenü und Newsletter): Teilnehmer oder
 * Mitarbeiter einer Freizeit, Mitarbeiter der Gemeinden nach Funktion, Mitarbeiter eines
 * Verbands, Geburtstage eines Monats, alle aktuellen Gemeinden, eine Auswahl aus der Personenliste
 * und (nur für Serienmails) die Abonnenten eines Newsletters.
 * Gelöschte und anonymisierte Personen fehlen immer; jede Person kommt nur einmal vor.
 */
class Empfaengerauswahl
{
    public const KREISE = [
        'teilnehmer' => 'Teilnehmer einer Freizeit',
        'mitarbeiter' => 'Mitarbeiter einer Freizeit',
        'gemeindemitarbeiter' => 'Mitarbeiter der Gemeinden (nach Funktion)',
        'verbandsmitarbeiter' => 'Mitarbeiter eines Verbands',
        'geburtstage' => 'Geburtstage eines Monats',
        'gemeinden' => 'Alle Gemeinden',
        'personen' => 'Auswahl aus der Personenliste',
        'newsletter' => 'Abonnenten eines Newsletters',
    ];

    /** Sitzungsschlüssel für die Auswahl aus der Personenliste */
    public const SITZUNG = 'versand.personen';

    /** @return array<int, string> */
    public static function freizeiten(): array
    {
        return Freizeit::query()->orderByDesc('beginn')->limit(300)->get()
            ->mapWithKeys(fn (Freizeit $f): array => [$f->id => $f->bezeichnung().($f->zeitraum() ? ' ('.$f->zeitraum().')' : '')])->all();
    }

    /** Funktionen aus Katalog 36 @return array<int, string> */
    public static function funktionen(): array
    {
        return Katalogwert::auswahl(PersonGemeindeAufgabe::KATALOG_FUNKTION);
    }

    /** Aktuelle Newsletter @return array<int, string> */
    public static function newsletter(): array
    {
        return Newsletter::query()->where('aktuell', true)->orderBy('titel')->pluck('titel', 'id')->all();
    }

    /**
     * Wird die Auswahl als Newsletter verschickt? Ja bei den Abonnenten eines Newsletters und
     * immer, wenn die Newslettersperre beachtet wird. Dann gehört in jede Mail ein Abmeldelink.
     *
     * @param  array<string, mixed>  $daten
     */
    public static function istNewsletter(array $daten): bool
    {
        return ($daten['kreis'] ?? null) === 'newsletter' || (bool) ($daten['newslettersperre'] ?? false);
    }

    /** @return array<int, string> */
    public static function verbaende(): array
    {
        return Verband::query()->orderBy('name')->pluck('name', 'id')->all();
    }

    /**
     * @param  array<string, mixed>  $daten  kreis, freizeit_id, funktionen, verband_id, monat, personen, newsletter_id, newslettersperre
     * @return Collection<int, Empfaenger>
     */
    public static function empfaenger(array $daten): Collection
    {
        $sperre = (bool) ($daten['newslettersperre'] ?? false);
        $kreis = (string) ($daten['kreis'] ?? '');

        if ($kreis === 'gemeinden') {
            return Gemeinde::query()->where('aktuell', true)->orderBy('name')->orderBy('ort')->get()
                ->map(fn (Gemeinde $g): Empfaenger => new Empfaenger('gemeinde', $g->id, $g->bezeichnung(), Anschrift::zeilen($g, $sperre),
                    email: Anschrift::mailadresse($g, $sperre)))
                ->values();
        }

        if ($kreis === 'newsletter') {
            return self::abonnenten((int) ($daten['newsletter_id'] ?? 0));
        }

        $zusatz = null;
        $personen = match ($kreis) {
            'teilnehmer', 'mitarbeiter' => self::freizeitpersonen($kreis, (int) ($daten['freizeit_id'] ?? 0)),
            'gemeindemitarbeiter' => self::gemeindemitarbeiter(array_map('intval', (array) ($daten['funktionen'] ?? []))),
            'verbandsmitarbeiter' => Person::query()->whereIn('id', PersonVerband::query()->where('inaktuell', false)
                ->when($daten['verband_id'] ?? null, fn (Builder $q, $id) => $q->where('verband_id', $id))->select('person_id')),
            'geburtstage' => Person::query()->where('geburtstag_im_kalender', true)->whereNotNull('geburtsdatum')
                ->whereMonth('geburtsdatum', (int) ($daten['monat'] ?? 0)),
            'personen' => Person::query()->whereIn('id', array_map('intval', (array) ($daten['personen'] ?? []))),
            default => Person::query()->whereRaw('1 = 0'),
        };
        if (in_array($kreis, ['teilnehmer', 'mitarbeiter'], true)) {
            $zusatz = Freizeit::query()->find((int) ($daten['freizeit_id'] ?? 0))?->bezeichnung();
        }

        return $personen->nichtAnonymisiert()->orderBy('nachname')->orderBy('vorname')->get()
            ->map(fn (Person $p): Empfaenger => self::person($p, $sperre, $zusatz, $kreis === 'geburtstage'))->values();
    }

    public static function person(Person $person, bool $newslettersperreBeachten = false, ?string $zusatz = null, bool $geburtstagssperreBeachten = false): Empfaenger
    {
        $vorname = $person->rufname ?: $person->vorname;

        return new Empfaenger('person', $person->id, trim(($vorname ?? '').' '.$person->nachname),
            Anschrift::zeilen($person, $newslettersperreBeachten), $vorname, $person->nachname, self::gemeindeVon($person), $zusatz,
            Anschrift::mailadresse($person, $newslettersperreBeachten, $geburtstagssperreBeachten), $person->geschlecht);
    }

    /**
     * Abonnenten eines Newsletters: laufende Abos an aktuellen Adressen ohne Newslettersperre.
     * Gehört die Adresse genau einer Person, gilt deren Anrede, sonst „Hallo“.
     *
     * @return Collection<int, Empfaenger>
     */
    public static function abonnenten(int $newsletterId): Collection
    {
        $newsletter = Newsletter::query()->find($newsletterId);
        if ($newsletter === null) {
            return collect();
        }

        return $newsletter->aktiveAbos()->with('emailadresse')->get()
            ->map(function (Newsletterabo $abo) use ($newsletter): Empfaenger {
                $mail = $abo->emailadresse;
                $personen = $mail->personen()->nichtAnonymisiert()->get();
                $person = $personen->count() === 1 ? $personen->first() : null;
                $vorname = $person ? ($person->rufname ?: $person->vorname) : null;

                return new Empfaenger('emailadresse', $mail->id, $person ? trim($vorname.' '.$person->nachname) : $mail->adresse, null,
                    $vorname, $person?->nachname, $person ? self::gemeindeVon($person) : null, $newsletter->titel, $mail->adresse, $person?->geschlecht);
            })
            ->sortBy(fn (Empfaenger $e): string => mb_strtolower(($e->nachname ?? '~').' '.$e->name))->values();
    }

    /** Kurzbeschreibung der Auswahl für das Versandprotokoll @param  array<string, mixed>  $daten */
    public static function beschreibung(array $daten): string
    {
        $kreis = (string) ($daten['kreis'] ?? '');
        $text = self::KREISE[$kreis] ?? $kreis;
        $zusatz = match ($kreis) {
            'teilnehmer', 'mitarbeiter' => Freizeit::query()->find((int) ($daten['freizeit_id'] ?? 0))?->bezeichnung(),
            'gemeindemitarbeiter' => implode(', ', array_intersect_key(self::funktionen(), array_flip(array_map('intval', (array) ($daten['funktionen'] ?? []))))) ?: 'alle Funktionen',
            'verbandsmitarbeiter' => self::verbaende()[(int) ($daten['verband_id'] ?? 0)] ?? 'alle Verbände',
            'geburtstage' => 'Monat '.(int) ($daten['monat'] ?? 0),
            'personen' => count((array) ($daten['personen'] ?? [])).' Personen',
            'newsletter' => Newsletter::query()->find((int) ($daten['newsletter_id'] ?? 0))?->titel,
            default => null,
        };

        return mb_substr($text.($zusatz ? ': '.$zusatz : ''), 0, 250);
    }

    /** Gemeinde der Person: zuerst die, in der sie Mitglied ist. */
    public static function gemeindeVon(Person $person): ?string
    {
        $zuordnung = PersonGemeinde::query()->with('gemeinde')->where('person_id', $person->id)->where('inaktuell', false)
            ->orderByDesc('mitglied')->orderBy('id')->first();

        return $zuordnung?->gemeinde?->bezeichnung();
    }

    private static function freizeitpersonen(string $kreis, int $freizeitId): Builder
    {
        $anmeldungen = Anmeldung::query()->where('freizeit_id', $freizeitId)->gueltig()->where('warteliste', false);
        $kreis === 'teilnehmer' ? $anmeldungen->teilnehmer() : $anmeldungen->mitarbeiter();

        return Person::query()->whereIn('id', $anmeldungen->select('person_id'));
    }

    /** @param  list<int>  $funktionen  leer: alle Funktionen */
    private static function gemeindemitarbeiter(array $funktionen): Builder
    {
        $zuordnungen = PersonGemeinde::query()->where('inaktuell', false)
            ->whereHas('aufgaben', fn (Builder $a) => $a->where('inaktuell', false)
                ->where(fn (Builder $q) => $q->whereNull('ende')->orWhereDate('ende', '>=', today()))
                ->when($funktionen !== [], fn (Builder $q) => $q->whereIn('funktion', $funktionen)));

        return Person::query()->whereIn('id', $zuordnungen->select('person_id'));
    }
}
