<?php

namespace App\Briefe;

use App\Buchhaltung\Teilnehmerkonto;
use App\Models\Anmeldung;
use App\Models\Benutzer;
use App\Models\Brieftext;
use App\Models\Buchung;
use App\Models\Freizeit;
use App\Models\Katalogwert;
use App\Models\Person;
use App\Models\Ressource;
use App\Qr\GiroCode;
use App\Qr\QrCode;
use App\Versand\Empfaengerauswahl;
use App\Versand\Fuehrungszeugnisanforderung;
use Illuminate\Support\Carbon;

/**
 * Setzt ein Schreiben zu einer Anmeldung zusammen: Brieftext mit Platzhaltern, Absätze, die sich
 * nach der Anmeldung richten (Zahlungstext, Elternbestätigung, Warteliste, Stornokosten), und
 * GiroCode für den offenen Betrag.
 *
 * Fristen wie in Munus 1 (Funktion Zahlungstext): Beginnt die Freizeit in mehr als 30 Tagen,
 * ist die Anzahlung binnen 7 Tagen fällig und der Rest 20 Tage vor Beginn; bei 20 bis 30 Tagen
 * der ganze Betrag 20 Tage vor Beginn; danach umgehend.
 */
final class Bestaetigung
{
    /** Absätze, die aus der Anmeldung entstehen; stehen allein in einer Zeile des Brieftexts */
    public const ABSATZPLATZHALTER = ['Zahlungstext', 'Elternbestätigung', 'Stornotext', 'Zahlungsübersicht', 'Freizeitticket', 'Anmeldeübersicht'];

    public const ZAHLWEISE_BAR = 209;

    private Carbon $heute;

    private string $anrede;

    private Freizeit $freizeit;

    private Person $person;

    /** @var array{gebuehren: float, stornogebuehren: float, rabatte: float, bezahlt: float, storno_bezahlt: float, offen: float, anzahlung_offen: float|null} */
    private array $stand;

    private function __construct(private Anmeldung $anmeldung, private string $schluessel, private ?Benutzer $benutzer, ?Carbon $heute)
    {
        $this->heute = ($heute ?? today())->copy()->startOfDay();
        $this->freizeit = $anmeldung->freizeit;
        $this->person = $anmeldung->person;
        $this->stand = Teilnehmerkonto::stand($anmeldung);
    }

    public static function erstellen(Anmeldung $anmeldung, string $schluessel, ?Benutzer $benutzer = null, ?Carbon $heute = null): Brief
    {
        return (new self($anmeldung, $schluessel, $benutzer, $heute))->zusammensetzen(Brieftext::fuer($schluessel));
    }

    private function zusammensetzen(Brieftext $vorlage): Brief
    {
        $this->anrede = $vorlage->anrede === 'sie' ? 'sie' : 'du';
        $konto = $this->freizeit->zahlungskonto();
        [$girocode, $betrag] = $this->girocode();
        $werte = $this->werte($girocode !== null);

        $absaetze = [];
        foreach (preg_split('/\n\s*\n/', str_replace("\r", '', $vorlage->text)) as $absatz) {
            $absatz = trim($absatz);
            if ($absatz === '{Zahlungsübersicht}') {
                $absaetze[] = $this->zahlungsuebersicht();

                continue;
            }
            if ($absatz === '{Freizeitticket}') {
                $absaetze[] = $this->freizeitticket();

                continue;
            }
            if ($absatz === '{Anmeldeübersicht}') {
                $absaetze[] = $this->anmeldeuebersicht();

                continue;
            }
            foreach (preg_split('/\n\s*\n/', self::ersetzen($absatz, $werte)) as $teil) {
                if (trim($teil) !== '') {
                    $absaetze[] = trim($teil);
                }
            }
        }

        $formular = in_array($this->schluessel, Schreiben::MIT_FORMULAR, true) || $werte['Elternbestätigung'] !== '';

        return new Brief($this->anmeldung, $this->schluessel, $this->anrede, self::ersetzen($vorlage->betreff, $werte), $absaetze,
            $girocode === null ? null : QrCode::datenUrl($girocode), $betrag, $konto, $werte, $formular ? $this->formular() : null);
    }

