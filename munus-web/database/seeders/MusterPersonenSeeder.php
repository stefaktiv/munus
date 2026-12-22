<?php

namespace Database\Seeders;

use App\Models\Adresse;
use App\Models\Emailadresse;
use App\Models\Gemeinde;
use App\Models\Konto;
use App\Models\Person;
use App\Models\Rufnummer;
use App\Models\Verband;
use Illuminate\Database\Seeder;

/**
 * Erfundene Personen mit Kontaktdaten: Familie Muster teilt sich eine Adresse, dazu
 * Kontaktdaten einer Gemeinde und des Verbands. E-Mail-Adressen nur unter example.org,
 * Rufnummern mit der erfundenen Vorwahl 07777, IBAN ist die übliche Beispiel-IBAN.
 */
class MusterPersonenSeeder extends Seeder
{
    public function run(): void
    {
        $this->call(MusterPostleitzahlenSeeder::class);

        $familie = Adresse::query()->create([
            'strasse' => 'Musterstraße', 'hausnummer_von' => 1, 'plz' => '77777', 'ort' => 'Musterstadt',
            'land' => Adresse::DEUTSCHLAND,
        ]);
        $festnetz = Rufnummer::query()->create(['vorwahl' => '07777', 'rufnummer' => '123456', 'privat' => true]);

        $personen = [
            ['Max', 'Mustermann', '1978-04-12', 10, ['max.mustermann@example.org'], '0170 1234567'],
            ['Erika', 'Mustermann', '1980-09-23', 20, ['erika.mustermann@example.org'], '0171 7654321'],
            ['Paul', 'Mustermann', '2011-02-01', 10, [], null],
            ['Lena', 'Mustermann', '2013-06-30', 20, [], null],
        ];
        foreach ($personen as [$vorname, $nachname, $geburtsdatum, $geschlecht, $mails, $mobil]) {
            $person = Person::query()->create([
                'vorname' => $vorname, 'nachname' => $nachname, 'geburtsdatum' => $geburtsdatum,
                'geschlecht' => $geschlecht, 'geburtsland' => Adresse::DEUTSCHLAND,
                'geburtstag_im_kalender' => true,
            ]);
            $person->adressen()->attach($familie, ['zuordnung_quelle' => 'Musterdaten']);
            $person->rufnummern()->attach($festnetz);
            foreach ($mails as $mail) {
                $person->emailadressen()->attach(Emailadresse::query()->create(['adresse' => $mail, 'privat' => true]));
            }
            if ($mobil !== null) {
                [$vorwahl, $nummer] = explode(' ', $mobil);
                $person->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => $vorwahl, 'rufnummer' => $nummer, 'mobil' => true, 'privat' => true]));
            }
        }

        $max = Person::query()->where('vorname', 'Max')->firstOrFail();
        $max->update(['religion' => '1', 'hinweistext' => 'Musterdatensatz']);
        $max->konten()->attach(Konto::query()->create([
            'inhaber' => 'Max Mustermann', 'iban' => 'DE02120300000000202051', 'bic' => 'BYLADEM1001', 'bank' => 'Musterbank',
        ]));
        $alt = Adresse::query()->create(['strasse' => 'Alte Gasse', 'hausnummer_von' => 7, 'hausnummer_zusatz' => 'b', 'plz' => '77778', 'ort' => 'Beispielheim']);
        $max->adressen()->attach($alt, ['inaktuell' => true, 'zuordnung_hinweis' => 'bis zum Umzug']);

        $anna = Person::query()->create(['vorname' => 'Anna', 'nachname' => 'Beispiel', 'rufname' => 'Anni',
            'geburtsdatum' => '1995-11-05', 'geschlecht' => 20, 'krankheiten' => 'Heuschnupfen']);
        $anna->adressen()->attach(Adresse::query()->create(['strasse' => 'Beispielweg', 'hausnummer_von' => 12, 'hausnummer_bis' => 14, 'plz' => '77779', 'ort' => 'Talhausen']));
        $anna->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'anna.beispiel@example.org', 'privat' => true]));
        $anna->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'jugend@example.org', 'dienstlich' => true, 'verbandsadresse' => true]));
        Person::query()->create(['vorname' => 'Jonas', 'nachname' => 'Probe', 'geburtsdatum' => '2008-03-17', 'geschlecht' => 10, 'freizeitsperre' => true]);

        if ($gemeinde = Gemeinde::query()->where('name', 'Gemeinde am Markt')->first()) {
            $gemeinde->adressen()->attach(Adresse::query()->create(['strasse' => 'Marktplatz', 'hausnummer_von' => 2, 'plz' => '77777', 'ort' => 'Musterstadt']));
            $gemeinde->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'info@gemeinde1.example.org', 'dienstlich' => true]));
            $gemeinde->rufnummern()->attach(Rufnummer::query()->create(['vorwahl' => '07777', 'rufnummer' => '9900', 'dienstlich' => true]));
        }
        if ($verband = Verband::query()->where('kuerzel', 'MJV')->first()) {
            $verband->adressen()->attach(Adresse::query()->create(['strasse' => 'Verbandsallee', 'hausnummer_von' => 10, 'plz' => '77777', 'ort' => 'Musterstadt']));
            $verband->emailadressen()->attach(Emailadresse::query()->create(['adresse' => 'buero@jugendverband.example.org', 'dienstlich' => true]));
        }
    }
}
