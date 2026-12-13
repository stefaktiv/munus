<?php

namespace App\Online;

use RuntimeException;

/** Fehler beim Aufruf der Onlinekomponente; die Meldung ist für Benutzer gedacht. */
class OnlineFehler extends RuntimeException {}
