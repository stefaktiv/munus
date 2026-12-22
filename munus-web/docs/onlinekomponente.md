# Onlinekomponente

Die Onlinekomponente ist der Teil von Munus, der im Internet liegt: Anmeldeformular,
Freizeitliste für die App „Munus Freizeitanmeldung“, Newsletterabos. Sie enthält
Personendaten nur bis zur Abholung durch die Verwaltung. Die Verbindung baut immer die
Verwaltung auf; die Onlinekomponente ruft nie die Verwaltung an.

Die Onlinekomponente von munus-web baut auf der von munus-access (Munus 1) auf, ist aber nicht
mit ihr austauschbar: Jede Fassung braucht ihre eigene Onlinekomponente.

## Stand und Stufen

| Stufe | Inhalt | Stand |
|---|---|---|
| A1 | Grundlagen: Verbindung, Signatur, Verbindungstest, Protokoll, Kataloge, Verbandsliste | fertig |
| A2 | Hochladen: Freizeit mit Optionen, Gruppen, weiteren Veranstaltern und Dokumenten | fertig |
| A3 | Abholen der Anmeldungen, Eingangskorb und Übernahme | fertig |
| A4 | Bestätigungslink in den Mails zur Anmeldung | fertig |
| A5 | weitere Rückmeldungen: Liste 74, Newsletter, Rückmeldungen der Gemeindemitarbeiter | fertig |
| B | Neubau der Onlinekomponente in Laravel mit Ende-zu-Ende-Verschlüsselung | später |

Die PHP-Onlinekomponente liegt in `onlinekomponente/`:

- `onlinekomponente/web/` – die Seiten (Dokumentstamm der Subdomain)
- `onlinekomponente/sql/schema.sql` – Tabellen der Onlinekomponente
- `onlinekomponente/einrichtung/konfiguration.php` – schreibt `config/DBConnect.inc.php` und
  `config/verbandinfo.php` aus Umgebungsvariablen (Musterwerte, kein SMTP)
- `onlinekomponente/einrichtung/datenbank.php` – legt die Tabellen an (`neu`: neu anlegen)

Neu gegenüber Munus 1: `verbindungstest.php` (signierter Aufruf, ändert nichts) und der
abgeschaltete Mailversand, wenn kein SMTP-Server eingetragen ist.

## Verbindung einrichten

In der `.env` der Verwaltung:

| Eintrag | Bedeutung |
|---|---|
| `MUNUS_ONLINE_ADRESSE` | Adresse der Onlinekomponente, z. B. `https://anmeldung.example.org` |
| `MUNUS_ONLINE_SCHLUESSEL` | gemeinsamer Schlüssel (`$VER_HMAC_Schluessel` der Onlinekomponente, mindestens 32 Zeichen) |
| `MUNUS_ONLINE_NUR_HTTPS` | Vorgabe `true`; `false` nur für lokale Tests |
| `MUNUS_ONLINE_ZUGANG_BENUTZER`, `MUNUS_ONLINE_ZUGANG_KENNWORT` | nur, wenn die Onlinekomponente zusätzlich per Kennwort (Basic Auth) geschützt ist, z. B. in der Musterumgebung |
| `MUNUS_ONLINE_ZEITLIMIT` | Sekunden je Aufruf, Vorgabe 30 |

Danach unter **Verwaltung → Onlinekomponente** den Verbindungstest starten. Er zeigt die
Uhrzeit des Servers und die Abweichung; Aufrufe sind nur 300 Sekunden gültig, die Uhren
müssen also ungefähr stimmen. Das Recht dafür ist „Onlinekomponente verwalten“.

Zeigt die Seite **„Nicht eingerichtet“**, ist `MUNUS_ONLINE_ADRESSE` leer oder
`MUNUS_ONLINE_SCHLUESSEL` kürzer als 32 Zeichen. Häufigste Ursache: Die `.env` wurde nach
`php artisan config:cache` geändert. Dann liest Munus noch die alten Werte; nach jeder Änderung
der `.env` also erneut `php artisan config:cache` ausführen (ohne Kommandozeile:
`bootstrap/cache/config.php` löschen).

Die Meldung zur Verbandsliste („Diese Onlinekomponente führt keine Verbandsliste“) ist kein
Fehler der Verbindung: Nur die zentrale Onlinekomponente mit
`$VER_Verbandsliste_zentral = true` in `config/verbandinfo.php` nimmt die Verbandsliste an.

## Signatur der Aufrufe

Jeder Aufruf trägt die Kopfzeilen `X-Munus-Zeit`, `X-Munus-Nonce` und `X-Munus-Signatur`
(HMAC-SHA-256 mit dem gemeinsamen Schlüssel). Signiert wird ein Text aus sechs Zeilen:

