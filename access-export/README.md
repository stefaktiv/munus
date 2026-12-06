# Access-Frontend als Text

Dieser Ordner enthält die Access-Datenbank (Frontend) als Textdateien, damit
Änderungen nachvollziehbar sind. Die `.accdb` selbst gehört nie ins Repository.

| Ordner/Datei | Inhalt |
|---|---|
| `module/` | Standard- und Klassenmodule (`*.bas`) |
| `formulare/` | Formulare mit ihrem Code (`*.form.txt`) |
| `berichte/` | Berichte mit ihrem Code (`*.report.txt`) |
| `makros/` | Makros (`*.macro.txt`) |
| `abfragen/` | SQL der gespeicherten Abfragen (`*.sql`); Pass-Through-Abfragen ohne Verbindungszeichenfolge |
| `tabellen.txt` | lokale Tabellen des Frontends, nur die Struktur |
| `export-protokoll.txt` | Übersicht des letzten Exports |

Die Daten und die Geschäftslogik liegen auf dem SQL Server, in den Datenbanken `[Munus]`
und `[Zentraldateien]`. Deren Skripte, Grund- und Beispieldaten stehen in
[`../sql-server/`](../sql-server/). Nach dem Aufbau meldet man sich als „Admin Munus“ mit
dem Kennwort `munus` an und ändert es danach.

## Neu exportieren

1. In der Access-Datenbank das Modul [`../docs/MunusExport.bas`](../docs/MunusExport.bas)
   importieren.
2. Im Direktfenster `Munus_Export_Alles` ausführen.

Das Makro schreibt neben die Datenbank einen Ordner `access-export`:
- ohne Datensätze
- ohne Verbindungszeichenfolgen

**Vor dem Einchecken prüfen lassen:** Code kann Zugangsdaten oder persönliche Angaben
enthalten. Nicht entfernt werden außerdem:
- **Druckerangaben:** Die Druckernamen stecken in den Blöcken `PrtDevNames`
  bzw. `PrtDevMode`.
- **Persönliche Angaben** in Beschriftungen und Berichten, z. B. Absenderdaten.

## Einlesen in Access

Für die Umstellung einer vorhandenen Access-Datenbank auf Munus gibt es eine Checkliste mit
Importmodul: [`../docs/access-inbetriebnahme.md`](../docs/access-inbetriebnahme.md).
Achtung: Der ZIP-Download von GitHub liefert die Dateien in UTF-8. Zum Einlesen einen
`git clone` oder das Importpaket verwenden.

Einzelne Objekte lassen sich mit `LoadFromText` wieder einlesen, z. B. im Direktfenster:

```vba
Application.LoadFromText acForm, "Infotext", "C:\Munus\access-export\formulare\Infotext.form.txt"
Application.LoadFromText acModule, "Funktionen_Modul", "C:\Munus\access-export\module\Funktionen_Modul.bas"
```

## Kodierung

Access schreibt und liest die Dateien in diesen Kodierungen:

| Dateien | Kodierung |
|---|---|
| Formulare, Berichte, Makros | UTF-16 LE mit BOM |
| Module | Windows-1252 |

Git speichert sie intern als UTF-8 (siehe `.gitattributes`, `working-tree-encoding`).
Dadurch sind Änderungen in `git diff` und auf GitHub lesbar. Beim Auschecken entstehen
wieder die Originalkodierungen. Bitte die Dateien nicht mit einem Editor in eine andere
Kodierung umspeichern.

## Bereinigung dieses Stands

Gegenüber dem Original wurde Folgendes geändert:
- **Druckerangaben:**
  - `PrtDevNames` entfernt
  - In `PrtDevMode` ist der Gerätename geleert; Ausrichtung und Papierformat bleiben
    erhalten.
  - Access verwendet den Standarddrucker.
- **Bericht Rechnung:** Absenderblock und Bankverbindung sind durch Musterwerte ersetzt
  (Musterstraße, `info@example.org`, `DE00 …`).
- **Kontaktadressen:** in `Infotext` und im Testlink von `Infofenster Onlinelink` durch
  Musterwerte ersetzt.
- **Feste Anmeldewerte:** in `ptProd_Datenbankanmeldung` durch `BENUTZER` und `RECHNER`
  ersetzt.
- **Entwicklungspfade:** durch `C:\Munus\Entwicklung\` ersetzt.

## Signierte Aufrufe der Onlinekomponente

Alle Aufrufe der Onlinekomponente laufen über das Modul `module/MunusZugang.bas`
(HMAC-Signatur statt des früheren `ZC=`). Einrichtung:
1. `Munus_Selbsttest` im Direktfenster ausführen.
2. Im Datenbankmenü, Reiter Verband, das Feld „HMAC-Schlüssel“ ausfüllen (Wert von
   `$VER_HMAC_Schluessel` aus der Onlinekomponente) und übernehmen.

Details: [`../docs/access-anpassungen.md`](../docs/access-anpassungen.md), Abschnitt 1.

## Offene Punkte

- **Logos und Symbole** der Verbände (eingebettete Bilder in Menüs und Berichtsköpfen)
  vor einer Veröffentlichung durch eigene Munus-Grafiken ersetzen.
- **Offline-Nutzung:** eine Einstellung, bei der die Bereiche für Kirchen und Verbände
  ausgeblendet sind.
