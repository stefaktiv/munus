<?php

namespace App\Datenschutz;

use App\Casts\VerschluesseltJaNein;
use App\Models\Benutzer;
use App\Models\Protokolleintrag;
use App\Versand\Serienmail;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;
use ReflectionClass;
use RuntimeException;
use Throwable;
use ZipArchive;

/**
 * Datensicherung (Munus 1: „Kompletter Datenexport“ im Notfallmenü): alle Tabellen als
 * CSV-Dateien und alle hochgeladenen Dateien in einer ZIP-Datei. Verschlüsselte Felder werden
 * entschlüsselt, damit die Sicherung auch ohne den Schlüssel aus der .env lesbar ist; dafür ist
 * die ZIP-Datei selbst mit einem Kennwort geschützt (AES-256).
 *
 * Wie in Munus 1 wird die Sicherung dauerhaft protokolliert, und die Verwalter der Benutzer
 * erhalten eine Mail.
 */
final class Datensicherung
{
    /** Technische Tabellen ohne Inhalt, der gesichert werden müsste. */
    public const AUSGENOMMEN = ['sitzungen', 'zwischenspeicher', 'zwischenspeicher_sperren', 'warteschlange',
        'warteschlange_fehler', 'warteschlange_stapel', 'kennwort_ruecksetzungen'];

    public const MINDESTLAENGE = 12;

    /** Kennzeichnung eines Werts, der sich nicht entschlüsseln ließ (z. B. anderer Schlüssel). */
    public const NICHT_LESBAR = '[nicht entschlüsselbar]';

    /** @return list<string> */
    public static function tabellen(): array
    {
        return collect(Schema::getTableListing(DB::connection()->getDatabaseName(), false))
            ->reject(fn (string $t): bool => in_array($t, self::AUSGENOMMEN, true))->sort()->values()->all();
    }

    /**
     * Verschlüsselte Spalten je Tabelle, ermittelt aus den Casts der Modelle.
     *
     * @return array<string, array{0: class-string<Model>, 1: list<string>}>
     */
    public static function verschluesselt(): array
    {
        $ergebnis = [];
        foreach (File::files(app_path('Models')) as $datei) {
            $klasse = 'App\\Models\\'.$datei->getFilenameWithoutExtension();
            if (! class_exists($klasse) || ! is_subclass_of($klasse, Model::class) || (new ReflectionClass($klasse))->isAbstract()) {
                continue;
            }
            /** @var Model $modell */
            $modell = new $klasse;
            $spalten = collect($modell->getCasts())
                ->filter(fn (string $cast): bool => str_starts_with($cast, 'encrypted') || $cast === VerschluesseltJaNein::class)
                ->keys()->values()->all();
            if ($spalten !== []) {
                $ergebnis[$modell->getTable()] = [$klasse, $spalten];
            }
        }

        return $ergebnis;
    }