    /** Angaben des Freizeittickets (Zeilen, Hinweise, QR-Code), z. B. für Wordvorlagen @return array{ticket: list<array{0: string, 1: string}>, hinweise: list<string>, qr: string} */
    public static function ticket(Anmeldung $anmeldung): array
    {
        return (new self($anmeldung, Schreiben::FREIZEITTICKET, null, null))->freizeitticket();
    }

    /** @param  array<string, string>  $werte */
    public static function ersetzen(string $text, array $werte): string
    {
        return strtr($text, array_combine(array_map(fn (string $p): string => '{'.$p.'}', array_keys($werte)), array_values($werte)));
    }

    /** Platzhalter für Brief, Betreff und Mail @return array<string, string> */
    private function werte(bool $mitGirocode): array
    {
        $f = $this->freizeit;
        $vorname = $this->person->rufname ?: $this->person->vorname;
        $datum = fn (?Carbon $d): string => $d?->format('d.m.Y') ?? '';
        $frist = $this->heute->copy()->addDays($this->schluessel === Schreiben::ANZAHLUNG ? 7 : 14);

        return [
            'Anrede' => $this->briefanrede(),
            'Vorname' => (string) $vorname,
            'Nachname' => (string) $this->person->nachname,
            'Name' => trim($vorname.' '.$this->person->nachname),
            'Freizeit' => $f->bezeichnung(),
            'zur Freizeit' => self::zurFreizeit($f),
            'Freizeitnummer' => (string) $f->id,
            'Beginn' => $datum($f->beginn),
            'Ende' => $datum($f->ende),
            'Ort' => (string) $f->ort,
            'Anmeldenummer' => (string) $this->anmeldung->id,
            'Anmeldedatum' => $datum($this->anmeldung->angemeldet_am),
            'Bestätigungsdatum' => $datum($this->anmeldung->teilnahmebestaetigung_am),
            'Stornodatum' => $datum($this->anmeldung->stornierung_am ?? $this->heute),
            'angefordert am' => $this->anmeldung->elternbestaetigung_angefordert_am
                ? ' (angefordert am '.$this->anmeldung->elternbestaetigung_angefordert_am->format('d.m.Y').')' : '',
            'erinnert am' => $this->anmeldung->angemahnt_am ? 'am '.$this->anmeldung->angemahnt_am->format('d.m.Y') : 'bereits',
            'Gruppe' => (string) $this->gruppe()?->titel,
            'Gruppenleiter' => (string) $this->gruppenleiter(),
            'durch Gruppenleiter' => $this->anmeldung->gruppenanmeldung && $this->gruppenleiter()
                ? $this->form(' über Deinen Gruppenleiter ', ' über Ihren Gruppenleiter ').$this->gruppenleiter() : '',
            'Rückgabe' => $this->rueckgabe(14),
            'Verband' => (string) Fuehrungszeugnisanforderung::verband()?->name,
            'Benutzer' => (string) $this->benutzer?->name(),
            'Schreiben' => Schreiben::ALLE[$this->schluessel][2] ?? Schreiben::bezeichnung($this->schluessel),
            'Betrag' => Buchung::euro(max(0, $this->stand['offen'])),
            'Anzahlung' => Buchung::euro($this->stand['anzahlung_offen'] ?? 0),
            'Stornokosten' => Buchung::euro($this->stand['stornogebuehren']),
            'Frist' => $frist->format('d.m.Y'),
            'Zahlungsziel' => $this->zahlungsziel()->format('d.m.Y'),
            'Verwendungszweck' => $this->verwendungszweck(),
            'Wartelistenplatz' => $this->wartelistenplatz(),
            'Zahlungstext' => $this->zahlungstext($mitGirocode),
            'Elternbestätigung' => $this->elternbestaetigung(),
            'Stornotext' => $this->stornotext($mitGirocode),
        ];
    }

    /** „zur Sommerfreizeit“, „zum Zeltlager“; ohne Artikel „zur Freizeit „…““ */
    public static function zurFreizeit(Freizeit $freizeit): string
    {
        return match ($freizeit->titel_geschlecht) {
            'die' => 'zur '.$freizeit->titel,
            'der', 'das' => 'zum '.$freizeit->titel,
            default => 'zur Freizeit „'.$freizeit->titel.'“',
        };
    }