1. Methode (`GET`, `POST`)
2. Skriptname (z. B. `/freizeiten_insert.php`)
3. Parameter der Adresse ohne `munus_*`, sortiert
4. Zeit (Unix-Sekunden)
5. Nonce (einmalig)
6. SHA-256 des Inhalts; bei Datei-Uploads des Kontrolltexts
   (`name=wert` je Feld, dann `datei:name=sha256` je Datei, jeweils mit Zeilenumbruch)

Die Testvektoren aus Munus 1 (`docs/zugang-hmac.md` in munus-entwicklung) prüft
`tests/Feature/OnlinekomponenteTest.php`. Wahrheitswerte werden als `-1` bzw. `0` gesendet,
weil die Onlinekomponente teils auf `-1` prüft.

## Ablauf beim Hochladen einer Freizeit

Bei der Freizeit im Abschnitt „Onlineanmeldung“ einstellen, dann **Online stellen** bzw.
**Online aktualisieren**. Munus speichert zuerst, prüft die Angaben und überträgt dann:

1. Bisherige Angaben aus der Verwaltung entfernen: Optionen, Auswahlmöglichkeiten und Gruppen
   (nur importierte), Dokumente, weitere Veranstalter. Online erfasste Anmeldungen bleiben.
2. Optionen mit ihren Auswahlmöglichkeiten (nur „Im Anmeldeformular“ und nicht „Nicht online
   anbieten“).
3. Gruppen, wenn das Feld „Gruppe“ eingeschaltet ist.
4. Weitere Veranstalter.
5. Dokumente (Titelbild, weitere Bilder, Flyer) als Datei-Upload.
6. Zuletzt die Freizeit selbst.

Jeder Abgleich steht im Protokoll auf der Seite Onlinekomponente. Schlägt ein Aufruf fehl,
nennt die Meldung den Schritt (z. B. „Katalogwerte hochladen: …“).

Die Katalogwerte gehen in einem einzigen Aufruf an `katalogwerte_liste_insert.php` (Liste als
JSON, ersetzt alle Werte in einer Transaktion). Kennt eine ältere Onlinekomponente diese
Schnittstelle noch nicht, lädt Munus die Werte wie früher einzeln hoch. Das sind mehrere
hundert Aufrufe; manche Webserver brechen dabei mit HTTP 504 ab. Abhilfe: die Dateien der
Onlinekomponente aktualisieren.

Prüfungen vor dem Hochladen: Beginn vorhanden; mindestens eine Anmeldeart (Teilnehmer,
Gruppenleiter oder Mitarbeitercode); Gruppenanmeldung nur mit Feld „Gruppe“ und mindestens
einer Gruppe; Mitarbeitercode 4 bis 16 Zeichen A–Z und Ziffern; jede Option mit mindestens
zwei Auswahlmöglichkeiten.

### Feldzuordnung (Auszug)

| Munus 2 | Onlinekomponente |
|---|---|
| `freizeiten.titel_geschlecht` (Artikel der/die/das) | `FZ_Titel_Geschlecht` |
| `online_einzelanmeldung`, `online_gruppenanmeldung` | `FZ_online_Einzelanmeldung`, `FZ_online_Gruppenanmeldung` |
| `online_optionsfeld_1–3` (leer = aus) | `FZ_online_Optionsfeld_1–3_Beschr` und Schalter `FZ_online_Optionsfeld_1–3` |
| `online_hinweis_1–6` | `FZ_online_Zusatztext_1–6` |
| `online_mitarbeitercode` | `FZ_online_MA_Code` |
| `land` (Katalog 10) | `FZ_Land` als Klartext |
| `freizeitoptionen.oberste_auswahl_standard` | Parameter `oas` von `freizeitoptionen_insert.php` |
| `ressourcen.zugangscode` | `Res_Zugangscode` (Gruppen) |
| `freizeitdokumente.zweck` 310/311/320 | `DS_Verwendungszweck` |

Die vollständige Zuordnung steht in `App\Online\Hochladen::freizeitfelder()`. Die Tabelle
`Datenbankeinstellungen` wird nicht hochgeladen; die Angaben zum Verband stehen in
`config/verbandinfo.php` der Onlinekomponente.

## Anmeldungen abholen und übernehmen (A3)

Unter **Freizeiten → Onlineanmeldungen** (Recht „Onlineanmeldungen übernehmen“) holt
**Anmeldungen abholen** alle neuen Anmeldungen in den Eingangskorb (Tabelle
`onlineanmeldungen`, in Munus 1 die Tabelle XML):

