# Datenübernahme aus munus-access (Munus 1)

Der Befehl `munus:uebernahme` liest die Datenskripte, die SQL Server Management Studio
erzeugt, und schreibt die Daten in die Munus-2-Datenbank. Die IDs bleiben erhalten.

## 1. Datenskripte in SSMS erzeugen

1. Rechtsklick auf die Datenbank → **Tasks → Skripts generieren …**
2. **Bestimmte Datenbankobjekte auswählen**, Tabellen ankreuzen (siehe unten). Es dürfen
   auch mehr sein; was Munus 2 noch nicht kennt, steht im Bericht unter „nicht verarbeitet“.
3. **Erweitert → Typen der zu skriptenden Daten: Nur Daten**.
4. Als Datei speichern: eine Datei oder eine Datei je Objekt, beides geht. Die Kodierung
   (Unicode/UTF-16 oder UTF-8) erkennt der Befehl selbst.
5. Für die Postleitzahlen dasselbe in der Datenbank `Zentraldateien` mit `PLZVorwahl`. Die
   Spalte `VER_ID` (Verband der Gemeinde) wird mit übernommen; sie dient der Freizeitstatistik
   nach Verband (Liste 82).

Übernommen werden derzeit: `Katalogwerte`, `Benutzer`, `PLZVorwahl`, `Verbände`,
`Gemeinden`, `Jugendringe`, `Organisationen`, `Personen`, `Adressen`, `Rufnummern`,
`Emailadressen`, `Konten`, `PersAdr`, `PersTel`, `PersEmail`, `PersKto`, `PersGmd`,
`PersGmd_Mitarbeiter`, `PersVER`, `PersJUR`, `GmdJUR`, `OrgVerknüpfung`, `PersPers`,
`Freizeiten`, `FZVER`, `PersFZ`, `Freizeitoptionen`, `Ressourcen`, `PersFZRes`,
`Führungszeugnisse`, `Qualifikationen`.

Die Skripte enthalten echte Daten: nur auf dem Server bzw. dem eigenen Rechner ablegen,
nie ins Repository, nie in die Testumgebung, nach der Übernahme löschen.

## 2. Übernahme

Zuerst prüfen, ohne etwas zu speichern:

```bash
php artisan munus:uebernahme /pfad/zu/den/skripten --nur-pruefen
```

Dann übernehmen. Weil die Benutzer aus Munus 1 die bisherigen ersetzen, wird ein Benutzer
für die Verwaltung angegeben; er bekommt die Rolle „Verwaltung“ und ein Startkennwort, das
der Befehl abfragt (gibt es die E-Mail-Adresse unter den übernommenen Benutzern nicht, wird
sie neu angelegt):

```bash
php artisan munus:uebernahme /pfad/zu/den/skripten --verwalter=name@example.org
```

## Was dabei passiert

- Gemeinden, Verbände, Jugendringe, Organisationen, Personen, Kontaktdaten, Zuordnungen,
  Verknüpfungen, Freizeiten mit allem, was dazugehört, Führungszeugnisse, Qualifikationen und
  das Protokoll werden vorher geleert, ebenso Benutzer und Postleitzahlen, wenn die Skripte
  sie enthalten. Die Übernahme lässt sich also beliebig wiederholen.
- Alles läuft in einer Transaktion: Bricht sie ab, bleibt die Datenbank unverändert.
- **Katalogwerte** werden ergänzt bzw. aktualisiert (Katalog und Wert). Wo Munus 1 einen
  Klartext statt einer Nummer gespeichert hat (Konfession, Bezirk, Ebene und Bezirk der
  Jugendringe, Land der Adresse), wird der passende Katalogwert gesucht, auch über das
  Kürzel („FEG“) oder den Teil nach dem Bindestrich. Unbekannte Klartexte werden als neuer
  Wert ergänzt und im Bericht genannt; bitte danach in der Katalogverwaltung prüfen.
