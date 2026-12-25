# Daten aus Munus 1 übernehmen

Munus 2 beginnt normalerweise neu. Wer bisher mit Munus 1 (Access und SQL Server) gearbeitet
hat, kann die Stammdaten, Freizeiten und Anmeldungen einmalig übernehmen. Die Buchhaltung wird
nicht übernommen; sie beginnt in Munus 2 neu (Teil A, Kapitel Buchhaltung).

!!! danger "Nur in eine neue Installation"

    Die Übernahme leert vorher Personen, Gemeinden, Verbände, Jugendringe, Organisationen,
    Freizeiten mit allem, was dazugehört, Führungszeugnisse, Qualifikationen und das Protokoll,
    dazu Benutzer und Postleitzahlen, wenn die Skripte sie enthalten. Mach sie also, bevor ihr
    mit Munus 2 arbeitet, und sichere vorher die Datenbank.

## 1. Datenskripte in Munus 1 erzeugen

In SQL Server Management Studio (SSMS):

1. Rechtsklick auf die Datenbank → **Tasks → Skripts generieren …**
2. **Bestimmte Datenbankobjekte auswählen** und die Tabellen ankreuzen: `Katalogwerte`,
   `Benutzer`, `Verbände`, `Gemeinden`, `Jugendringe`, `Organisationen`, `Personen`,
   `Adressen`, `Rufnummern`, `Emailadressen`, `Konten`, `PersAdr`, `PersTel`, `PersEmail`,
   `PersKto`, `PersGmd`, `PersGmd_Mitarbeiter`, `PersVER`, `PersJUR`, `GmdJUR`,
   `OrgVerknüpfung`, `PersPers`, `Freizeiten`, `FZVER`, `PersFZ`, `Freizeitoptionen`,
   `Ressourcen`, `PersFZRes`, `Führungszeugnisse`, `Qualifikationen`. Mehr schadet nicht.
3. **Erweitert → Typen der zu skriptenden Daten: Nur Daten**.
4. Als Datei speichern, eine Datei oder eine je Tabelle.
5. Dasselbe in der Datenbank `Zentraldateien` für die Tabelle `PLZVorwahl` (Postleitzahlen).

!!! warning "Echte Daten"

    Die Skripte enthalten alle Personendaten im Klartext. Leg sie nur auf dem Server bzw. dem
    eigenen Rechner ab, nie in eine Testumgebung oder ein Repository, und lösche sie nach der
    Übernahme.

## 2. Prüfen

Lade die Skripte in einen Ordner auf dem Server und prüfe sie zuerst, ohne etwas zu speichern.
Auf dem Webspace z. B. per SFTP in `~/uebernahme`; auf dem NAS in den Ordner `daten/uebernahme`
des Projekts, im Container heißt er dann `/app/storage/uebernahme`.

```bash
php artisan munus:uebernahme /pfad/zu/den/skripten --nur-pruefen
```

Auf dem NAS stellst du den Befehlen `docker compose exec munus gosu application` voran, wie
beim Anlegen des ersten Benutzers, und nimmst den Pfad `/app/storage/uebernahme`. Der Bericht nennt je Tabelle, wie viele Zeilen übernommen,
abgewiesen oder nicht verarbeitet würden, mit IDs und Gründen, aber ohne Inhalte.

## 3. Übernehmen

```bash
php artisan munus:uebernahme /pfad/zu/den/skripten --verwalter=name@example.org
```

Weil die Benutzer aus Munus 1 die bisherigen ersetzen, nennst du einen Benutzer für die
Verwaltung. Er bekommt die Rolle Verwaltung und ein Startkennwort, das der Befehl abfragt.
Alles läuft in einem Schritt: Bricht die Übernahme ab, bleibt die Datenbank unverändert. Sie
lässt sich beliebig wiederholen.

## Was dabei passiert

- Die IDs bleiben erhalten, z. B. die Nummern der Freizeiten und Anmeldungen.
- **Katalogwerte** werden ergänzt. Wo Munus 1 Klartext gespeichert hat (Konfession, Bezirk,
  Land, Arbeitsbereich und Funktion), sucht Munus den passenden Wert; unbekannte werden ergänzt
  und im Bericht genannt. Prüfe sie danach unter **Verwaltung → Kataloge**.
- **Benutzer** bekommen ihre Rechte aus Munus 1 als Einzelrechte, aber kein Kennwort. Die
  Startkennwörter vergibst du danach unter **Verwaltung → Benutzer**; ohne gültige
  E-Mail-Adresse bleiben Benutzer inaktiv.
- **Religion, Krankheiten** und Angaben zu **Führungszeugnissen** werden verschlüsselt.
  Führungszeugnisse, deren Löschfrist schon abgelaufen ist, löscht Munus noch während der
  Übernahme.
- **Anmeldungen:** Die Ja/Nein-Felder Freizeitleiter, Kassierer, Materialwart und Küche werden
  zu Aufgaben. Doppelte Anmeldungen derselben Person bei einer Freizeit werden abgewiesen.
- **Nicht übernommen** werden die Buchhaltung, die Einstellungen der Onlineanmeldung an den
  Freizeiten, Zugangscodes, die IP-Adressen der Onlineanmeldungen und das Änderungsprotokoll
  der Anmeldungen.

## Danach

1. Startkennwörter vergeben und die Rollen prüfen (Kapitel Erste Einrichtung).
2. Kataloge auf neu ergänzte Werte prüfen.
3. Bei den Freizeiten, die online gehen sollen, die Onlineanmeldung neu einstellen und die
   Buchungskonten wählen.
4. Unter **Sonderfunktionen → Dubletten** nach doppelten Personen und Kontaktdaten sehen.
5. Die Skripte löschen (auf dem NAS den Ordner `daten/uebernahme`).
