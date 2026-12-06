# App „Munus Freizeitanmeldung“

Mit der App melden Eltern und Teilnehmer sich oder ihre Kinder zu Freizeiten von Verbänden an, die
Munus mit der Onlinekomponente nutzen. Die Angaben zu den Personen werden einmal in der App erfasst
und bleiben **nur auf dem Gerät**. Es gibt kein Benutzerkonto. Bei einer Anmeldung öffnet die App
das gewohnte Anmeldeformular des Verbands (`formular.php`) und füllt es vor; geprüft und
gespeichert wird wie bisher in der Onlinekomponente.

| Teil | Ort |
|---|---|
| Web-App (PWA, auch zum Installieren auf dem Startbildschirm) | [`web-online/app/`](../web-online/app/) |
| Android-App (Kotlin, Jetpack Compose), **experimentell** | [`android-app/`](../android-app/README.md) |
| Exporte der Onlinekomponente | `web-online/freizeitliste.php`, `verbandsliste.php` |
| Upload der Verbandsliste | `web-online/verbandsliste_insert.php` (signiert, aus Access) |
| Tests | `tools/test/app_formular.py`, `app_pwa.js`, `app_pwa_sicherung.js`; Android: `./gradlew test` |

Eine iOS-App ist nicht vorgesehen; auf iPhones lässt sich die Web-App über *Zum Home-Bildschirm*
installieren.

## Ablauf

1. **Verbände wählen:** Die App lädt die zentrale Verbandsliste (`verbandsliste.php` der zentralen
   Onlinekomponente) und merkt sich die gewählten Verbände.
2. **Freizeiten:** Für jeden gewählten Verband lädt sie `freizeitliste.php` von dessen
   Onlinekomponente (Zwischenspeicher 5 Minuten; ohne Netz wird der letzte Stand gezeigt).
   Filter: passend für eine Person (Alter am ersten Tag der Freizeit), Art (Freizeit, Event,
   Schulung), Zeitraum, Suchbegriff, auch abgelaufene Anmeldeschlüsse, Mitarbeiteranmeldung.
3. **Personen:** Haushalt (Anschrift, Kontakt, Erziehungsberechtigte, Notfallkontakt) und
   Personen (Name, Geburtsdatum, Geschlecht, Religion bzw. Gemeinde, auf Wunsch eigene Anschrift
   und eigene Kontaktdaten).
4. **Anmelden:** Person wählen, Hinweis prüfen und *Weiter zur Anmeldeseite*. Die Angaben gehen
   per **POST** an `formular.php` (nicht in der Adresse, damit sie nicht in Browserverläufen oder
   Server-Protokollen stehen). Die Web-App öffnet dafür ein neues Fenster, die Android-App eine
   eigene Ansicht.
5. **Datensicherung:** Alle Angaben lassen sich als JSON-Datei sichern und wieder einlesen
   (Web-App und Android-App lesen dieselbe Datei).

## Anmeldeformular: Aufruf per GET und POST

`formular.php` liest jeden Aufrufwert zuerst aus POST, dann aus GET (`Aufrufwert()` in
`funktionen.inc.php`). Bisherige Links mit `?fz=…&PNN=…` funktionieren unverändert.

| Feld | Inhalt |
|---|---|
| `fz` | ID der Freizeit (Pflicht) |
| `qi` | Quellinfo, aus der App `App` |
| `PNN`, `PVN` | Nachname, Vorname |
| `PGT` | Geburtsdatum `JJJJMMTT` |
| `PGS` | Geschlecht (`männlich`, `weiblich`) |
| `PRL` | Religion bzw. Gemeinde (Text wie in der Auswahlliste) |
| `AST`, `ANR`, `ABS`, `AZS` | Straße, Hausnummer (nur Ziffern), Buchstabe, Zusatz |
| `APL`, `AOR` | Postleitzahl, Ort |
| `EMA` | E-Mail |
| `TVW`, `TRN`, `HVW`, `HRN` | Telefon und Handy: Vorwahl und Rufnummer (nur Ziffern) |
| `HIN` | Hinweis (Freitext, höchstens 250 Zeichen) |
| `sp`, `mc` | `sp=ma` für eine Mitarbeiteranmeldung, `mc` der Mitarbeitercode |

