<?php

namespace Database\Seeders;

use App\Models\Benutzer;
use App\Models\Rolle;
use Illuminate\Database\Seeder;

/**
 * Musterbenutzer wie in Munus 1: „Admin Munus“ (Rolle Verwaltung) und „Mitarbeiter Munus“
 * (Rolle Mitarbeiter), Kennwort „munus“.
 */
class MusterBenutzerSeeder extends Seeder
{
    public function run(): void
    {
        $admin = Benutzer::query()->updateOrCreate(
            ['emailadresse' => 'admin@example.org'],
            ['vorname' => 'Admin', 'nachname' => 'Munus', 'kennwort' => 'munus', 'aktiv' => true],
        );

        $mitarbeiter = Benutzer::query()->updateOrCreate(
            ['emailadresse' => 'mitarbeiter@example.org'],
            ['vorname' => 'Mitarbeiter', 'nachname' => 'Munus', 'kennwort' => 'munus', 'aktiv' => true],
        );

        $admin->rollen()->syncWithoutDetaching(Rolle::query()->where('kuerzel', 'verwaltung')->pluck('id'));
        $mitarbeiter->rollen()->syncWithoutDetaching(Rolle::query()->where('kuerzel', 'mitarbeiter')->pluck('id'));
    }
}
