<?php

namespace Tests\Feature;

use Tests\TestCase;

class TestzugangTest extends TestCase
{
    public function test_ohne_testzugang_ist_die_anmeldeseite_erreichbar(): void
    {
        $this->get('/login')->assertOk()->assertSee('Munus');
    }

    public function test_mit_testzugang_wird_ein_kennwort_verlangt(): void
    {
        config(['munus.testzugang.benutzer' => 'tester', 'munus.testzugang.kennwort' => 'geheim']);

        $this->get('/login')
            ->assertUnauthorized()
            ->assertHeader('WWW-Authenticate')
            ->assertHeader('X-Robots-Tag', 'noindex, nofollow');

        $this->get('/login', ['PHP_AUTH_USER' => 'tester', 'PHP_AUTH_PW' => 'falsch'])->assertUnauthorized();
    }

    public function test_mit_richtigem_testzugang_ist_die_seite_erreichbar(): void
    {
        config(['munus.testzugang.benutzer' => 'tester', 'munus.testzugang.kennwort' => 'geheim']);

        $this->withHeader('Authorization', 'Basic '.base64_encode('tester:geheim'))
            ->get('/login')
            ->assertOk()
            ->assertHeader('X-Robots-Tag', 'noindex, nofollow');
    }

    public function test_testzugang_ohne_kennwort_laesst_niemanden_durch(): void
    {
        config(['munus.testzugang.benutzer' => 'tester', 'munus.testzugang.kennwort' => '']);

        $this->withHeader('Authorization', 'Basic '.base64_encode('tester:'))
            ->get('/login')
            ->assertUnauthorized();
    }
}
