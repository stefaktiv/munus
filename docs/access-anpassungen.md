# Anpassungen in der Access-Datenbank

Diese Liste beschreibt, was sich für die Access-Datenbank gegenüber der früheren
Onlinekomponente ändert. Die Grundsätze:

**Was gleich bleibt**
- Dateinamen der Schnittstellen
- POST- und GET-Parameter
- Aufbau der XML-Antworten

**Was sich ändert**
- der Zugangsschutz
- der Zeichensatz
- einzelne, unten genannte Punkte

## 1. Zugangsschutz: Signatur statt `ZC=` (alle Schnittstellen) – umgesetzt

Der Parameter `ZC=` bzw. `ZC2=` entfällt, stattdessen wird jeder Aufruf signiert. Die
Umstellung ist im Access-Export (`access-export/module/`) erledigt.

**Wie der Code jetzt aufruft**
- **Formulardaten:** Die zentralen Funktionen `Onlineschnittstelle` und
  `Onlineschnittstelle_XML` (`Funktionen_Modul`) senden über `Munus_Senden`, ebenso die
  drei eigenen Aufrufe in `Freizeiten_Modul`.
- **Datei-Upload:** `Dokumente_Modul` lädt Dateien mit `Munus_Datei_Senden` hoch.
- **Rückmeldungen der Gemeindemitarbeiter:** Abholen und „importiert“ melden laufen
  über `Munus_Holen`.
- **Zugangscode:** Der alte Tages-Zugangscode ist vollständig entfernt (siehe unten).

Alle Funktionen stehen im Modul [`MunusZugang.bas`](MunusZugang.bas), das als
`access-export/module/MunusZugang.bas` zur Datenbank gehört. Die Beschreibung des Verfahrens
und Testvektoren stehen in [`zugang-hmac.md`](zugang-hmac.md).

**Einrichten**
1. Die SQL-Server-Datenbank mit `sql-server/munus_aufbau.sql` aufbauen; sie enthält die
   Spalte `DE_HMAC_Schluessel` und die angepassten Prozeduren der Datenbankeinstellungen.
   **Nur das aktuelle Frontend verwenden:** Ein älteres Frontend übergibt die
   Einstellungen an anderen Positionen und würde beim Speichern falsche Werte schreiben.
2. In Access im Direktfenster `Munus_Selbsttest` ausführen; das muss `True` ergeben.
3. Im **Datenbankmenü, Reiter Verband**, in das Feld **„HMAC-Schlüssel“** den Wert von
   `$VER_HMAC_Schluessel` aus `config/verbandinfo.php` eintragen und *Übernehmen*. Der
   Schlüssel muss mindestens 32 Zeichen lang sein; das Feld zeigt ihn nur als `****`.
   Er steht danach in den Datenbankeinstellungen, gilt sofort und für alle
   Arbeitsplätze. Ein Schlüssel reicht für alle Schnittstellen, auch für die
   Gemeindemitarbeiter.
4. In den Datenbankeinstellungen die Adressen für die Rückmeldungen prüfen:
   - `DE_PersGmd_einlesen_URL` → `persgmdexport.php`
   - `DE_PersGmd_importiert_URL` → `persgmdimportiert.php`

   Ein alter Anhang wie `?ZC2=` wird ignoriert.

**Was sich nebenbei verbessert**
- **Werte werden korrekt kodiert:** Umlaute, `+`, `%`, `#` usw. Bisher wurde nur das
  Leerzeichen kodiert; ein `+` kam dadurch als Leerzeichen an, und nach einem `%` oder
  `#` wurde der Text verfälscht. Ein `&` innerhalb eines Wertes trennt weiterhin Felder.
  Solche Werte deshalb wie bisher mit `URLEncode` kodieren.
- **Funktionen der Gemeindemitarbeit:** Sie werden an `pgmaeintragen.php` gesendet. Die
  bisherige Adresse `pgma_insert.php` gab es online nicht.
- **Meldung „importiert“:** Das Ergebnis wird über den Text (`+++`, `###`, `---`)
  ausgewertet, nicht mehr an einer festen Zeichenposition.
- **Upload:** Doppelte Felder (`DS_ID`) und ein Tippfehler (`Beutzer_ID`) beim Upload
  sind behoben.

**Voraussetzungen**
- Die Uhr des Access-Rechners geht richtig; erlaubt sind höchstens 5 Minuten Abweichung.
- Die Verbindung läuft über HTTPS.

**Entfernt**
- Die drei Eingabefelder für den Zugangscode (Tag, Monat, Jahr) im Datenbankmenü; an ihrer
  Stelle steht das Feld „HMAC-Schlüssel“.
