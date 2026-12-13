<?php

namespace Tests\Feature;

use App\Providers\AppServiceProvider;
use Illuminate\Http\Middleware\TrustProxies;
use Tests\TestCase;

/** Betrieb hinter einem Reverse-Proxy, z. B. der NAS (MUNUS_PROXYS) */
class ReverseProxyTest extends TestCase
{
    protected function tearDown(): void
    {
        TrustProxies::flushState();
        parent::tearDown();
    }

    public function test_ohne_vertrauten_proxy_wird_auf_https_umgeleitet(): void
    {
        config(['app.url' => 'https://munus.example.org']);

        $this->get('http://munus.example.org/up', ['X-Forwarded-Proto' => 'https'])->assertRedirect('https://munus.example.org/up');
    }

    public function test_hinter_vertrautem_proxy_gilt_https(): void
    {
        config(['app.url' => 'https://munus.example.org', 'munus.proxys' => '*']);
        AppServiceProvider::proxysVertrauen();

        $this->get('http://munus.example.org/up', ['X-Forwarded-Proto' => 'https'])->assertOk();
    }
}