    /** Du: „Lieber Max“ wie in Munus 1; Sie: „Sehr geehrter Herr Mustermann“ */
    private function briefanrede(): string
    {
        if ($this->anrede === 'du') {
            return Empfaengerauswahl::person($this->person)->anrede();
        }

        return match ($this->person->geschlecht) {
            Person::GESCHLECHT_MAENNLICH => 'Sehr geehrter Herr '.$this->person->nachname,
            Person::GESCHLECHT_WEIBLICH => 'Sehr geehrte Frau '.$this->person->nachname,
            default => 'Guten Tag '.trim(($this->person->vorname ?? '').' '.$this->person->nachname),
        };
    }

    /** Nur eine Nummer, damit Munus 2 die Überweisung der Anmeldung zuordnen kann (Umsatz::erkannteAnmeldung). */
    public function verwendungszweck(): string
    {
        return mb_substr('Anmeldung '.$this->anmeldung->id.' '.trim(($this->person->vorname ?? '').' '.$this->person->nachname), 0, 140);
    }

    private function bar(): bool
    {
        return (int) $this->freizeit->bestaetigungsart === self::ZAHLWEISE_BAR;
    }

    private function tageBisBeginn(): int
    {
        return $this->freizeit->beginn ? max(0, (int) $this->heute->diffInDays($this->freizeit->beginn->copy()->startOfDay(), false)) : 0;
    }

    /** 20 Tage vor Beginn, frühestens in 7 Tagen */
    private function zahlungsziel(): Carbon
    {
        $ziel = $this->freizeit->beginn?->copy()->startOfDay()->subDays(20);
        $mindestens = $this->heute->copy()->addDays(7);

        return $ziel === null || $ziel->lt($mindestens) ? $mindestens : $ziel;
    }

    /** @return array{0: string|null, 1: float|null} Inhalt des GiroCodes und Betrag */
    private function girocode(): array
    {
        if (! in_array($this->schluessel, Schreiben::MIT_GIROCODE, true) || $this->bar()) {
            return [null, null];
        }
        $betrag = $this->schluessel === Schreiben::ANZAHLUNG ? ($this->stand['anzahlung_offen'] ?? 0.0) : $this->stand['offen'];
        if (round($betrag, 2) < 0.01) {
            return [null, null];
        }
        $text = GiroCode::fuerFreizeit($this->freizeit, round($betrag, 2), $this->verwendungszweck());

        return $text === null ? [null, null] : [$text, round($betrag, 2)];
    }

    /** Text je nach Anrede: [Du-Form, Sie-Form] */
    private function form(string $du, string $sie): string
    {
        return $this->anrede === 'sie' ? $sie : $du;
    }

    private function zahlungstext(bool $mitGirocode): string
    {
        $offen = $this->stand['offen'];
        if ($offen < 0.01) {
            return '';
        }
        $euro = Buchung::euro($offen);
        if ($this->bar()) {
            return $this->form("Den Betrag von {$euro} bezahlst Du bitte bar.", "Den Betrag von {$euro} bezahlen Sie bitte bar.");
        }

        $tage = $this->tageBisBeginn();
        $ziel = $this->zahlungsziel()->format('d.m.Y');
        $anzahlung = (float) ($this->stand['anzahlung_offen'] ?? 0);
        if ($tage > 30 && $anzahlung >= 0.01 && $anzahlung < $offen) {
            $bis = $this->heute->copy()->addDays(7)->format('d.m.Y');
            $text = $this->form(
                'Bitte überweise die Anzahlung von '.Buchung::euro($anzahlung)." bis zum {$bis} und den restlichen Betrag von ".Buchung::euro($offen - $anzahlung)
                    ." bis spätestens {$ziel}. Du kannst auch gleich den ganzen Betrag von {$euro} überweisen; das erspart uns Verwaltungsaufwand. Ohne Anzahlung behalten wir uns vor, den Platz anderweitig zu vergeben.",
                'Bitte überweisen Sie die Anzahlung von '.Buchung::euro($anzahlung)." bis zum {$bis} und den restlichen Betrag von ".Buchung::euro($offen - $anzahlung)
                    ." bis spätestens {$ziel}. Sie können auch gleich den ganzen Betrag von {$euro} überweisen; das erspart uns Verwaltungsaufwand. Ohne Anzahlung behalten wir uns vor, den Platz anderweitig zu vergeben.");
        } elseif ($tage >= 20) {
            $text = $this->form("Bitte überweise den Betrag von {$euro} bis spätestens {$ziel}.", "Bitte überweisen Sie den Betrag von {$euro} bis spätestens {$ziel}.");
        } else {
            $text = $this->form("Bitte überweise den Betrag von {$euro} umgehend.", "Bitte überweisen Sie den Betrag von {$euro} umgehend.");
        }

        $zweck = $this->verwendungszweck();
        $text .= $this->form(
            " Gib als Verwendungszweck bitte „{$zweck}“ an. Wenn Du zusammen mit anderen angemeldet bist, überweise bitte jeden Betrag einzeln.",
            " Geben Sie als Verwendungszweck bitte „{$zweck}“ an. Wenn Sie mehrere Personen angemeldet haben, überweisen Sie bitte jeden Betrag einzeln.");
        if ($mitGirocode) {
            $text .= $this->form(' Mit dem GiroCode unten füllt Deine Banking-App die Überweisung aus.', ' Mit dem GiroCode unten füllt Ihre Banking-App die Überweisung aus.');
        }

        return $text;
    }