Nicht erlaubt sind die Zeichen `& = § ! % ? < >` und Zeilenumbrüche (Spamschutz); die Apps
entfernen sie vorher.

## Zusatzangaben (Stufe 1: Hinweisfeld)

Bei Freizeiten, deren Art in `$VER_App_Zusatzangaben_Arten` steht (Standard: `1000` = Freizeit;
nicht bei Events und Schulungen), schlägt die App für das Hinweisfeld vor:

```
Notfallkontakt: <Name>, <Telefon> / Erziehungsberechtigt: <Name>, <Telefon>; <Name>, <Telefon>
```

Die Erziehungsberechtigten nur, wenn die Person am ersten Tag der Freizeit unter 18 ist. Der Text
kann vor dem Absenden geändert werden und landet über `Anmeldung_Zusatz` im Feld *Hinweis* der
Anmeldung in Munus.

**Stufe 2 (offen):** eigene Felder für Notfallkontakt und Erziehungsberechtigte im Formular, in
der Onlinekomponente und in Munus. Das Formular blendet die Felder für Erziehungsberechtigte per
JavaScript aus, sobald das Geburtsdatum eine volljährige Person ergibt; `datenueberpruefung.php`
prüft dieselbe Regel serverseitig, damit sie auch ohne JavaScript gilt.

## Mitarbeiteranmeldung mit Code

- Je Freizeit gibt es einen **Mitarbeitercode** (`FZ_online_MA_Code`, 4 bis 16 Zeichen A-Z und
  0-9). **Ohne Code ist keine Mitarbeiteranmeldung möglich.**
- In Access: Formular *Freizeit Menü*, Reiter *Online*, Feld *Mitarbeitercode*. Doppelklick
  erzeugt einen Zufallscode mit 8 Zeichen; leer bedeutet keine Mitarbeiteranmeldung. Der Code gilt
  nach *Online stellen*. Er ist unabhängig vom *Onlinecode* (`FZ_online_MA_ZC`) für die
  Teilnehmerlisten.
- Der Verband gibt den Code an seine Mitarbeiter weiter. Schreibweise egal (Klein-, Großbuchstaben,
  Leerzeichen, Bindestriche).
- `formular.php?fz=…&sp=ma` fragt den Code ab (Feld `mc`), wenn er fehlt oder falsch ist. Mit
  gültigem Code ist der Status *Mitarbeiter* vorausgewählt; der Code wird versteckt bis
  `datenbankeintrag.php` weitergereicht und dort erneut geprüft. Ein manipuliertes Formular mit
  Status *Mitarbeiter* ohne gültigen Code wird abgewiesen.
- **Bremse:** nach 10 falschen Codes je IP-Adresse und Stunde keine weiteren Versuche. Gespeichert
  wird nur eine Prüfsumme (HMAC) der IP-Adresse (Tabelle `Fehlversuche`).
- `freizeitliste.php` meldet je Freizeit `mitarbeiteranmeldung: true`, wenn ein Code hinterlegt ist,
  aber nie den Code selbst.

## Export `freizeitliste.php`

Öffentlich, JSON, `Access-Control-Allow-Origin: *`, 5 Minuten zwischenspeicherbar. Enthalten sind
Freizeiten mit Beginn ab heute, nicht im Profil *Nur Offline* (Katalog 27, Wert 10), die eine
Teilnehmer- oder Mitarbeiteranmeldung erlauben.

```json
{
  "format": "munus-freizeitliste", "version": 1, "stand": "2027-01-01T10:00:00+01:00",
  "verband": { "id": 1, "name": "…", "name_kurz": "…", "kuerzel": "…", "strasse": "…", "plz": "…",
               "ort": "…", "telefon": "…", "email": "…", "webseite": "…", "datenschutz": "…",
               "reisebedingungen": "…", "religionsabfrage": true },
  "religionen": ["…", "", "…"],
  "freizeiten": [{
    "id": 1001, "titel": "…", "untertitel": "…", "art": { "wert": 1000, "text": "Freizeit" },
    "zusatzangaben": true, "ort": "…", "land": "…", "abfahrtsort": "…",
    "beginn": "2027-07-10", "ende": "2027-07-20", "alter_min": 8, "alter_max": 12,
    "preis": 289.5, "preis_info": "…", "fruehbucher": { "preis": 259, "bis": "2027-03-31" },
    "anmeldeschluss": "2027-06-01T23:59:59+02:00", "status": { "wert": 10, "text": "…" },
    "leitung": "…", "beschreibung": "…", "leistungen": "…", "leistungen_extern": "…",
    "teilnehmeranmeldung": true, "mitarbeiteranmeldung": true,
    "anmeldung": "https://…/formular.php?fz=1001", "anmeldung_extern": "https://…"
  }]
}
```

