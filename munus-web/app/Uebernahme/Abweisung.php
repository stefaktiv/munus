<?php

namespace App\Uebernahme;

use RuntimeException;

/** Eine Zeile wird nicht übernommen; die Meldung nennt den Grund (ohne Inhalte). */
class Abweisung extends RuntimeException {}
