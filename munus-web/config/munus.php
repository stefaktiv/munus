<?php

return [

    /*
    | Betriebsart dieser Installation:
    | - intern:   Verwaltung im geschützten Netz (z. B. NAS), ohne öffentliche Seiten
    | - online:   nur die Onlinekomponente (Formulare, Schnittstellen) auf einem Webspace
    | - komplett: beides in einer Installation
    | Bis die Onlinekomponente auf Laravel umgestellt ist, läuft online weiter die
    | PHP-Onlinekomponente aus Munus 1.
    */
    'betriebsart' => env('MUNUS_BETRIEBSART', 'intern'),

    /*
    | Vertrauenswürdige Reverse-Proxys (z. B. der NAS), die die Verschlüsselung übernehmen: „*“
    | für alle oder eine Liste von Adressen, durch Kommas getrennt. Leer = keiner.
    */
    'proxys' => env('MUNUS_PROXYS'),

    /*
    | Vorgeschalteter Kennwortschutz (HTTP-Basic) für Testumgebungen. Ist ein Benutzer
    | eingetragen, verlangt jede Seite diesen Zugang, und Suchmaschinen werden
    | ausgesperrt.
    */
    'testzugang' => [
        'benutzer' => env('TESTZUGANG_BENUTZER'),
        'kennwort' => env('TESTZUGANG_KENNWORT'),
    ],

    /*
    | Onlinekomponente (öffentlicher Teil auf einem Webspace, docs/onlinekomponente.md). Die
    | Verwaltung ruft sie auf, nie umgekehrt. Adresse ohne "/" am Ende; der Schlüssel ist
    | derselbe wie $VER_HMAC_Schluessel der Onlinekomponente (mindestens 32 Zeichen).
    | Der Testzugang ist nur nötig, wenn die Onlinekomponente zusätzlich per Kennwort
    | geschützt ist (Musterumgebung).
    */
    'online' => [
        'adresse' => env('MUNUS_ONLINE_ADRESSE'),
        'schluessel' => env('MUNUS_ONLINE_SCHLUESSEL'),
        'nur_https' => (bool) env('MUNUS_ONLINE_NUR_HTTPS', true),
        'zugang_benutzer' => env('MUNUS_ONLINE_ZUGANG_BENUTZER'),
        'zugang_kennwort' => env('MUNUS_ONLINE_ZUGANG_KENNWORT'),
        'zeitlimit' => (int) env('MUNUS_ONLINE_ZEITLIMIT', 30),
    ],

    /*
    | Zentraldatei (gemeinsame Datenbank aller Verbände, Verbindung „zentraldatei“ in
    | config/database.php): Kennung dieses Verbands (z. B. sein Kürzel, eindeutig unter allen
    | Verbänden) und der gemeinsame Schlüssel, mit dem Name und Geburtsdatum zu Prüfsummen werden
    | (bei allen Verbänden derselbe, mindestens 32 Zeichen). Fehlt eines, ist sie abgeschaltet.
    */
    'zentraldatei' => [
        'kennung' => env('ZENTRALDATEI_KENNUNG'),
        'schluessel' => env('ZENTRALDATEI_SCHLUESSEL'),
    ],

    /*
    | Testumgebung: Ist eine Adresse eingetragen, gehen alle Serienmails dorthin statt an die
    | Empfänger; der Betreff nennt den eigentlichen Empfänger.
    */
    'mail_umleitung' => env('MAIL_UMLEITUNG'),

    /*
    | Adresse des Quelltexts. Die AGPL verlangt, Benutzern im Netz den Quelltext der
    | laufenden Fassung anzubieten; der Link steht im Fuß jeder Seite.
    */
    'quelltext' => env('MUNUS_QUELLTEXT', 'https://github.com/stefaktiv/munus'),

    /*
    | Umgebungen, in denen die Datenbank mit Musterdaten neu aufgebaut werden darf.
    */
    'musterdaten_erlaubt_in' => ['local', 'testing', 'testumgebung'],

    /*
    | Wo die Übernahme aus Munus 1 (munus:uebernahme) laufen darf. Nie in der Testumgebung:
    | dort gibt es nur Musterdaten.
    */
    'uebernahme_erlaubt_in' => ['local', 'testing', 'production'],

    /*
    | Wo Katalogwerte verwendet werden: Katalog => [[Tabelle, Spalte], ...]. Ein Katalogwert,
    | der irgendwo eingetragen ist, lässt sich nicht löschen (nur auf „inaktuell“ setzen).
    | Jede neue Tabelle mit Katalogspalten trägt sich hier ein; verschlüsselte Spalten
    | mit dem Zusatz 'verschluesselt' (dann wird jede Zeile entschlüsselt geprüft), Listen von
    | Katalogwerten (JSON) mit dem Zusatz 'json'.
    */
    'katalogverwendung' => [
        2 => [['freizeiten', 'art']],
        3 => [['anmeldungen', 'status']],
        4 => [['ressourcen', 'zielgruppe']],
        5 => [['freizeiten', 'bestaetigungsart']],
        6 => [['person_verband', 'arbeitsbereich']],
        7 => [['person_verband', 'funktion']],
        9 => [['gemeinden', 'bezirk']],
        10 => [['personen', 'geburtsland'], ['adressen', 'land'], ['freizeiten', 'land']],
        11 => [['personen', 'religion', 'verschluesselt']],
        12 => [['gemeinden', 'konfession']],
        15 => [['organisationen', 'art']],
        16 => [['organisationen', 'rechtsform']],
        17 => [['person_organisation', 'art']],
        18 => [['qualifikationen', 'art']],
        19 => [['qualifikationen', 'stufe']],
        23 => [['personen', 'geschlecht']],
        25 => [['freizeiten', 'status']],
        26 => [['freizeiten', 'logo']],
        27 => [['freizeiten', 'veroeffentlichung']],
        28 => [['ressourcen', 'kategorie']],
        35 => [['person_gemeinde_aufgaben', 'art']],
        36 => [['person_gemeinde_aufgaben', 'funktion']],
        37 => [['jugendringe', 'ebene']],
        38 => [['jugendringe', 'bezirk']],
        39 => [['person_jugendring', 'funktion']],
        41 => [['person_beziehungen', 'beziehung']],
        42 => [['verbaende', 'art']],
        44 => [['anmeldungen', 'aufmerksam']],
        49 => [['anmeldungen', 'aufgaben', 'json']],
    ],

    /*
    | Inhaber von Kontaktdaten: Kurzname (Spalte inhaber_typ) => Bezeichnung. Die Klassen
    | stehen in der Morph-Zuordnung im AppServiceProvider.
    */
    'inhabertypen' => [
        'person' => 'Person',
        'gemeinde' => 'Gemeinde',
        'verband' => 'Verband',
        'jugendring' => 'Jugendring',
        'organisation' => 'Organisation',
    ],

];
