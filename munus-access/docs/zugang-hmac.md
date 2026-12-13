# Signierte Aufrufe der Onlinekomponente (HMAC-SHA256)

Die Access-Datenbank ruft Skripte der Onlinekomponente (`web-online/`) auf, um Daten
abzugleichen. Beispiele: `freizeiten_insert.php`, `anmeldung_select.php`,
`dokumentenspeicher_insert.php`.

Diese Aufrufe sind durch eine Signatur geschützt. Sie ersetzt das frühere Verfahren mit
dem Parameter `ZC=...`. Dort war ein Code einen ganzen Tag lang gültig, beliebig oft
wiederholbar und nicht an Skript und Daten gebunden.

## Prinzip

**Gemeinsamer Schlüssel**
- Server und Access-Datenbank kennen einen gemeinsamen geheimen Schlüssel.
- **Der Schlüssel wird nie übertragen.**

**Was jeder Aufruf mitbringt**
- die aktuelle Uhrzeit
- einen Einmalwert (Nonce)
- eine Signatur. Sie wird mit HMAC-SHA256 aus dem Schlüssel und den Daten des Aufrufs
  berechnet. Abgedeckt sind auch **alle gesendeten Formulardaten und Dateien**.

**Was der Server prüft, in dieser Reihenfolge**
1. Die Verbindung läuft über HTTPS.
2. Ein gültiger Schlüssel ist eingerichtet (mindestens 32 Zeichen, kein Platzhalter).
3. Die Zeit weicht höchstens 5 Minuten von der Serverzeit ab.
4. Die Signatur stimmt. Der Vergleich erfolgt zeitkonstant.
5. Die Nonce wurde noch nie verwendet (Tabelle `Zugang_Nonce`).

**Was das bringt**
- Ein mitgeschnittener Aufruf lässt sich nicht wiederholen.
- Er lässt sich weder verändern noch auf ein anderes Skript übertragen.
- Nach 5 Minuten ist er ohnehin ungültig.

**Abgelehnte Aufrufe**
- Sie erhalten HTTP 403 und die bisherige Fehlerantwort, z. B. `<Rueckmeldung>-1</Rueckmeldung>`.
- Den genauen Grund schreibt der Server nur in das Fehlerlog des Webservers.

## Schlüssel

Es gibt **einen** Schlüssel für alle Schnittstellen. Er steht in
`web-online/config/verbandinfo.php` (Vorlage: `verbandinfo_muster.php`):

| Variable | Bedeutung |
|---|---|
| `$VER_HMAC_Schluessel` | Schlüssel für alle signierten Aufrufe |
| `$VER_HMAC_nur_HTTPS` | `true` = nur HTTPS (Standard); `false` nur für lokale Tests |

Ein zweiter Schlüssel brächte keinen Sicherheitsgewinn: Beide lägen in derselben Tabelle
der Access-Datenbank. Ein 256-Bit-Schlüssel ist mit HMAC-SHA256 praktisch nicht zu
erraten.

Schlüssel erzeugen (64 Hex-Zeichen = 256 Bit):

```bash
php -r "echo bin2hex(random_bytes(32)), PHP_EOL;"
```

Verwendet wird die Zeichenkette selbst, also die 64 Zeichen, nicht ihr dekodierter Wert.

Pflege des Schlüssels:
- In der Access-Datenbank muss derselbe Schlüssel hinterlegt sein: **Datenbankmenü,
  Reiter Verband, Feld „HMAC-Schlüssel“**, dann *Übernehmen*. Das Feld zeigt den Wert nur
  als `****`.
- Lege ihn nicht im Klartext in Abfragen oder im Code ab.
- Gib ihn nicht mit der Datenbank weiter.
- Wird der Schlüssel bekannt, erzeuge einen neuen und trage ihn auf beiden Seiten ein.

## Übertragung

Bevorzugt als HTTP-Header:

| Header | Inhalt |
|---|---|
| `X-Munus-Zeit` | Unix-Zeit in Sekunden (UTC) |
| `X-Munus-Nonce` | 16 bis 64 Zeichen aus `A-Z a-z 0-9 -`, bei jedem Aufruf neu |
| `X-Munus-Signatur` | HMAC-SHA256 als Hex (64 Zeichen) |

