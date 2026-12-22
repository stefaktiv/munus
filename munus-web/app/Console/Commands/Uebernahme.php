<?php

namespace App\Console\Commands;

use App\Models\Benutzer;
use App\Models\Rolle;
use App\Support\Aussperrschutz;
use App\Uebernahme\Bericht;
use App\Uebernahme\Uebernahme as Ablauf;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;
use RuntimeException;

/**
 * Übernimmt die Daten aus Munus 1. Grundlage sind die Datenskripte, die SSMS erzeugt
 * („Skripts generieren“ → nur Daten), als *.sql-Dateien in einem Ordner.
 *
 * Achtung: Die Zieltabellen werden vorher geleert. Nie in der Testumgebung verwenden, dort
 * gibt es nur Musterdaten.
 */
class Uebernahme extends Command
{
    protected $signature = 'munus:uebernahme
        {ordner : Ordner mit den SSMS-Datenskripten (*.sql)}
        {--nur-pruefen : Alles durchlaufen und berichten, aber nichts speichern}
        {--verwalter= : E-Mail-Adresse des Benutzers, der danach die Rolle Verwaltung und ein Startkennwort bekommt}
        {--force : Ohne Rückfrage}';

    protected $description = 'Daten aus Munus 1 übernehmen (SSMS-Datenskripte)';

    public function handle(): int
    {
        if (! app()->environment(config('munus.uebernahme_erlaubt_in', []))) {
            $this->error('Die Übernahme ist in der Umgebung „'.app()->environment().'“ nicht erlaubt.');

            return self::FAILURE;
        }
        $ordner = (string) $this->argument('ordner');
        if (! is_dir($ordner)) {
            $this->error('Ordner nicht gefunden.');

            return self::FAILURE;
        }

        $ablauf = new Ablauf;
        try {
            $this->info('Lese Skripte …');
            $ablauf->ordnerLesen($ordner);
        } catch (RuntimeException $fehler) {
            $this->error('Skript nicht lesbar: '.$fehler->getMessage());

            return self::FAILURE;
        }

        $nurPruefen = (bool) $this->option('nur-pruefen');
        $mitBenutzern = $ablauf->hatTabelle('Benutzer');
        $verwalter = $this->option('verwalter');

        if (! $nurPruefen) {
            if ($mitBenutzern && ! $verwalter) {
                $this->error('Die Skripte enthalten Benutzer; die bisherigen werden ersetzt. Bitte mit --verwalter=<E-Mail-Adresse> angeben, wer danach die Verwaltung hat.');

                return self::FAILURE;
            }
            if (! $this->option('force') && ! $this->confirm('Gemeinden, Verbände, Jugendringe, Organisationen, Personen, Kontaktdaten und Protokoll'
                .($mitBenutzern ? ' sowie alle Benutzer' : '').' dieser Datenbank werden ersetzt. Fortfahren?')) {
                return self::FAILURE;
            }
        }

        $kennwort = null;
        if (! $nurPruefen && $verwalter) {
            $kennwort = (string) $this->secret('Startkennwort für '.$verwalter.' (mindestens 8 Zeichen)');
            if (Validator::make(['k' => $kennwort, 'm' => $verwalter], ['k' => 'min:8', 'm' => 'email'])->fails()) {
                $this->error('E-Mail-Adresse ungültig oder Kennwort zu kurz.');

                return self::FAILURE;
            }
        }

        $this->info($nurPruefen ? 'Prüfe (es wird nichts gespeichert) …' : 'Übernehme …');
        $bericht = $ablauf->ausfuehren($nurPruefen, function () use ($verwalter, $kennwort, $nurPruefen): void {
            if ($verwalter && ! $nurPruefen) {
                $this->verwalterEinrichten((string) $verwalter, (string) $kennwort);
            }
            if (! $nurPruefen && Aussperrschutz::verletzt()) {
                throw new RuntimeException('Danach dürfte niemand Benutzer verwalten. Bitte --verwalter angeben.');
            }
        });

        $this->berichtAusgeben($bericht);
        $this->info($nurPruefen ? 'Prüfung abgeschlossen, nichts gespeichert.' : 'Übernahme abgeschlossen.');

        return self::SUCCESS;
    }

    private function verwalterEinrichten(string $mail, string $kennwort): void
    {
        $benutzer = Benutzer::query()->where('emailadresse', mb_strtolower($mail))->first()
            ?? Benutzer::query()->create(['vorname' => 'Verwaltung', 'nachname' => 'Munus', 'emailadresse' => mb_strtolower($mail), 'kennwort' => $kennwort]);
        $benutzer->forceFill(['kennwort' => $kennwort, 'kennwort_aendern' => true, 'aktiv' => true])->save();
        $benutzer->rollen()->syncWithoutDetaching(Rolle::query()->where('kuerzel', 'verwaltung')->pluck('id'));
        $this->line('Verwaltung: Benutzer ID '.$benutzer->id.' mit Startkennwort eingerichtet.');
    }

    private function berichtAusgeben(Bericht $bericht): void
    {
        $this->table(['Munus 1', 'gelesen', 'übernommen', 'abgewiesen'],
            collect($bericht->tabellen)->map(fn (array $t, string $name) => [$name, $t['gelesen'], $t['uebernommen'], $t['abgewiesen']])->values()->all());

        foreach (['Nicht verarbeitet (folgen später)' => $bericht->nichtVerarbeitet, 'Hinweise' => $bericht->hinweise,
            'Abgewiesen' => $bericht->abgewiesen] as $titel => $zeilen) {
            if ($zeilen !== []) {
                $this->newLine();
                $this->comment($titel.':');
                foreach ($zeilen as $zeile) {
                    $this->line('  - '.$zeile);
                }
            }
        }
    }
}
