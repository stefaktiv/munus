<?php

namespace Tests;

use App\Models\Einstellung;
use App\Models\Katalogwert;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        // Statische Zwischenspeicher dürfen nicht von einem Test in den nächsten wandern.
        Katalogwert::zwischenspeicherLeeren();
        Einstellung::zwischenspeicherLeeren();
    }
}