    /**
     * Erstellt die Sicherung als Datei und liefert ihren Pfad (der Aufrufer löscht sie).
     *
     * @return array{datei: string, tabellen: int, zeilen: int, dateien: int}
     */
    public static function erstellen(string $kennwort): array
    {
        if (mb_strlen($kennwort) < self::MINDESTLAENGE) {
            throw new RuntimeException('Das Kennwort für die Sicherung muss mindestens '.self::MINDESTLAENGE.' Zeichen lang sein.');
        }
        $verschluesselt = self::verschluesselt();
        $arbeit = sys_get_temp_dir().'/munus-sicherung-'.bin2hex(random_bytes(8));
        File::ensureDirectoryExists($arbeit);
        $datei = $arbeit.'.zip';
        $zip = new ZipArchive;
        if ($zip->open($datei, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
            throw new RuntimeException('Die Sicherungsdatei ließ sich nicht anlegen.');
        }

        try {
            $zeilen = 0;
            $tabellen = self::tabellen();
            foreach ($tabellen as $tabelle) {
                $csv = $arbeit.'/'.$tabelle.'.csv';
                $zeilen += self::tabelleSchreiben($tabelle, $csv, $verschluesselt[$tabelle] ?? null);
                self::hinzufuegen($zip, $csv, 'tabellen/'.$tabelle.'.csv', $kennwort);
            }
            $dateien = 0;
            $speicher = Storage::disk('local');
            foreach ($speicher->allFiles() as $pfad) {
                if (str_starts_with(basename($pfad), '.')) {
                    continue;
                }
                self::hinzufuegen($zip, $speicher->path($pfad), 'dateien/'.$pfad, $kennwort);
                $dateien++;
            }
            $zip->addFromString('LIESMICH.txt', self::liesmich(count($tabellen), $zeilen, $dateien));
            $zip->setEncryptionName('LIESMICH.txt', ZipArchive::EM_AES_256, $kennwort);
            if (! $zip->close()) {
                throw new RuntimeException('Die Sicherungsdatei ließ sich nicht schreiben.');
            }
        } finally {
            File::deleteDirectory($arbeit);
        }

        self::vermerken(count($tabellen), $zeilen, $dateien);

        return ['datei' => $datei, 'tabellen' => count($tabellen), 'zeilen' => $zeilen, 'dateien' => $dateien];
    }

    /** @param  array{0: class-string<Model>, 1: list<string>}|null  $verschluesselt */
    private static function tabelleSchreiben(string $tabelle, string $datei, ?array $verschluesselt): int
    {
        $spalten = Schema::getColumnListing($tabelle);
        $handle = fopen($datei, 'w');
        if ($handle === false) {
            throw new RuntimeException("Die Tabelle {$tabelle} ließ sich nicht schreiben.");
        }
        fwrite($handle, "\u{FEFF}");
        fputcsv($handle, $spalten, ';', '"', '');
        $abfrage = DB::table($tabelle);
        $zeilen = in_array('id', $spalten, true) ? $abfrage->lazyById(1000) : $abfrage->orderBy($spalten[0])->lazy(1000);
        $anzahl = 0;
        foreach ($zeilen as $zeile) {
            $werte = (array) $zeile;
            if ($verschluesselt !== null) {
                $werte = self::entschluesseln($werte, $verschluesselt);
            }
            fputcsv($handle, array_map(fn (string $s): string => self::text($werte[$s] ?? null), $spalten), ';', '"', '');
            $anzahl++;
        }
        fclose($handle);

        return $anzahl;
    }

    /**
     * @param  array<string, mixed>  $werte
     * @param  array{0: class-string<Model>, 1: list<string>}  $verschluesselt
     * @return array<string, mixed>
     */
    private static function entschluesseln(array $werte, array $verschluesselt): array
    {
        [$klasse, $spalten] = $verschluesselt;
        $modell = (new $klasse)->newFromBuilder($werte);
        foreach ($spalten as $spalte) {
            if (($werte[$spalte] ?? null) === null) {
                continue;
            }
            try {
                $wert = $modell->getAttribute($spalte);
                $werte[$spalte] = is_bool($wert) ? ($wert ? '1' : '0') : (is_array($wert) ? json_encode($wert, JSON_UNESCAPED_UNICODE) : $wert);
            } catch (Throwable) {
                $werte[$spalte] = self::NICHT_LESBAR;
            }
        }

        return $werte;
    }

    private static function text(mixed $wert): string
    {
        return match (true) {
            $wert === null => '',
            is_bool($wert) => $wert ? '1' : '0',
            default => (string) $wert,
        };
    }

    private static function hinzufuegen(ZipArchive $zip, string $quelle, string $name, string $kennwort): void
    {
        if (! $zip->addFile($quelle, $name) || ! $zip->setEncryptionName($name, ZipArchive::EM_AES_256, $kennwort)) {
            throw new RuntimeException("{$name} ließ sich nicht in die Sicherung aufnehmen.");
        }
    }

    private static function liesmich(int $tabellen, int $zeilen, int $dateien): string
    {
        $benutzer = Auth::user();

        return implode("\r\n", [
            'Datensicherung von Munus',
            'Erstellt am '.now()->format('d.m.Y \u\m H:i').' Uhr'.($benutzer instanceof Benutzer ? ' von '.$benutzer->name() : ''),
            '',
            "Ordner „tabellen“: {$tabellen} Tabellen mit zusammen {$zeilen} Datensätzen als CSV-Dateien",
            '(Trennzeichen Semikolon, UTF-8). Verschlüsselte Felder (z. B. Religion, Krankheiten,',
            'Führungszeugnisse) sind entschlüsselt; nicht lesbare Werte sind mit '.self::NICHT_LESBAR.' gekennzeichnet.',
            "Ordner „dateien“: {$dateien} hochgeladene Dateien (Wordvorlagen, Dokumente der Freizeiten).",
            '',
            'Die Datei enthält besonders schutzwürdige Daten. Bitte sicher aufbewahren, das Kennwort',
            'getrennt davon notieren und nicht mehr benötigte Sicherungen löschen.',
        ])."\r\n";
    }

    /** Dauerhafter Vermerk im Protokoll und Mail an die Verwalter der Benutzer. */
    private static function vermerken(int $tabellen, int $zeilen, int $dateien): void
    {
        $benutzer = Auth::user();
        $name = $benutzer instanceof Benutzer ? $benutzer->name() : 'unbekannt';
        $hinweis = "Datensicherung erstellt: {$tabellen} Tabellen, {$zeilen} Datensätze, {$dateien} Dateien";
        Protokolleintrag::query()->create([
            'zeitpunkt' => now(), 'benutzer_id' => Auth::id(), 'aktion' => Protokolleintrag::AUSGEGEBEN,
            'tabelle' => 'datensicherung', 'datensatz_id' => null, 'aenderungen' => null, 'hinweis' => $hinweis,
        ]);

        $empfaenger = Benutzer::query()->where(fn ($q) => $q->mitRecht('benutzer.verwalten'))
            ->orWhere(fn ($q) => $q->mitRecht('daten.sichern'))->get()
            ->reject(fn (Benutzer $b): bool => $b->id === Auth::id() || blank($b->emailadresse));
        $text = "{$name} hat am ".now()->format('d.m.Y \u\m H:i').' Uhr eine vollständige Datensicherung von Munus heruntergeladen '
            ."({$tabellen} Tabellen, {$zeilen} Datensätze, {$dateien} Dateien).\n\n"
            .'Die Sicherung enthält alle Daten unverschlüsselt in einer kennwortgeschützten ZIP-Datei. '
            .'Falls das nicht abgesprochen war, wenden Sie sich bitte an die Verwaltung.';
        foreach ($empfaenger as $verwalter) {
            try {
                Mail::raw($text, function ($nachricht) use ($verwalter): void {
                    $nachricht->to(Serienmail::umleitung() ?? $verwalter->emailadresse)->subject('Munus: Datensicherung erstellt');
                });
            } catch (Throwable $fehler) {
                Log::warning('Datensicherung: Mail an Benutzer '.$verwalter->id.' nicht versandt: '.$fehler->getMessage());
            }
        }
    }
}