1. `anmeldung_select.php` liefert höchstens 15 Anmeldungen mit ihren Optionen und den Angaben
   zur Gruppe (Res_ID der Verwaltung, Zugangscode). IP-Adresse und Browser gibt sie nicht weiter.
2. Jede Anmeldung wird gespeichert und danach mit `anmeldung_delete.php` online **gelöscht**
   (in Munus 1 nur als importiert markiert). Eine schon abgeholte Anmeldung (gleiche Nummer und
   gleicher Zufallscode) wird nicht doppelt angelegt.
3. Das wiederholt sich, bis weniger als 15 kommen. Im selben Schritt werden die Rückmeldungen zu
   den Bestätigungslinks abgeholt (siehe A4).

Die Religion steht im Eingangskorb verschlüsselt. Ein Eintrag bleibt nur, bis er übernommen
oder verworfen ist; er hat kein Änderungsprotokoll, damit keine Personendaten zurückbleiben.

**Automatisch abholen:** Unter **Verwaltung → Einstellungen → Onlinekomponente** steht der
Abstand (aus, alle 15 oder 30 Minuten, jede Stunde; vorgegeben 30 Minuten). Mit Cronjob holt
der Zeitplan ab (`php artisan munus:abholen`, alle fünf Minuten aufgerufen, holt nur nach Ablauf
des Abstands; `--immer` holt sofort). Ohne Cronjob holt Munus nach der Antwort auf einen
Seitenaufruf eines angemeldeten Benutzers ab, sobald der Abstand erreicht ist. Angeforderte
Teilnehmerlisten gehen dabei im Namen dieses Benutzers hinaus (nur mit dem Recht
„Onlineanmeldungen übernehmen“); beim Abholen über den Zeitplan bleiben sie für das Abholen von
Hand liegen. Die Seite „Onlineanmeldungen“ zeigt, wann zuletzt abgeholt wurde (automatisch oder
von Hand) und ob der letzte Versuch fehlschlug. Automatische Läufe ohne Ergebnis schreiben nur
den Zeitpunkt im Protokoll fort. **Anmeldungen abholen** holt weiterhin jederzeit sofort ab.

**Vergangene Freizeiten entfernen:** Unter **Verwaltung → Einstellungen → Onlinekomponente**
steht auch, wie lange nach ihrem Ende eine Freizeit online bleibt (nie automatisch entfernen,
7, 14, 30 oder 90 Tage; vorgegeben 14 Tage). Einmal am Tag nimmt Munus fällige Freizeiten aus
der Onlinekomponente: mit Cronjob über den Zeitplan (`php artisan munus:online-aufraeumen`,
`--nur-pruefen` zeigt nur an), sonst beim ersten Seitenaufruf des Tages. Von Hand geht das
weiterhin an der Freizeit mit **Online entfernen**.

**Vorschlag zur Person** wie in Munus 1 (`Prod_Insert_Anmeldung_IDs_ergänzen`): genau eine
Person mit gleichem Nachnamen, Vornamen, Geburtsdatum und Geschlecht → „Person vorhanden“;
mehrere → „mehrere Treffer“; sonst „ähnliche Personen“ (gleiches Geburtsdatum und gleicher Vor-
oder Nachname, oder gleicher Name) oder „neue Person“.

**Prüfen und übernehmen** öffnet je Anmeldung eine eigene Seite (wie das Importmenü von
Munus 1): oben die Angaben der Anmeldung, die sich vor der Übernahme korrigieren lassen (die
Prüfung läuft dann neu), daneben Freizeit, Rolle, Optionen und der Hinweis des Anmelders,
darunter die Prüfschritte mit ihrem Ergebnis:

| Zeichen | Bedeutung |
|---|---|
| ✓ | gleicher Eintrag gefunden und zugeordnet, oder bei der Person schon gespeichert |
| + | nichts Gleiches oder Ähnliches gefunden: wird neu angelegt |
| ? | Entscheidung nötig: mehrere gleiche oder nur ähnliche Treffer; übernehmen oder neu anlegen |

- Schritte ohne Angabe erscheinen nicht.
- **Person:** genau eine gleiche Person ohne ähnliche → zugeordnet; keine → neu; sonst Auswahl
  (mit Verweis auf die Person).
- **Adresse, E-Mail-Adresse, Telefon, Handy:** zuerst die gleichen Einträge (Straßennamen mit
  „str.“ oder „pl.“ werden ausgeschrieben), dann wie in Munus 1 die Alternativsuche: bei
  Adressen gleiche Straße im selben Ort mit anderer Hausnummer, Straße und Ort vertauscht,
  gleiche Straße und Nummer mit anderer PLZ oder anderem Ort, andere Schreibweise der Straße
  (Wortstamm ohne „straße“, „weg“ usw.); bei E-Mail-Adressen und Rufnummern Einträge, die die
  Angabe enthalten. Jeder Treffer nennt, bei wem er gespeichert ist.