    private function elternbestaetigung(): string
    {
        $alter = $this->freizeit->alterBeiBeginn($this->person);
        if ($this->anmeldung->elternbestaetigung || $alter === null || $alter >= 18) {
            return '';
        }

        return $this->form(
            'Da Du zu Beginn der Freizeit noch nicht volljährig bist, brauchen wir eine Einverständniserklärung, die Deine Eltern oder Erziehungsberechtigten unterschrieben haben. Das Formular liegt diesem Schreiben bei. ',
            'Da Sie zu Beginn der Freizeit noch nicht volljährig sind, brauchen wir eine Einverständniserklärung, die Ihre Eltern oder Erziehungsberechtigten unterschrieben haben. Das Formular liegt diesem Schreiben bei. ')
            .$this->rueckgabe(14).$this->form(' Erst dann ist Deine Anmeldung vollständig.', ' Erst dann ist Ihre Anmeldung vollständig.');
    }

    /** Wohin die unterschriebene Einverständniserklärung geht: an den Verband oder bei einer Gruppenanmeldung an den Gruppenleiter. */
    private function rueckgabe(int $tage): string
    {
        $frist = $this->heute->copy()->addDays($tage)->format('d.m.Y');
        if ($this->anmeldung->gruppenanmeldung && ($leiter = $this->gruppenleiter())) {
            return $this->form("Bitte gib die unterschriebene Erklärung bis zum {$frist} bei Deinem Gruppenleiter {$leiter} ab.",
                "Bitte geben Sie die unterschriebene Erklärung bis zum {$frist} bei Ihrem Gruppenleiter {$leiter} ab.");
        }

        return $this->form("Bitte schick uns die unterschriebene Erklärung bis zum {$frist} zurück. Es reicht auch ein Foto oder ein Scan per Mail.",
            "Bitte schicken Sie uns die unterschriebene Erklärung bis zum {$frist} zurück. Es reicht auch ein Foto oder ein Scan per Mail.");
    }

    private function gruppe(): ?Ressource
    {
        return $this->anmeldung->ressourcen->firstWhere('kategorie', Ressource::KATEGORIE_GRUPPE);
    }

    /** Gruppenleiter: die Person der Gruppe, sonst die Angabe „Gruppenanmeldung durch“ */
    private function gruppenleiter(): ?string
    {
        $person = $this->gruppe()?->person;

        return $person ? trim(($person->vorname ?? '').' '.$person->nachname) : (filled($this->anmeldung->gruppenanmeldung_durch) ? $this->anmeldung->gruppenanmeldung_durch : null);
    }