Alternativ können die Werte als letzte URL-Parameter übergeben werden: `munus_zeit`,
`munus_nonce`, `munus_signatur`. Das ist für Aufrufe gedacht, bei denen sich keine Header
setzen lassen.

## Signierter Text

Der signierte Text besteht aus sechs Zeilen, getrennt durch einen Zeilenvorschub (`\n`,
nicht `\r\n`):

1. HTTP-Methode in Großbuchstaben (`GET` oder `POST`)
2. Dateiname des Skripts, ohne Pfad
3. URL-Parameter ohne `?`, genau so, wie sie gesendet werden (URL-kodiert, gleiche
   Reihenfolge), ohne die `munus_*`-Parameter. Leer, wenn es keine gibt.
4. Zeit (wie im Header)
5. Nonce (wie im Header)
6. **Inhalts-Hash**: SHA-256 der gesendeten Daten als Hex, siehe unten

Die Signatur ist `HMAC-SHA256(Schlüssel, Text)` als Hex in Kleinbuchstaben. Text und
Schlüssel werden dabei als UTF-8 verarbeitet.

### Inhalts-Hash

| Art des Aufrufs | Hash über |
|---|---|
| GET ohne Daten | einen leeren Text, also `e3b0c442…b855` |
| POST mit `application/x-www-form-urlencoded` | den Request-Body, genau so, wie er gesendet wird |
| POST mit `multipart/form-data` (Datei-Upload) | einen **Kontrolltext** (siehe unten) |

**Kontrolltext bei Datei-Uploads:** Bei multipart-Aufrufen kann PHP den Rohinhalt nicht
lesen. Signiert wird deshalb ein Text, der so aufgebaut ist:

```
name=wert\n        je Formularfeld, in Sende-Reihenfolge, Werte unkodiert (UTF-8)
datei:name=HASH\n  je Datei: Feldname und SHA-256 des Dateiinhalts
```

Feldnamen dürfen nur `A-Z a-z 0-9 _` enthalten, weil PHP andere Zeichen im Namen
verändert. Jeder Feldname darf nur einmal vorkommen.

### Testvektoren

Für alle drei Vektoren gilt:
- Schlüssel `0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef`
- Zeit `1700000000`
- Nonce `0123456789abcdef0123456789abcdef`

**GET**: `importiert.php?ID=42`

```
GET
importiert.php
ID=42
1700000000
0123456789abcdef0123456789abcdef
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
```

Signatur: `93159ec77a184ed7ea40c441328b2f72fd64b1e549db0c92daff82d5158ad1b6`

**POST**: an `freizeiten_insert.php` mit dem Body
`FZ_ID=1001&FZ_Titel=Sommerfreizeit%20am%20See`
- Body-Hash: `f389608553c5759e5bddf03de0c90b4473ae94c3f4ef5753ebf0470d67015c0a`
- Signatur: `8bbec7b2e4a3c9670b662d088cd219c81da6daf4c36049db1741e867b3da2c1b`

**Upload**: an `dokumentenspeicher_insert.php` mit den Feldern `DS_ID=11`,
`DS_Dateiendung=pdf` und der Datei `uploadfile` (Inhalt `%PDF-1.4 Test`)
- Datei-Hash: `1d937a3cfe2bf4242a153c8c10e382b519200e5c24b568c405ebc7c81c8cc3b6`
- Kontrolltext:
  `DS_ID=11\nDS_Dateiendung=pdf\ndatei:uploadfile=1d937a3c…c3b6\n`
- Hash des Kontrolltextes:
  `004f8fbf59dcd8d54aadbb9379660c6d0a034f7dfc1536f877cf7159ab1252df`
- Signatur: `e7bd71905ec82f2606430a167efaa8dc52fca1e3def892a33b196212e98e1d5b`

## Umsetzung in Access (VBA)

Das Modul [`MunusZugang.bas`](MunusZugang.bas) gehört zur Munus-Datenbank
(`access-export/module/MunusZugang.bas`). Es nutzt die Kryptografie von Windows
(`bcrypt.dll`) und benötigt kein .NET.

### In der Munus-Datenbank