- **Erwachsenenverband** einer Gemeinde: VER_ID oder Name bzw. Kürzel des Verbands.
- **Benutzer** bekommen ihre Rechte aus Munus 1 als Einzelrechte, aber kein Kennwort.
  Ohne gültige E-Mail-Adresse bleiben sie inaktiv. Die Startkennwörter vergibt die Verwaltung
  unter „Benutzer“.
- **Personen:** Religion und Krankheiten werden verschlüsselt, Status 300 wird zu
  „anonymisiert“. Ohne Nachname wird „(ohne Nachname)“ eingetragen.
- **Verknüpfungen:** Arbeitsbereich und Funktion im Verband (`PersVER`) und die Funktion
  beim Jugendring (`PersJUR`) stehen in Munus 1 als Klartext und werden den Katalogen 6, 7
  und 39 zugeordnet (wie oben). Wo Munus 1 „aktuell“ führt, wird daraus „nicht mehr
  aktuell“. Die alten Ja/Nein-Aufgabenfelder in `PersGmd` (Jugendarbeit, Musik …) entfallen
  ersatzlos, die Aufgaben kommen aus `PersGmd_Mitarbeiter`. Die Felder der Mitarbeiteraktualisierung
  (`PersGmd_Link_…`) werden nicht übernommen.
- **Beziehungen** (`PersPers`) sind Paare. Fehlt das Gegenstück, wird es mit der gedrehten
  Beziehung ergänzt; Beziehungen zu sich selbst, doppelte und solche ohne gültigen Wert aus
  Katalog 41 werden abgewiesen.
- **Freizeiten:** Das Land steht in Munus 1 als Klartext und wird Katalog 10 zugeordnet. Die
  Leitung bleibt ein Freitext. Ein unbekannter Veranstalter, Gruppenleiter oder eine
  unbekannte Gemeinde wird leer gelassen und im Bericht genannt.
- **Anmeldungen** (`PersFZ`): Die Ja/Nein-Felder Freizeitleiter, Kassierer, Materialwart und
  Küche werden zu Aufgaben (Katalog 49, Werte 10 bis 40), Anmeldedatum und -zeit zu einem Feld.
  Ist eine Person bei einer Freizeit doppelt angemeldet, wird die zweite Anmeldung abgewiesen.
- **Ressourcen:** Der Betrag einer Buchung (`Res_Buchung_Betrag`) wird zum Aufpreis.
- **Führungszeugnisse:** „Eingesehen durch“, die Angabe zur Verurteilung (§ 72a Abs. 1
  SGB VIII) und der Hinweis werden verschlüsselt. „Ohne Einträge“ und die Statusfelder des
  zentralen Austauschs entfallen. Gleich danach greifen die Löschfristen: Führungszeugnisse,
  deren Frist schon abgelaufen ist, werden noch in der Übernahme gelöscht (Anzahl im Bericht).
- **Qualifikationen:** Munus 1 verweist auf die Anmeldung, Munus 2 auf die Freizeit.
- **Nicht übernommen** werden die Felder der Onlinekomponente (`FZ_online_…`, Zugangscodes,
  Bestätigungslinks, Optionsfelder) und der Buchhaltung (Buchungskonten, Mahnungen), die
  IP-Adresse der Anmeldung (Datenschutz) und das Änderungsprotokoll `LogPersFZ`. Die
  Onlinekomponente kommt mit ihrer Ausbaustufe. Die Buchhaltung wird nicht übernommen:
  Organisationen beginnen damit in Munus 2 neu.
- **Kontaktdaten einer Freizeit** (z. B. `PersAdr` mit `FZ_ID`) gibt es in Munus 2 nicht; sie
  werden abgewiesen. Zuordnungen zu den Datenbankeinstellungen folgen später.
- Der Bericht nennt nur Tabellen, IDs und Gründe, keine Inhalte.
- In der Testumgebung ist der Befehl gesperrt (`config/munus.php`, `uebernahme_erlaubt_in`).