    /**
     * Munus 1: Bericht 224 „Freizeitticket“: Angaben zur Anmeldung, Zahlungsstand und Hinweise,
     * mit QR-Code der Anmeldenummer (für das Einchecken bei der Abfahrt).
     *
     * @return array{ticket: list<array{0: string, 1: string}>, hinweise: list<string>, qr: string}
     */
    private function freizeitticket(): array
    {
        $a = $this->anmeldung;
        $f = $this->freizeit;
        $p = $this->person;
        $empfaenger = Empfaengerauswahl::person($p);
        $zeilen = [
            ['Name', trim(($p->vorname ?? '').' '.$p->nachname).($p->geburtsdatum ? ', geboren am '.$p->geburtsdatum->format('d.m.Y') : '')],
            ['Anschrift', implode(', ', $empfaenger->anschrift ?? [])],
            ['E-Mail-Adresse', (string) $empfaenger->email],
            ['Freizeit', $f->bezeichnung().($f->ort ? ' in '.$f->ort : '').' (Nr. '.$f->id.')'],
            ['Zeitraum', (string) $f->zeitraum()],
            ['Anmeldung', 'Nr. '.$a->id.($a->angemeldet_am ? ' vom '.$a->angemeldet_am->format('d.m.Y') : '')],
            ['Teilnahme als', (string) (Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $a->status) ?? '')],
            ['Gruppe', (string) $this->gruppe()?->titel],
            ['Auswahl', $a->ressourcen->where('kategorie', '!=', Ressource::KATEGORIE_GRUPPE)->pluck('titel')->implode(', ')],
            ['Insgesamt bezahlt', Buchung::euro($this->stand['bezahlt'] + $this->stand['storno_bezahlt'])],
            ['Noch offen', Buchung::euro(max(0, $this->stand['offen'])).($this->stand['offen'] >= 0.01 ? ', fällig bis '.$this->zahlungsziel()->format('d.m.Y') : '')],
        ];
        $hinweise = [];
        $alter = $f->alterBeiBeginn($p);
        if (! $a->elternbestaetigung && $alter !== null && $alter < 18) {
            $hinweise[] = 'Die Einverständniserklärung der Eltern oder Erziehungsberechtigten liegt uns noch nicht vor.';
        }
        $zeugnis = $a->fuehrungszeugnisStand();
        if ($zeugnis !== null) {
            $hinweise[] = in_array($zeugnis, ['gueltig', 'laeuft_ab', 'befreit'], true)
                ? 'Das erweiterte Führungszeugnis für die Mitarbeit liegt vor.'
                : 'Für die Mitarbeit fehlt noch ein gültiges erweitertes Führungszeugnis.';
        }
        $hinweise[] = 'Alle Angaben zu Zahlungen sind ohne Gewähr; entscheidend sind die tatsächlich eingegangenen Zahlungen.';