- **Umzug:** Hat eine vorhandene Person andere aktuelle Adressen, kennzeichnet „Umzug“
  (vorausgewählt) sie als nicht mehr aktuell; ausgeschaltet bleiben sie zusätzlich aktuell.
- **Hindernisse** verhindern die Übernahme: Freizeit unbekannt, Freizeitsperre, schon
  angemeldet. Die Anmeldung lässt sich dann nur verwerfen.
- **Warnungen** sind zu bestätigen: Alter passt nicht, Geburtsdatum fehlt, Führungszeugnis mit
  relevantem Eintrag (nur für Benutzer, die Führungszeugnisse sehen).
- **Hinweise:** Warteliste, Führungszeugnis nötig, Gruppe wird zugeordnet oder angelegt,
  Auswahlmöglichkeiten, die es nicht mehr gibt.

Bei der Übernahme:

- Bei einer vorhandenen Person werden nur fehlende Angaben ergänzt (Geburtsdatum, Geschlecht,
  Religion). Zugeordnete Kontaktdaten erhalten die Quelle „Onlineanmeldung“.
- Freie Plätze je Geschlecht entscheiden über die Warteliste; der Frühbucherrabatt kommt wie bei
  jeder Anmeldung ins Teilnehmerkonto.
- Hinweis, Optionsfelder und Geschwisterrabatt kommen in den Hinweis der Anmeldung, die Quelle
  wird „Onlineanmeldung (…)“. Gewählte Auswahlmöglichkeiten werden zugeordnet, soweit es sie
  noch gibt.
- Gruppen: Munus sucht die Gruppe über die Nummer der Verwaltung, sonst über den Zugangscode,
  und legt sie sonst an. Beim Gruppenleiter wird er als Leiter eingetragen und die online
  angelegte Gruppe mit `ressourcen_update.php` der Gruppe in Munus zugeordnet; beim nächsten
  Hochladen der Freizeit ersetzt die Gruppe aus Munus sie.
- Auf Wunsch (vorausgewählt, wenn eine E-Mail-Adresse angegeben ist) geht gleich die passende
  Bestätigung per Mail hinaus (Anmeldebestätigung, Warteliste, Mitarbeiter usw.) mit Vermerk.
- Danach fasst eine Meldung zusammen, was geschehen ist (Person neu oder zugeordnet, Kontaktdaten,
  Warteliste, Mail), mit Verweisen auf Freizeit und Person. **Übernehmen und nächste** öffnet
  gleich die nächste Anmeldung.

**Eindeutige übernehmen** übernimmt in einem Schritt alle Anmeldungen, bei denen jeder
Prüfschritt ohne Entscheidung durchläuft und weder Hindernis noch Warnung besteht.
**Verwerfen** löscht eine Anmeldung (z. B. Test oder doppelt). Liegen Anmeldungen im
Eingangskorb, weist die Übersicht darauf hin.

## Bestätigungslink (A4)

Steht im Mailtext eines Schreibens (Verwaltung → Brieftexte) `{Empfangsbestätigung}` (ein
ganzer Satz mit Link) oder `{Bestätigungslink}` (nur die Adresse), legt Munus beim Versand je
Anmeldung einen Zufallscode an und meldet ihn mit `anmeldebestaetigung_insert.php`. Der Link
führt auf `persfzbest.php`; der Klick wird dort mit Datum und Uhrzeit vermerkt (keine
IP-Adresse). **Anmeldungen abholen** holt die Klicks mit `anmeldebestaetigung_select.php`,
trägt sie an der Anmeldung als „Empfang per Link bestätigt am“ ein und löscht sie online mit
`anmeldebestaetigung_delete.php`. Ohne eingerichtete Onlinekomponente entfallen beide
Platzhalter samt ihrer Zeile.

Entfallen sind `anmeldung_update.php`, `anmeldung_res_select.php`, `anmeldung_res_update.php`
und `anmeldebestaetigung_update.php`.

## Abmeldung vom Newsletter mit einem Klick

Jeder Newsletter enthält am Ende einen Abmeldelink und die Kopfzeilen `List-Unsubscribe` und
`List-Unsubscribe-Post: List-Unsubscribe=One-Click` (RFC 8058). Große Mailanbieter zeigen dann
eine eigene Schaltfläche zum Abmelden und verlangen das bei Massenmails.