- Die zugehörigen Spalten in `Datenbankeinstellungen` sowie die nicht mehr genutzten
  Spalten für `ZC`-Anhänge der Adressen (Anmeldung, Freizeit, Gemeindemitarbeiter).
- Die Prozedur `Prod_Aufruf_Zugangscode`.
- In `Prod_Update_Datenbankeinstellungen` ersetzt ein Parameter (Position 31) die
  bisherigen drei. Beide Aufrufe im Frontend (`Datenbankmenü` und das Setzen des
  Superuser-Kennworts in `Funktionen_Modul`) sind angepasst.

## 2. Zeichensatz UTF-8

- Alle Antworten kommen in UTF-8: XML, Texte wie `+++Erfolg!…+++` und HTML.
- Gesendete Texte sollten UTF-8-kodiert sein (`Munus_UrlWert`). Latin-1 wird
  übergangsweise noch erkannt.
- In der Datenbank sind jetzt alle Zeichen möglich, auch Emoji und nicht-lateinische
  Schriften.

## 3. Datums- und Betragswerte

| Wert | wird angenommen als |
|---|---|
| Datum | `JJJJ-MM-TT` oder `TT.MM.JJJJ`; leer oder ungültig = kein Datum (NULL statt `0000-00-00`) |
| Datum mit Uhrzeit (z. B. `FZ_Anmeldeschluss`) | wie oben, optional mit ` HH:MM[:SS]` |
| Beträge (`FZ_Preis`, `Res_Buchung_Betrag` …) | mit Komma oder Punkt: `199,50`, `199.50`, `1.299,50` |

In den XML-Antworten erscheinen fehlende Datumswerte als leeres Element und nicht mehr
als `0000-00-00`.

## 4. Dokumente (Bilder, Flyer, PDFs)

**`dokumentenspeicher_insert.php`**
- Die Dokumente werden nur noch in der Datenbank gespeichert, nicht mehr als Datei im
  Webverzeichnis (`uploads/`).
- Erlaubt sind `pdf`, `jpg`, `jpeg`, `png`, `gif` und `webp` bis 16 MB.
- `DS_Dateiendung` muss zum Inhalt passen.
- Neue Rückmeldewerte:

  | Wert | Bedeutung |
  |---|---|
  | `-4` | keine gültige `DS_ID` |
  | `-5` | keine Datei empfangen |
  | `-6` | Datei leer oder zu groß; auch wenn der Webserver sie wegen seiner Grenzen verwirft |
  | `-7` | Dateityp nicht erlaubt |
  | `-8` | Inhalt passt nicht zur Endung |

**Öffentliche Adresse:** `dokument.php?id=DS_ID`
- Ausgeliefert werden nur die Verwendungszwecke 310 (Titelbild), 311 (weitere Bilder) und
  320 (Flyer). Alle anderen Dokumente sind von außen nicht abrufbar.
- Frühere Links auf `uploads/…` funktionieren nicht mehr. Die Bestätigungsmails liefern
  bereits die neuen Adressen.

## 5. Gemeindemitarbeiter

Die festen Rollenfelder (`PersGmd_Pastor`, `PersGmd_Jugendarbeit` … und
`PersGmd_Sonstige_Aufgabe`) gibt es nicht mehr. Aufgaben stehen ausschließlich in
`PersGmd_Mitarbeiter`.

**Hochladen (wie bisher)**
- `persgmdeintragen.php` lädt die Person hoch.
- `pgmaeintragen.php` lädt **jede Aufgabe** der Person hoch.
- Beim erneuten Hochladen einer Person werden online angelegte, noch nicht übernommene
  Aufgaben verworfen.

**Rückmeldelink (unverändert)**

`persgmdrueckmeldung.php?ha=CODE&pgid=PersGmd_ID&pid=Pers_ID&gid=Gmd_ID&rm=1|2|3`

| `rm` | Bedeutung |
|---|---|
| 1 | aktuell |
| 2 | ändern |
| 3 | nicht mehr aktuell |

Der Code muss 16 bis 64 Buchstaben oder Ziffern lang sein.

**Abholen: `persgmdexport.php`**
- Die bisherigen Rollen-Elemente entfallen.
- Neu enthält jeder `<Gemeindemitarbeiter>` einen Block:

  ```xml
  <Aufgaben>
    <Aufgabe>
      <PGMA_ID_online>3</PGMA_ID_online>
      <PGMA_ID>0</PGMA_ID>                <!-- 0 = online neu angelegt -->
      <PersGmd_ID>3001</PersGmd_ID>
      <PGMA_Art>2</PGMA_Art>
      <PGMA_Funktion>4</PGMA_Funktion>
      <PGMA_Funktion_Freitext>Beamer und Ton</PGMA_Funktion_Freitext>
      <PGMA_Beginn>2026-11-14</PGMA_Beginn>
      <PGMA_Ende></PGMA_Ende>             <!-- gesetzt, wenn online beendet -->
      <PGMA_inaktuell>0</PGMA_inaktuell>  <!-- -1 = online als beendet gemeldet -->
      <PGMA_Anlagedatum>2026-11-14</PGMA_Anlagedatum>
      <PGMA_online_angelegt_durch>online</PGMA_online_angelegt_durch>
    </Aufgabe>
  </Aufgaben>
  ```