Der Schlüssel steht in den Datenbankeinstellungen auf dem SQL Server (Spalte
`DE_HMAC_Schluessel`). Eingetragen wird er im Datenbankmenü wie alle anderen Einstellungen.
Beim Start lädt die Datenbank ihn als `TempVar` `DE_HMAC_Schluessel`; nach dem Speichern im
Datenbankmenü gilt ein neuer Wert sofort.

```vba
' Selbsttest (Direktfenster) - muss True liefern
? Munus_Selbsttest()

' POST mit Formulardaten wie bisher als "name=wert&..." - die Werte werden kodiert
xmlDoc.loadXML Munus_Senden(TempVars("DE_Online_URL").Value & "freizeiten_insert.php?", strParameter)

' GET, z.B. Rueckmeldungen der Gemeindemitarbeiter
strText = Munus_Holen(TempVars("DE_Online_URL").Value & "persgmdimportiert.php", "ID=" & id)

' Datei-Upload
xmlDoc.loadXML Munus_Datei_Senden(TempVars("DE_Online_URL").Value & "dokumentenspeicher_insert.php", _
               Array("DS_ID", 11, "DS_Dateiendung", "pdf"), "uploadfile", "C:\Pfad\Flyer.pdf")
```

Verhalten der Funktionen:
- **Rückgabe:** Sie geben die Antwort des Servers immer zurück, auch wenn er den Zugang
  ablehnt (`<Rueckmeldung>-1</Rueckmeldung>`). Die bisherige Auswertung in den Modulen
  bleibt so unverändert.
- **Server nicht erreichbar** (Adresse unbekannt, keine Verbindung, Zeitüberschreitung,
  HTTPS-Problem): Es erscheint eine Meldung mit Adresse und Ursache statt eines
  VBA-Laufzeitfehlers; die Rückgabe ist leer.
- **Fehlender Schlüssel:** Es erscheint eine Meldung mit Verweis auf das Datenbankmenü,
  und die Rückgabe ist leer. Die Module prüfen das vorher mit `Munus_Schluessel_vorhanden()`.
- **Formulardaten:** `Munus_Senden` kodiert die Werte als UTF-8. Bereits kodierte
  `%XX`-Folgen bleiben unverändert. Ein `&` innerhalb eines Wertes muss weiterhin vorher
  kodiert werden, z. B. mit `Munus_UrlWert`.
- **Alte Parameter:** `ZC=` bzw. `ZC2=` in gespeicherten Adressen werden ignoriert.

### Allgemein (Schlüssel wird übergeben)

Für eigene Werkzeuge außerhalb der Munus-Datenbank:

```vba
antwort = Munus_Abruf(basis, "persgmdimportiert.php", "ID=" & id, schluessel)
antwort = Munus_Post(basis, "freizeiten_insert.php", "FZ_ID=" & Munus_UrlWert(id), schluessel)
antwort = Munus_Upload(basis, "dokumentenspeicher_insert.php", Array("DS_ID", 11), "uploadfile", pfad, schluessel)
```

Diese Funktionen lösen bei HTTP 403 einen Fehler aus.

**Wichtig:**
- Die Uhr des Access-Rechners muss stimmen (Abweichung unter 5 Minuten). Das Modul
  verwendet UTC.
- Das Modul ist nach dieser Spezifikation geschrieben, wurde aber **nicht in Access
  getestet**. Die Serverseite ist mit einem unabhängigen Test-Client geprüft, ebenso ein
  1:1-Nachbau von `Munus_Senden`, `Munus_Holen` und der Kodierung.
- Vor dem Einsatz `Munus_Selbsttest` ausführen und einen Testaufruf gegen einen
  Testserver machen.

## Nicht betroffen

Folgende Links für Teilnehmer und Mitarbeiter haben eigene, pro Datensatz vergebene
Codes und nutzen keine Signatur:
- `persfzbest.php`: Code in Bestätigungsmails
- `persgmdrueckmeldung.php`: Code im Rückmeldelink
- `tnlistenanforderung.php`: Code für Teilnehmerlisten
- `newsletterabobestaetigen.php`: Bestätigungscode, wird online erzeugt

Wie sicher diese Links sind, hängt davon ab, wie zufällig die Codes in der
Access-Datenbank erzeugt werden. Empfohlen sind mindestens 16 zufällige Zeichen.
