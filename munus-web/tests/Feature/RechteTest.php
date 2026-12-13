<?php

namespace Tests\Feature;

use App\Models\Benutzer;
use App\Models\Katalogwert;
use App\Models\Protokolleintrag;
use App\Models\Recht;
use App\Models\Rolle;
use App\Support\Aussperrschutz;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class RechteTest extends TestCase
{
    use RefreshDatabase;

    private function rolle(string $kuerzel): Rolle
    {
        return Rolle::query()->where('kuerzel', $kuerzel)->firstOrFail();
    }

    public function test_rechte_und_rollen_sind_angelegt(): void
    {
        $this->assertSame(32, Recht::query()->count());
        // „Datensicherung“ gehört bewusst zu keiner Rolle
        $this->assertTrue(Recht::query()->where('kuerzel', 'daten.sichern')->firstOrFail()->rollen()->doesntExist());
        $this->assertTrue(Recht::query()->where('nicht_loeschbar', false)->doesntExist());
        $this->assertSame(['verwaltung', 'mitarbeiter', 'kassierer', 'nur_lesen'], Rolle::query()->orderBy('wert')->pluck('kuerzel')->all());
        $this->assertSame(31, $this->rolle('verwaltung')->rechte()->count());
        $this->assertTrue($this->rolle('verwaltung')->nicht_loeschbar);
        $this->assertTrue($this->rolle('kassierer')->rechte()->where('kuerzel', 'zuwendungsbestaetigungen.erstellen')->exists());
        foreach (['mitarbeiter', 'kassierer', 'nur_lesen'] as $rolle) {
            $this->assertFalse($this->rolle($rolle)->rechte()->where('kuerzel', 'personen.sensibel')->exists(), $rolle);
        }
        $this->assertSame(['Recht', 'Rolle'],
            Katalogwert::query()->where('katalog', 1)->whereIn('wert', [47, 48])->orderBy('wert')->pluck('klartext')->all());
    }

    public function test_neue_rolle_bekommt_katalog_und_naechste_nummer(): void
    {
        $rolle = Rolle::query()->create(['klartext' => 'Freizeitleitung']);

        $this->assertSame(Katalogwert::ROLLEN, $rolle->katalog);
        $this->assertSame(5, $rolle->wert);
    }

    public function test_wirksam_ist_die_summe_aus_rollen_und_einzelrechten(): void
    {
        $benutzer = Benutzer::factory()->create();
        $this->assertFalse($benutzer->darf('daten.aendern'));

        $benutzer->rollen()->attach($this->rolle('mitarbeiter'));
        $benutzer->rechte()->attach(Recht::query()->where('kuerzel', 'protokoll.sehen')->first());
        $benutzer->rechteNeuLaden();

        $this->assertTrue($benutzer->darf('daten.aendern'));
        $this->assertTrue($benutzer->darf('protokoll.sehen'));
        $this->assertFalse($benutzer->darf('benutzer.verwalten'));
        $this->assertTrue($benutzer->can('daten.aendern'));
        $this->assertFalse($benutzer->can('daten.loeschen'));
    }

    public function test_inaktuelle_rollen_und_rechte_sowie_inaktive_benutzer_wirken_nicht(): void
    {
        $benutzer = Benutzer::factory()->create();
        $benutzer->rollen()->attach($this->rolle('mitarbeiter'));

        $this->rolle('mitarbeiter')->update(['inaktuell' => true]);
        $this->assertFalse($benutzer->rechteNeuLaden()->darf('daten.aendern'));

        $this->rolle('mitarbeiter')->update(['inaktuell' => false]);
        Recht::query()->where('kuerzel', 'daten.aendern')->first()->update(['inaktuell' => true]);
        $this->assertFalse($benutzer->rechteNeuLaden()->darf('daten.aendern'));
        $this->assertTrue($benutzer->rechteNeuLaden()->darf('email.versenden'));

        $benutzer->update(['aktiv' => false]);
        $this->assertFalse($benutzer->darf('email.versenden'));
    }

    public function test_aussperrschutz(): void
    {
        $admin = Benutzer::factory()->create();
        $this->assertTrue(Aussperrschutz::verletzt());

        $admin->rollen()->attach($this->rolle('verwaltung'));
        $this->assertFalse(Aussperrschutz::verletzt());

        $admin->update(['aktiv' => false]);
        $this->assertTrue(Aussperrschutz::verletzt());
    }

    public function test_aenderungen_werden_protokolliert_kennwort_nur_maskiert(): void
    {
        $admin = Benutzer::factory()->create(['vorname' => 'Anna']);
        $this->actingAs($admin);

        $admin->update(['vorname' => 'Lena', 'kennwort' => 'neuesKennwort1']);
        $eintrag = Protokolleintrag::query()->where('aktion', Protokolleintrag::GEAENDERT)->latest('id')->first();

        $this->assertSame('benutzer', $eintrag->tabelle);
        $this->assertSame($admin->id, $eintrag->benutzer_id);
        $this->assertSame(['alt' => 'Anna', 'neu' => 'Lena'], $eintrag->aenderungen['vorname']);
        $this->assertSame(['alt' => '***', 'neu' => '***'], $eintrag->aenderungen['kennwort']);
        $this->assertStringNotContainsString('neuesKennwort1', json_encode($eintrag->aenderungen));

        $admin->rollen()->attach($this->rolle('kassierer'));
        $admin->rollen()->detach($this->rolle('kassierer'));
        $this->assertSame(['zugeordnet', 'entfernt'], Protokolleintrag::query()->where('tabelle', 'benutzer_rolle')
            ->orderBy('id')->pluck('aktion')->all());
        $this->assertSame('Lena '.$admin->nachname.': Kassierer',
            Protokolleintrag::query()->where('tabelle', 'benutzer_rolle')->value('hinweis'));
    }
}