`religionen` nur bei aktiver Religionsabfrage (leere Einträge sind Trenner in der Auswahl).
`alter_max` 99 heißt „ohne Obergrenze“. Fehlende Werte sind `null` oder entfallen. Neue Felder
werden ergänzt, ohne `version` zu erhöhen; die Apps ignorieren unbekannte Felder.

## Verbandsliste (zentral)

Die Liste der Verbände, die in der App erscheinen, kommt aus der **Zentraldatei** und liegt auf
**einer** zentralen Onlinekomponente:

1. SQL Server, Datenbank `[Zentraldateien]`, Tabelle `Verbände`: für jeden Verband
   `VER_Online_URL` (Adresse seiner Onlinekomponente, z. B. `https://anmeldung.example.org`,
   ohne `/` am Ende) eintragen und `VER_App_anzeigen = 1` setzen (derzeit in SSMS).
2. Auf der zentralen Onlinekomponente in `config/verbandinfo.php`
   `$VER_Verbandsliste_zentral = true;` setzen.
3. In Access als Entwickler: *Datenbankmenü*, Reiter *Verband*, *Verbandsliste hochladen*.
   Access liest `Prod_Aufruf_Verbandsliste_App` und sendet die Liste signiert an
   `verbandsliste_insert.php`; die bisherige Liste wird ersetzt.
4. Die Apps lesen `verbandsliste.php` (öffentlich, JSON):

```json
{ "format": "munus-verbandsliste", "version": 1, "stand": "…",
  "verbaende": [{ "id": 1, "name": "…", "kuerzel": "…", "art": "…", "webseite": "https://…",
                  "freizeitliste": "https://anmeldung.example.org/freizeitliste.php" }] }
```

Die Adresse von `verbandsliste.php` wird beim Bau der Apps eingetragen: Web-App in
`web-online/app/index.html` (`<meta name="munus-verbandsliste">`, Standard: die eigene
Onlinekomponente), Android-App in `android-app/gradle.properties` (`munus.verbandsliste`).
Fehlt die zentrale Liste, bietet die Web-App die Freizeiten der eigenen Onlinekomponente an
(`<meta name="munus-freizeitliste">`).

## Datenschutz

- Gespeichert wird nur auf dem Gerät: Web-App im `localStorage` des Browsers, Android-App in einer
  Datei im privaten App-Speicher. Die Android-Cloud-Sicherung ist ausgeschaltet.
- Geladen werden nur öffentliche Listen. Personendaten verlassen das Gerät erst beim Tippen auf
  *Weiter zur Anmeldeseite* und gehen dann nur an die Onlinekomponente des gewählten Verbands.
- Die Web-App lädt keine fremden Dateien (Content-Security-Policy, keine Schriften oder Skripte
  von Dritten); der Service Worker speichert nur die eigenen Programmdateien.
- *Alle Angaben löschen* entfernt alles von diesem Gerät.

## Sicherungsdatei

```json
{ "format": "munus-app-sicherung", "version": 1, "gesichert": "…" (nur Web-App),
  "haushalt": { … }, "personen": [ … ], "verbaende": [ … ], "filter": { … } }
```

Felder des Haushalts und der Personen: `strasse`, `hausnummer`, `buchstabe`, `zusatz`, `plz`,
`ort`, `email`, `tel_vorwahl`, `tel_nummer`, `handy_vorwahl`, `handy_nummer`, `notfall_name`,
`notfall_tel`; nur Haushalt: `erz1_name`, `erz1_tel`, `erz2_name`, `erz2_tel`; nur Person: `id`,
`vorname`, `nachname`, `geburtsdatum` (ISO), `geschlecht`, `religion`, `eigene_adresse`.
