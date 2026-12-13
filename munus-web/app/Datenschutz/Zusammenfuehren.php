<?php

namespace App\Datenschutz;

use App\Models\Person;
use App\Models\Protokolleintrag;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Führt zwei Personen zusammen (Munus 1: Prod_Update_Person_zusammenführen). Alles mit Bezug zur
 * zweiten Person geht auf die bleibende über, leere Felder der bleibenden werden ergänzt, danach
 * wird die zweite Person endgültig gelöscht.
 *
 * Abweichend von Munus 1 wird nichts stillschweigend gelöscht: Haben beide eine Anmeldung zur
 * selben Freizeit, wird das Zusammenführen abgelehnt, bis eine davon gelöscht oder storniert ist
 * und keine Buchungen mehr hat.
 */
final class Zusammenfuehren
{
    /** Tabellen mit einem Verweis auf die Person: Tabelle => Spalte */
    public const VERWEISE = [
        'person_gemeinde' => 'person_id',
        'person_verband' => 'person_id',
        'person_jugendring' => 'person_id',
        'person_organisation' => 'person_id',
        'anmeldungen' => 'person_id',
        'buchungen' => 'person_id',
        'fuehrungszeugnisse' => 'person_id',
        'qualifikationen' => 'person_id',
        'ressourcen' => 'person_id',
    ];

    /** Sonderfälle: Beziehungen (Paar eindeutig), Kontaktdaten (polymorph) und weitere */
    public const SONDERFAELLE = ['person_beziehungen', 'adresse_inhaber', 'rufnummer_inhaber', 'emailadresse_inhaber', 'konto_inhaber',
        'zuwendungsbestaetigungen', 'mailversand_empfaenger', 'dubletten_geprueft', 'kalendereintrag_person'];

    /** Felder, die aus der zweiten Person übernommen werden, wenn sie bei der bleibenden leer sind */
    private const FELDER = ['vorname', 'weitere_vornamen', 'rufname', 'geburtsname', 'geburtsdatum', 'geburtsort', 'geburtsland',
        'geschlecht', 'religion', 'krankheiten', 'hinweistext'];

    /** Gründe, die das Zusammenführen verhindern @return list<string> */
    public static function hindernisse(Person $bleibt, Person $geht): array
    {
        $gruende = [];
        if ($bleibt->is($geht)) {
            $gruende[] = 'Eine Person lässt sich nicht mit sich selbst zusammenführen.';
        }
        if ($bleibt->anonymisiert || $geht->anonymisiert) {
            $gruende[] = 'Anonymisierte Personen lassen sich nicht zusammenführen.';
        }
        $gemeinsam = DB::table('anmeldungen as a')->join('anmeldungen as b', 'a.freizeit_id', '=', 'b.freizeit_id')
            ->join('freizeiten', 'freizeiten.id', '=', 'a.freizeit_id')
            ->where('a.person_id', $bleibt->id)->where('b.person_id', $geht->id)->pluck('freizeiten.titel');
        foreach ($gemeinsam as $titel) {
            $gruende[] = 'Beide sind zur Freizeit „'.$titel.'“ angemeldet. Bitte zuerst eine der beiden Anmeldungen löschen.';
        }

        return $gruende;
    }

    /** Was übernommen wird: Bezeichnung => Anzahl @return array<string, int> */
    public static function vorschau(Person $geht): array
    {
        $kontakte = 0;
        foreach (['adresse', 'rufnummer', 'emailadresse', 'konto'] as $art) {
            $kontakte += DB::table($art.'_inhaber')->where('inhaber_typ', 'person')->where('inhaber_id', $geht->id)->count();
        }
        $zahl = fn (string $tabelle): int => DB::table($tabelle)->where(self::VERWEISE[$tabelle], $geht->id)->count();

        return array_filter([
            'Kontaktdaten' => $kontakte,
            'Gemeinden, Verbände, Jugendringe und Organisationen' => $zahl('person_gemeinde') + $zahl('person_verband')
                + $zahl('person_jugendring') + $zahl('person_organisation'),
            'Beziehungen' => DB::table('person_beziehungen')->where('person_id', $geht->id)->count(),
            'Anmeldungen' => $zahl('anmeldungen'),
            'Buchungen' => $zahl('buchungen'),
            'Führungszeugnisse' => $zahl('fuehrungszeugnisse'),
            'Qualifikationen' => $zahl('qualifikationen'),
            'Gruppenleitungen' => $zahl('ressourcen'),
            'Termine im Kalender' => DB::table('kalendereintrag_person')->where('person_id', $geht->id)->count(),
            'Zuwendungsbestätigungen' => DB::table('zuwendungsbestaetigungen')->where('empfaenger_typ', 'person')->where('empfaenger_id', $geht->id)->count(),
            'Mails im Versandprotokoll' => DB::table('mailversand_empfaenger')->where('empfaenger_typ', 'person')->where('empfaenger_id', $geht->id)->count(),
        ]);
    }