        return ['ticket' => array_values(array_filter($zeilen, fn (array $z): bool => $z[1] !== '')), 'hinweise' => $hinweise,
            'qr' => QrCode::datenUrl('Anmeldung '.$a->id)];
    }

    /**
     * Munus 1: Bericht 201 „Übersicht der Freizeitanmeldung“: alle Angaben der Anmeldung mit Stand
     * der Unterlagen und der Zahlungen; aufgebaut wie das Freizeitticket, ohne QR-Code.
     *
     * @return array{ticket: list<array{0: string, 1: string}>, hinweise: list<string>, qr: null}
     */
    private function anmeldeuebersicht(): array
    {
        $a = $this->anmeldung;
        $f = $this->freizeit;
        $p = $this->person;
        $empfaenger = Empfaengerauswahl::person($p);
        $alter = $f->alterBeiBeginn($p);
        $datum = fn (?Carbon $d): string => $d?->format('d.m.Y') ?? '';
        $stand = match (true) {
            (bool) $a->stornierung => 'storniert'.($a->stornierung_am ? ' am '.$datum($a->stornierung_am) : ''),
            (bool) $a->absage => 'abgesagt',
            (bool) $a->warteliste => 'auf der Warteliste',
            (bool) $a->teilnahmebestaetigung => 'bestätigt'.($a->teilnahmebestaetigung_am ? ' am '.$datum($a->teilnahmebestaetigung_am) : ''),
            default => 'angemeldet, noch nicht bestätigt',
        };
        $leiter = $a->gruppenanmeldung ? $this->gruppenleiter() : null;
        $zeilen = [
            ['Name', trim(($p->vorname ?? '').' '.$p->nachname)],
            ['Geburtsdatum', $datum($p->geburtsdatum).($alter !== null ? ' ('.$alter.' Jahre bei Beginn)' : '')],
            ['Anschrift', implode(', ', $empfaenger->anschrift ?? [])],
            ['E-Mail-Adresse', (string) $empfaenger->email],
            ['Freizeit', $f->bezeichnung().($f->ort ? ' in '.$f->ort : '').' (Nr. '.$f->id.')'],
            ['Zeitraum', (string) $f->zeitraum()],
            ['Anmeldung', 'Nr. '.$a->id.($a->angemeldet_am ? ' vom '.$a->angemeldet_am->format('d.m.Y') : '').($leiter ? ', über '.$leiter : '')],
            ['Teilnahme als', (string) (Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $a->status) ?? '')],
            ['Stand', $stand],
            ['Gruppe', (string) $this->gruppe()?->titel],
            ['Auswahl', $a->ressourcen->where('kategorie', '!=', Ressource::KATEGORIE_GRUPPE)->pluck('titel')->implode(', ')],
            ['Einverständniserklärung', $alter === null || $alter >= 18 ? '' : ($a->elternbestaetigung ? 'liegt vor' : 'fehlt noch')],
            ['Gebühren', Buchung::euro($this->stand['gebuehren'] + $this->stand['stornogebuehren'])],
            ['Rabatte', abs($this->stand['rabatte']) >= 0.01 ? Buchung::euro($this->stand['rabatte']) : ''],
            ['Bezahlt', Buchung::euro($this->stand['bezahlt'] + $this->stand['storno_bezahlt'])],
            [$this->stand['offen'] < 0 ? 'Guthaben' : 'Noch offen', Buchung::euro(abs($this->stand['offen']))],
        ];
        $hinweise = [];
        $zeugnis = $a->fuehrungszeugnisStand();
        if ($zeugnis !== null) {
            $hinweise[] = in_array($zeugnis, ['gueltig', 'laeuft_ab', 'befreit'], true)
                ? 'Das erweiterte Führungszeugnis für die Mitarbeit liegt vor.'
                : 'Für die Mitarbeit fehlt noch ein gültiges erweitertes Führungszeugnis.';
        }

        return ['ticket' => array_values(array_filter($zeilen, fn (array $z): bool => $z[1] !== '')), 'hinweise' => $hinweise, 'qr' => null];
    }

    /**
     * Angaben für das Formular (Munus 1: Bericht 204 „Verbindliche Anmeldung“): unter 18 die
     * Einverständniserklärung der Erziehungsberechtigten, sonst die eigene verbindliche Anmeldung.
     *
     * @return array<string, string|null>
     */
    private function formular(): array
    {
        $p = $this->person;
        $f = $this->freizeit;
        $empfaenger = Empfaengerauswahl::person($p);

        return [
            'nummer' => (string) $this->anmeldung->id,
            'name' => trim(($p->vorname ?? '').' '.$p->nachname),
            'vorname' => (string) ($p->rufname ?: $p->vorname),
            'geburtsdatum' => $p->geburtsdatum?->format('d.m.Y'),
            'anschrift' => implode(', ', $empfaenger->anschrift ?? []),
            'freizeit' => $f->bezeichnung().' (Nr. '.$f->id.')',
            'zeitraum' => (string) $f->zeitraum(),
            'ort' => (string) $f->ort,
            'als' => $this->anmeldung->istMitarbeiter() ? 'als Mitarbeiter ' : '',
            'volljaehrig' => ($alter = $f->alterBeiBeginn($p)) !== null && $alter >= 18 ? '1' : null,
            'kind' => match ($p->geschlecht) {
                Person::GESCHLECHT_MAENNLICH => 'meinen Sohn', Person::GESCHLECHT_WEIBLICH => 'meine Tochter', default => 'mein Kind',
            },
            'rueckgabe' => $this->anmeldung->gruppenanmeldung && ($leiter = $this->gruppenleiter())
                ? 'Bitte unterschrieben beim Gruppenleiter '.$leiter.' abgeben.' : 'Bitte unterschrieben an den Veranstalter zurückschicken.',
        ];
    }

    private function wartelistenplatz(): string
    {
        if (! $this->anmeldung->warteliste) {
            return '';
        }
        $angemeldet = $this->anmeldung->angemeldet_am;
        $vorher = Anmeldung::query()->where('freizeit_id', $this->freizeit->id)->teilnehmer()->aufWarteliste()
            ->whereKeyNot($this->anmeldung->id)
            ->where(fn ($q) => $q->where('angemeldet_am', '<', $angemeldet)
                ->orWhere(fn ($g) => $g->where('angemeldet_am', $angemeldet)->where('id', '<', $this->anmeldung->id)))
            ->count();

        return match ($vorher) {
            0 => $this->form('Du stehst an erster Stelle der Warteliste.', 'Sie stehen an erster Stelle der Warteliste.'),
            1 => $this->form('Vor Dir steht noch eine Person auf der Warteliste.', 'Vor Ihnen steht noch eine Person auf der Warteliste.'),
            default => $this->form("Vor Dir stehen noch {$vorher} Personen auf der Warteliste.", "Vor Ihnen stehen noch {$vorher} Personen auf der Warteliste."),
        };
    }

    private function stornotext(bool $mitGirocode): string
    {
        $kosten = $this->stand['stornogebuehren'];
        $offen = $this->stand['offen'];
        if ($kosten < 0.01) {
            $text = $this->form('Für die Stornierung fallen keine Kosten an.', 'Für die Stornierung fallen keine Kosten an.');
        } else {
            $text = 'Nach unseren Teilnahmebedingungen fallen Stornokosten von '.Buchung::euro($kosten).' an.';
        }
        if ($offen >= 0.01) {
            $frist = $this->heute->copy()->addDays(14)->format('d.m.Y');
            $zweck = $this->verwendungszweck();
            $text .= $this->form(
                ' Bitte überweise den offenen Betrag von '.Buchung::euro($offen)." bis zum {$frist} mit dem Verwendungszweck „{$zweck}“.",
                ' Bitte überweisen Sie den offenen Betrag von '.Buchung::euro($offen)." bis zum {$frist} mit dem Verwendungszweck „{$zweck}“.");
            if ($mitGirocode) {
                $text .= $this->form(' Mit dem GiroCode unten füllt Deine Banking-App die Überweisung aus.', ' Mit dem GiroCode unten füllt Ihre Banking-App die Überweisung aus.');
            }
        } elseif ($offen <= -0.01) {
            $text .= $this->form(' Den zu viel gezahlten Betrag von '.Buchung::euro(-$offen).' erstatten wir Dir.',
                ' Den zu viel gezahlten Betrag von '.Buchung::euro(-$offen).' erstatten wir Ihnen.');
        }

        return $text;
    }

    /** @return array{tabelle: list<array{0: string, 1: string, 2: string}>, summe: array{0: string, 1: string}} */
    private function zahlungsuebersicht(): array
    {
        $zahlungen = [...Teilnehmerkonto::ZAHLUNGEN, ...Teilnehmerkonto::STORNOZAHLUNGEN];
        $forderungen = [...Teilnehmerkonto::GEBUEHREN, ...Teilnehmerkonto::STORNOGEBUEHREN];
        $zeilen = Buchung::query()->with('buchungsart')->where('anmeldung_id', $this->anmeldung->id)->orderBy('datum')->orderBy('id')->get()
            ->filter(fn (Buchung $b): bool => in_array($b->buchungsart_id, [...$zahlungen, ...$forderungen], true) || $b->buchungsart_id >= Teilnehmerkonto::RABATTE_AB)
            ->map(fn (Buchung $b): array => [
                $b->datum->format('d.m.Y'),
                (string) ($b->buchungsart?->titel ?? ''),
                Buchung::euro(in_array($b->buchungsart_id, $zahlungen, true) ? -(float) $b->betrag : (float) $b->betrag),
            ])->values()->all();
        $offen = $this->stand['offen'];

        return ['tabelle' => $zeilen, 'summe' => [$offen < 0 ? 'Guthaben' : 'Noch offen', Buchung::euro(abs($offen))]];
    }
}