Der Link führt auf `newsletterabmeldung.php?ea=<Adresse>&s=<Signatur>`. Die Signatur bildet Munus
je E-Mail-Adresse mit dem gemeinsamen Schlüssel (`MUNUS_ONLINE_SCHLUESSEL` bzw.
`$VER_HMAC_Schluessel`); sie läuft nicht ab. Der Aufruf des Links zeigt nur die Schaltfläche
„Abmelden“ und ändert nichts, denn Virenscanner und Vorschauen rufen Links in Mails von selbst
auf. Erst die Schaltfläche oder der Mailanbieter (POST) trägt die Sperre ein, ohne weitere Eingabe
und ohne Bestätigungsmail. Gespeichert werden Adresse, Datum und Uhrzeit, keine IP-Adresse.
**Anmeldungen abholen** übernimmt die Sperre wie eine Sperre aus dem Formular
`newslettersperre.php`, das für Abmeldungen ohne Mail bleibt.

Damit die Mailanbieter die Schaltfläche anzeigen, muss der Mailserver die Newsletter mit DKIM
signieren (bei den meisten Anbietern von Webspace und Mailpostfächern voreingestellt).

## Auf einem Webspace einrichten

Die Onlinekomponente braucht PHP ab 8.1, eine MySQL- oder MariaDB-Datenbank und https. Am
besten bekommt sie eine eigene Subdomain, z. B. `anmeldung.example.org`.

1. Datenbank anlegen und `onlinekomponente/sql/schema.sql` einspielen.
2. Den Inhalt von `onlinekomponente/web/` in den Dokumentstamm der Subdomain laden.
3. In `config/` aus `DBConnect.inc_muster.php` und `verbandinfo_muster.php` die Dateien
   `DBConnect.inc.php` und `verbandinfo.php` erstellen und ausfüllen: Datenbank, Name und
   Anschrift des Verbands, SMTP-Server für die Bestätigungsmails und zwei lange
   Zufallsschlüssel (`$VER_HMAC_Schluessel`, `$VER_SHA_Salt`), z. B. mit
   `php -r 'echo bin2hex(random_bytes(32));'`.
4. In Munus `MUNUS_ONLINE_ADRESSE` und `MUNUS_ONLINE_SCHLUESSEL` (derselbe Wert wie
   `$VER_HMAC_Schluessel`) eintragen und unter **Verwaltung → Onlinekomponente** den
   Verbindungstest starten.

Die Ordner `config/` und `lib/` sind mit `.htaccess` gesperrt; auf Servern ohne Apache diese
Sperre im Webserver nachbilden.

**Aktualisieren:** Die neuen Dateien aus `onlinekomponente/web/` über die alten laden.
`config/DBConnect.inc.php` und `config/verbandinfo.php` sind nicht im Paket (nur die
`*_muster.php`) und bleiben deshalb erhalten. Beim Hochladen nie „Dateien löschen, die nicht im
Paket sind“ (Abgleich, Spiegeln) verwenden, sonst gehen sie verloren.

## Lokal ausprobieren

```bash
mysql -e "CREATE DATABASE munus_online"
export ONLINE_DB_HOST=127.0.0.1 ONLINE_DB_NAME=munus_online ONLINE_DB_BENUTZER=munus ONLINE_DB_KENNWORT=munus
export ONLINE_ADRESSE=http://127.0.0.1:8090 ONLINE_NUR_HTTPS=nein
export ONLINE_HMAC_SCHLUESSEL=$(php -r 'echo bin2hex(random_bytes(32));') ONLINE_SHA_SALT=$(php -r 'echo bin2hex(random_bytes(32));')
php onlinekomponente/einrichtung/konfiguration.php onlinekomponente/web
php onlinekomponente/einrichtung/datenbank.php onlinekomponente/web
php -S 127.0.0.1:8090 -t onlinekomponente/web
```

In der `.env` der Verwaltung dann `MUNUS_ONLINE_ADRESSE=http://127.0.0.1:8090`,
`MUNUS_ONLINE_SCHLUESSEL` mit demselben Schlüssel und `MUNUS_ONLINE_NUR_HTTPS=false`.
Der Test `OnlinekomponenteTest` läuft gegen diese Onlinekomponente, wenn
`ONLINE_TEST_ADRESSE` und `ONLINE_TEST_SCHLUESSEL` gesetzt sind; in GitHub Actions geschieht
das bei jeder Prüfung. Mit `ONLINE_TEST_DATENBANK` (Name der Datenbank der
Onlinekomponente, gleicher Datenbankbenutzer wie die Tests) prüft er auch Abholen, Übernahme
und Bestätigungslink.
