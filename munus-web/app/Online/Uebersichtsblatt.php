<?php

namespace App\Online;

use App\Models\Benutzer;
use App\Models\Person;
use App\Models\PersonGemeinde;
use App\Models\Protokolleintrag;
use App\Qr\QrCode;
use App\Versand\Anschrift;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;
use App\Vorlagen\Pdf;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;

/**
 * Übersichtsblatt der Gemeindemitarbeit (Munus 1: Bericht 130 „Überprüfung von
 * Mitarbeiterdaten“) für Mitarbeiter ohne E-Mail-Adresse: ein Brief je Gemeindezuordnung mit den
 * gespeicherten Angaben und Platz für Korrekturen. Ist die Onlinekomponente eingerichtet, kommt
 * ein QR-Code zum Ändern dazu; die Rückmeldung landet dann wie bei der Mail unter
 * „Mitarbeiterrückmeldungen“.
 */
final class Uebersichtsblatt
{
    public const SCHREIBEN = 'Übersichtsblatt der Gemeindemitarbeit';

    public function __construct(private Mitarbeiteraktualisierung $aktualisierung = new Mitarbeiteraktualisierung) {}

    /**
     * Ein PDF mit einem Blatt je Zuordnung. Gelöschte oder anonymisierte Personen und nicht mehr
     * aktuelle Zuordnungen werden übergangen.
     *
     * @param  Collection<int, PersonGemeinde>  $zuordnungen
     * @return array{pdf: string|null, anzahl: int, ohne_qr: list<string>}
     */
    public function erstellen(Collection $zuordnungen, Benutzer $benutzer, bool $mitQr = true): array
    {
        $blaetter = [];
        $ohneQr = [];
        $onlineFehler = null;
        foreach ($zuordnungen as $zuordnung) {
            $person = $zuordnung->person;
            if ($zuordnung->inaktuell || $person === null || $person->trashed() || $person->anonymisiert) {
                continue;
            }
            $link = null;
            if ($mitQr && Verbindung::eingerichtet() && $onlineFehler === null) {
                try {
                    $link = $this->aktualisierung->hochladen($zuordnung, $benutzer)['Link_aendern'] ?? null;
                } catch (OnlineFehler $f) {
                    $onlineFehler = $f;
                }
            }
            if ($mitQr && $link === null && Verbindung::eingerichtet()) {
                $ohneQr[] = $person->name();
            }
            $blaetter[] = self::blatt($zuordnung, $link);
            self::vermerken($person, $link !== null);
        }
        if ($blaetter === []) {
            return ['pdf' => null, 'anzahl' => 0, 'ohne_qr' => $ohneQr];
        }
        $verband = Fuehrungszeugnisanforderung::verband();

        return ['pdf' => Pdf::aus('versand.uebersichtsblatt', [
            'blaetter' => $blaetter, 'verband' => $verband, 'verbandZeilen' => $verband ? Anschrift::zeilen($verband) : null,
            'benutzer' => $benutzer,
        ]), 'anzahl' => count($blaetter), 'ohne_qr' => $ohneQr];
    }

    /** @return array<string, mixed> */
    public static function blatt(PersonGemeinde $zuordnung, ?string $link): array
    {
        $person = $zuordnung->person;
        $gemeinde = (string) $zuordnung->gemeinde?->bezeichnung();
        $adresse = Mitarbeiteraktualisierung::adresse($person);
        $nummern = Mitarbeiteraktualisierung::rufnummern($person);
        $geburt = trim(($person->geburtsdatum?->format('d.m.Y') ?? '').($person->geburtsort ? ' in '.$person->geburtsort : ''));

        return [
            'empfaenger' => Empfaengerauswahl::person($person),
            'anrede' => Empfaengerauswahl::person($person)->anrede(),
            'gemeinde' => $gemeinde,
            'angaben' => [
                'Name' => trim(($person->vorname ?? '').' '.($person->weitere_vornamen ?? '').' '.$person->nachname),
                'Geburtsname' => (string) $person->geburtsname,
                'Geburtstag und -ort' => $geburt,
                'Straße, Nr.' => (string) $adresse?->strasseUndNummer(),
                'PLZ, Ort' => (string) $adresse?->ortszeile(),
                'Telefon' => (string) $nummern['telefon']?->bezeichnung(),
                'Handy' => (string) $nummern['handy']?->bezeichnung(),
                'E-Mail-Adresse' => (string) Mitarbeiteraktualisierung::mailadresse($person)?->adresse,
                'Gemeinde' => $gemeinde,
                'Zugehörigkeit' => implode(', ', $zuordnung->arten()),
                'Aufgaben' => Mitarbeiteraktualisierung::aufgabentext($zuordnung),
            ],
            'link' => $link,
            'qr' => $link === null ? null : QrCode::datenUrl($link),
        ];
    }

    /** @param  Collection<int, PersonGemeinde>  $zuordnungen */
    public static function dateiname(Collection $zuordnungen): string
    {
        $erste = $zuordnungen->first();
        $zusatz = $zuordnungen->count() === 1 && $erste?->person ? $erste->person->name() : $zuordnungen->count().' Personen';

        return Str::slug('Übersichtsblatt Gemeindemitarbeit '.$zusatz, '-', 'de').'.pdf';
    }

    private static function vermerken(Person $person, bool $mitQr): void
    {
        Protokolleintrag::query()->create([
            'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::AUSGEGEBEN,
            'tabelle' => 'personen', 'datensatz_id' => $person->id, 'aenderungen' => null,
            'hinweis' => self::SCHREIBEN.' als PDF'.($mitQr ? ' mit QR-Code' : ''),
        ]);
    }
}
