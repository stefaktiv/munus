<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class DatenmodellTest extends TestCase
{
    use RefreshDatabase;

    public function test_alle_tabellen_haben_deutsche_namen(): void
    {
        $tabellen = array_column(Schema::getTables(Schema::getConnection()->getDatabaseName()), 'name');

        foreach (['benutzer', 'migrationen', 'sitzungen', 'zwischenspeicher', 'warteschlange', 'katalogwerte',
            'rolle_recht', 'benutzer_rolle', 'benutzer_recht', 'protokoll', 'verbaende', 'gemeinden',
            'jugendringe', 'organisationen', 'personen', 'adressen', 'rufnummern', 'emailadressen', 'konten',
            'adresse_inhaber', 'rufnummer_inhaber', 'emailadresse_inhaber', 'konto_inhaber',
            'person_gemeinde', 'person_gemeinde_aufgaben', 'person_verband', 'person_jugendring', 'gemeinde_jugendring',
            'person_organisation', 'person_beziehungen', 'einstellungen', 'freizeiten', 'freizeit_verband', 'anmeldungen', 'freizeitoptionen', 'ressourcen', 'anmeldung_ressource', 'fuehrungszeugnisse', 'qualifikationen',
            'buchungsjahre', 'buchungskategorien', 'buchungskonten', 'buchungsschlagworte', 'buchungsarten', 'buchungen', 'umsaetze', 'zuwendungsbestaetigungen', 'zuwendungsbestaetigung_buchung', 'zuwendungsbestaetigungen_doppel', 'mailversaende', 'mailversand_empfaenger', 'mailversand_anhaenge', 'freizeitdokumente', 'online_abgleiche'] as $tabelle) {
            $this->assertContains($tabelle, $tabellen);
        }

        foreach (['users', 'migrations', 'sessions', 'cache', 'jobs', 'failed_jobs', 'password_reset_tokens'] as $englisch) {
            $this->assertNotContains($englisch, $tabellen, "Englische Tabelle {$englisch} gefunden");
        }
    }

    public function test_tabellen_und_spalten_ohne_umlaute(): void
    {
        foreach (Schema::getTables(Schema::getConnection()->getDatabaseName()) as $tabelle) {
            $this->assertMatchesRegularExpression('/^[a-z0-9_]+$/', $tabelle['name']);
            foreach (Schema::getColumnListing($tabelle['name']) as $spalte) {
                $this->assertMatchesRegularExpression('/^[a-z0-9_]+$/', $spalte, "{$tabelle['name']}.{$spalte}");
            }
        }
    }

    public function test_benutzer_hat_deutsche_spalten(): void
    {
        $this->assertSame(
            ['id', 'vorname', 'nachname', 'emailadresse', 'emailadresse_bestaetigt_am', 'kennwort', 'kennwort_aendern',
                'angemeldet_bleiben_token', 'aktiv', 'angelegt_am', 'geaendert_am', 'angelegt_von', 'geaendert_von', 'signatur', 'funktion', 'unterschrift'],
            Schema::getColumnListing('benutzer'),
        );
    }
}
