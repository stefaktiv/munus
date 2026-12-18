<?php

namespace App\Online;

/** Die Onlinekomponente kennt die aufgerufene Schnittstelle nicht (HTTP 404), z. B. weil sie älter ist. */
class SchnittstelleFehlt extends OnlineFehler {}
