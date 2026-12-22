<?php

namespace App\Console\Commands;

use App\Models\Benutzer;
use App\Models\Rolle;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

/**
 * Legt einen Benutzer mit der Rolle „Verwaltung“ an, z. B. den ersten Benutzer einer neuen
 * Installation. Das Startkennwort muss bei der ersten Anmeldung geändert werden.
 */
class BenutzerAnlegen extends Command
{
    protected $signature = 'munus:benutzer-anlegen';

    protected $description = 'Benutzer mit der Rolle Verwaltung anlegen (z. B. den ersten Benutzer)';

    public function handle(): int
    {
        $daten = [
            'vorname' => (string) $this->ask('Vorname'),
            'nachname' => (string) $this->ask('Nachname'),
            'emailadresse' => (string) $this->ask('E-Mail-Adresse (Anmeldename)'),
            'kennwort' => (string) $this->secret('Startkennwort (mindestens 8 Zeichen)'),
        ];

        $pruefung = Validator::make($daten, [
            'vorname' => ['required', 'max:50'],
            'nachname' => ['required', 'max:100'],
            'emailadresse' => ['required', 'email', 'max:150', 'unique:benutzer,emailadresse'],
            'kennwort' => ['required', 'min:8'],
        ]);
        if ($pruefung->fails()) {
            foreach ($pruefung->errors()->all() as $fehler) {
                $this->error($fehler);
            }

            return self::FAILURE;
        }

        DB::transaction(function () use ($daten): void {
            $benutzer = Benutzer::query()->create([...$daten, 'aktiv' => true, 'kennwort_aendern' => true]);
            $benutzer->rollen()->attach(Rolle::query()->where('kuerzel', 'verwaltung')->pluck('id'));
        });

        $this->info('Benutzer angelegt. Das Startkennwort muss bei der ersten Anmeldung geändert werden.');

        return self::SUCCESS;
    }
}