    /** Führt $geht in $bleibt zusammen und löscht $geht endgültig. */
    public static function ausfuehren(Person $bleibt, Person $geht): void
    {
        if (($gruende = self::hindernisse($bleibt, $geht)) !== []) {
            throw ValidationException::withMessages(['person' => implode(' ', $gruende)]);
        }
        $vorschau = self::vorschau($geht);

        DB::transaction(function () use ($bleibt, $geht, $vorschau): void {
            $alt = $geht->id;
            $neu = $bleibt->id;

            foreach (['adresse', 'rufnummer', 'emailadresse', 'konto'] as $art) {
                $tabelle = $art.'_inhaber';
                $vorhanden = DB::table($tabelle)->where('inhaber_typ', 'person')->where('inhaber_id', $neu)->pluck($art.'_id')->all();
                DB::table($tabelle)->where('inhaber_typ', 'person')->where('inhaber_id', $alt)->whereIn($art.'_id', $vorhanden)->delete();
                DB::table($tabelle)->where('inhaber_typ', 'person')->where('inhaber_id', $alt)->update(['inhaber_id' => $neu]);
            }

            // Beziehungen: keine zur bleibenden Person selbst und kein Paar doppelt
            DB::table('person_beziehungen')->where(fn ($q) => $q->where('person_id', $alt)->where('bezugsperson_id', $neu))
                ->orWhere(fn ($q) => $q->where('person_id', $neu)->where('bezugsperson_id', $alt))->delete();
            foreach (['person_id' => 'bezugsperson_id', 'bezugsperson_id' => 'person_id'] as $spalte => $gegen) {
                $vorhanden = DB::table('person_beziehungen')->where($spalte, $neu)->pluck($gegen)->all();
                DB::table('person_beziehungen')->where($spalte, $alt)->whereIn($gegen, $vorhanden)->delete();
                DB::table('person_beziehungen')->where($spalte, $alt)->update([$spalte => $neu]);
            }

            foreach (self::VERWEISE as $tabelle => $spalte) {
                DB::table($tabelle)->where($spalte, $alt)->update([$spalte => $neu]);
            }
            foreach (['zuwendungsbestaetigungen', 'mailversand_empfaenger'] as $tabelle) {
                DB::table($tabelle)->where('empfaenger_typ', 'person')->where('empfaenger_id', $alt)->update(['empfaenger_id' => $neu]);
            }
            $vorhanden = DB::table('kalendereintrag_person')->where('person_id', $neu)->pluck('kalendereintrag_id')->all();
            DB::table('kalendereintrag_person')->where('person_id', $alt)->whereIn('kalendereintrag_id', $vorhanden)->delete();
            DB::table('kalendereintrag_person')->where('person_id', $alt)->update(['person_id' => $neu]);
            DB::table('dubletten_geprueft')->where('person_id', $alt)->orWhere('andere_person_id', $alt)->delete();

            $ergaenzt = [];
            foreach (self::FELDER as $feld) {
                if (blank($bleibt->getAttribute($feld)) && filled($geht->getAttribute($feld))) {
                    $bleibt->setAttribute($feld, $geht->getAttribute($feld));
                    $ergaenzt[] = $feld;
                }
            }
            foreach (['freizeitsperre', 'geburtstag_im_kalender'] as $feld) {
                if (! $bleibt->getAttribute($feld) && $geht->getAttribute($feld)) {
                    $bleibt->setAttribute($feld, true);
                    $ergaenzt[] = $feld;
                }
            }
            $bleibt->save();

            $hinweis = $geht->name().' (Nr. '.$alt.')';
            DB::table('personen')->where('id', $alt)->delete();
            $text = collect($vorschau)->map(fn (int $n, string $was): string => $was.': '.$n)->implode(', ');
            Protokolleintrag::query()->create([
                'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::GELOESCHT,
                'tabelle' => 'personen', 'datensatz_id' => $alt, 'aenderungen' => null,
                'hinweis' => mb_substr('Zusammengeführt mit Nr. '.$neu, 0, 255),
            ]);
            Protokolleintrag::query()->create([
                'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::GEAENDERT,
                'tabelle' => 'personen', 'datensatz_id' => $neu, 'aenderungen' => $ergaenzt === [] ? null : ['ergaenzt' => $ergaenzt],
                'hinweis' => mb_substr('Zusammengeführt mit '.$hinweis.($text !== '' ? '; übernommen: '.$text : ''), 0, 255),
            ]);
        });
    }
}