- Beim Import in Access gilt für jede Aufgabe:
  - `PGMA_ID = 0`: als neue Aufgabe anlegen.
  - `PGMA_inaktuell = -1`: bestehende Aufgabe mit `PGMA_ID` beenden (Datum `PGMA_Ende`).

**Katalogschlüssel einstellen**

Damit die Onlinekomponente Funktionen und Arten als Auswahlliste anbieten kann, stehen
die Katalogschlüssel in `config/verbandinfo.php`:
- `$VER_Kat_PGMA_Art`
- `$VER_Kat_PGMA_Funktion`

Die Katalogwerte selbst kommen wie bisher über `katalogwerte_insert.php`. Ohne diese
Einstellung können Aufgaben nur als Freitext ergänzt werden. Bestehende Aufgaben
erscheinen dann als „Aufgabe Nr. …“.

## 6. Jahresprogramm-Portal entfernt

Die Schnittstellen für ein externes Jahresprogramm-Portal (`getFz.php`, `getBild.php`,
`getFlyer.php`, `fzlisteexport.php`, `update_portal.php` und der Export der
Verbandsdaten) sind entfernt. Die Daten stellt ausschließlich die eigene Onlinekomponente
bereit. Das gedruckte Jahresprogramm (Druckmenü) bleibt; es enthält die Freizeiten mit dem
Profil „Online + gedrucktes Jahresprogramm“.

Die Angaben, die früher nur das Portal zeigte (Untertitel, Status, Kategorie, Leitung,
Leistungen, Leistungen anderer Anbieter, Hinweis zum Preis, Anmeldeschluss), werden weiter
mit der Freizeit hochgeladen und stehen jetzt im Kopf des Anmeldeformulars
(`formular.php`). Status und Kategorie werden über die Kataloge 25 und 26 aufgelöst.

## 7. Einzelne Schnittstellen

| Schnittstelle | Änderung |
|---|---|
| `datenbankeinstellungen_insert.php` | `DE_Passwort` wird nicht mehr gespeichert (das Feld gibt es nicht mehr). |
| `freizeiten_insert.php` | Neue Freizeiten konnten wegen eines SQL-Fehlers nicht angelegt werden; behoben. |
| `freizeitoptionen_delete.php` | Syntaxfehler behoben; die Schnittstelle war vorher nie lauffähig. |
| `persgmdeintragen.php` | `PersGmd_Link_letzte_Abfrage_durch_Nachname` wird jetzt übernommen (Tippfehler im Feldnamen). |
| `persfzbest.php`, `tnlistenanforderung.php` | Codes in den Links müssen aus 4 bis 64 Buchstaben oder Ziffern bestehen. |

## 8. Online erzeugte Codes

Gruppencodes (`Res_Zugangscode`), Anmeldecodes (`Anmeldung_ZC`) und
Newsletter-Bestätigungscodes (`NLA_ZC`) haben jetzt 16 Zeichen und werden
kryptografisch zufällig erzeugt. Felder in Access, die diese Codes aufnehmen, müssen
mindestens 16 Zeichen fassen.

## 9. Datenbank (nur bei direktem Zugriff auf MySQL)

Die Onlinekomponente wird über `sql/schema.sql` neu aufgebaut. Greift Access direkt auf
MySQL zu (statt über die PHP-Schnittstellen), sind diese Namen geändert:

| bisher | neu |
|---|---|
| Tabelle `Anmeldebestätigung` | `Anmeldebestaetigung` |
| `PersFZ_Teilnahmebestätigung_Datum` | `PersFZ_Teilnahmebestaetigung_Datum` |
| `AB_bestätigt`, `AB_bestätigt_Datum`, `AB_bestätigt_Zeit`, `AB_bestätigt_IP` | `AB_bestaetigt`, `AB_bestaetigt_Datum`, `AB_bestaetigt_Zeit`, `AB_bestaetigt_IP` |
| `Anmeldung.Adr_Straße` | `Adr_Strasse` |

Entfallen sind die ungenutzten Tabellen `Adressen`, `Bildinformationen` und
`Fahrgemeinschaften`. Neu ist `Zugang_Nonce` für den Wiederholungsschutz. Die
XML-Elementnamen der Schnittstellen (z. B. `<Adr_Straße>`) sind unverändert.
