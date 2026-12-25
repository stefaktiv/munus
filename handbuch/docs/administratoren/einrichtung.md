# Erste Einrichtung

Nach der Installation meldest du dich mit dem ersten Benutzer an (Rolle Verwaltung). Dieses
Kapitel beschreibt, was danach einmal einzurichten ist: Benutzer und Rechte, die Einstellungen
und den Mailversand.

## Benutzer anlegen

**Verwaltung → Benutzer** zeigt alle Benutzer mit Rollen, Passkeys und ob sie aktiv sind.

![Liste der Benutzer](../bilder/einrichtung/benutzer.png){ .bild }

Mit **Erstellen** legst du einen Benutzer an:

![Formular „Benutzer erstellen“ mit Rollen und Einzelrechten](../bilder/einrichtung/benutzer-neu.png){ .bild }

1. **Vorname**, **Nachname** und **E-Mail-Adresse**. Die E-Mail-Adresse ist der Anmeldename.
2. Ein **Startkennwort** mit mindestens 8 Zeichen. **Muss das Kennwort bei der nächsten
   Anmeldung ändern** bleibt eingeschaltet; so kennt das eigentliche Kennwort nur der Benutzer.
3. **Rollen** und, wenn nötig, **Einzelrechte**. Wirksam ist die Summe aus beiden; beim
   Bearbeiten zeigt Munus darunter die wirksamen Rechte.

Gib das Startkennwort auf einem anderen Weg weiter als die Adresse von Munus, z. B. mündlich.

!!! tip "Kennwort vergessen, Gerät verloren"

    - **Kennwort vergessen:** Öffne den Benutzer, trag ein **Neues Startkennwort** ein und
      speichere. Beim nächsten Anmelden muss er es ändern.
    - **Gerät mit Passkey verloren:** Öffne den Benutzer und nimm **Passkeys entfernen**.
      Danach meldet er sich mit Kennwort an und legt im Profil einen neuen Passkey an.

Benutzer werden nicht gelöscht, weil sie als Bearbeiter an vielen Datensätzen stehen. Wer
nicht mehr mitarbeitet, wird mit **Aktiv (darf sich anmelden)** ausgeschaltet.

## Rollen und Rechte

Eine Rolle fasst Rechte zusammen. Ab Werk gibt es vier:

![Liste der Rollen mit Zahl der Rechte und Benutzer](../bilder/einrichtung/rollen.png){ .bild }

| Rolle | Für wen | Rechte |
|---|---|---|
| Verwaltung | Administratoren und Hauptamtliche | alle außer der **Datensicherung** |
| Mitarbeiter | Ehrenamtliche, die Daten pflegen | Daten ändern, Adressen exportieren, E-Mails versenden, Komplettliste und Postversand, Religion |
| Kassierer | Buchhaltung | Rechte der Buchhaltung ohne den Jahresabschluss, Zuwendungsbestätigungen, Religion |
| Nur lesen | wer nur nachschauen soll | sehen, nichts ändern; dazu Religion |

Unter **Verwaltung → Rollen** passt du Rollen an oder legst eigene an, z. B. „Freizeitleitung“.
Rollen und Rechte bearbeiten darf nur, wer das Recht **Benutzer und Berechtigungen verwalten**
hat, denn damit lassen sich alle Rechte verteilen. Unter **Verwaltung → Rechte** lassen sich
Bezeichnung und Beschreibung der Rechte anpassen; neue Rechte entstehen nur mit neuen Fassungen
von Munus. Eine Übersicht aller Rechte steht im Anhang.

!!! warning "Besonders schutzwürdige Angaben"

    Krankheiten (**Sensible Personendaten**), **Religion** und **Führungszeugnisse** sieht nur,
    wer das jeweilige Recht hat. Gib sie nur denen, die sie für ihre Aufgabe brauchen. Ab Werk
    haben alle vier Rollen das Recht **Religion sehen und bearbeiten**; nimm es aus den Rollen
    heraus, die es nicht brauchen. Die
    **Datensicherung** enthält alle Daten und gehört deshalb zu keiner Rolle; vergib sie als
    Einzelrecht an die, die sichern.

## Einstellungen

**Verwaltung → Einstellungen** gilt für alle Benutzer.

![Einstellungen mit Standardreitern, Absender, Standardkonto und Stornostaffel](../bilder/einrichtung/einstellungen.png){ .bild }

| Abschnitt | Was du einstellst |
|---|---|
| Reiter bei Personen | welche Reiter eine Person zeigt, wenn bei ihr „Standard verwenden“ eingeschaltet ist; Reiter mit Inhalt bleiben immer sichtbar |
| Versand | der Verband, dessen Name und Anschrift als Absender auf Etiketten, Umschlägen und Führungszeugnis-Anforderungen stehen |
| Zahlungen | das **Standardkonto** für Bestätigungen und GiroCode, wenn eine Freizeit kein eigenes hat |
| Stornostaffel | Stornogebühr in Prozent des Preises ab einer Zahl von Tagen vor Beginn; die niedrigste Stufe gilt bis zum Beginn und danach |
| Kinderschutzschulung | welche Qualifikationen für Freizeitleiter bzw. übrige Mitarbeiter genügen |
| Karte | Kartendienst für das Kartensymbol bei Adressen: OpenStreetMap, Google Maps oder eine eigene Adresse mit dem Platzhalter `{adresse}` |
| Onlinekomponente | Abstand für das automatische Abholen und wann vergangene Freizeiten online entfernt werden |
| Hibiscus | Stand der Verbindung zu Hibiscus und **Verbindung prüfen** (die Zugangsdaten stehen in der `.env`) |
| Datenschutz | nach wie vielen Jahren Personen zur Aussonderung erscheinen und die Aufbewahrungsfrist der Buchungen (ab Werk je 10 Jahre) |

!!! info "Kartendienst"

    Die Adresse geht erst beim Klick auf das Kartensymbol und nur an den gewählten Dienst.
    OpenStreetMap ist voreingestellt, weil dabei keine Daten an große Plattformen gehen.

## Eigener Verband und Konten

Lege unter **Stammdaten → Verbände** euren eigenen Verband mit Name, Anschrift und Logo an,
falls das noch nicht geschehen ist, und wähle ihn unter Einstellungen als **Absender**. Beim
Verband trägst du im Bereich **Konten** die Bankverbindungen und Barkassen ein, über die Geld
fließt (Kapitel Buchhaltung in Teil A).

## Mailversand

Munus verschickt Mails über ein Postfach eures Mailanbieters (SMTP). Die Zugangsdaten stehen
in der `.env` (Webspace) bzw. in der Einstellungsdatei des Containers (NAS):

| Webspace (`.env`) | NAS | Bedeutung |
|---|---|---|
| `MAIL_MAILER=smtp` | `MAIL_MAILER=smtp` | Mails wirklich verschicken; mit `log` landen sie nur im Protokoll |
| `MAIL_HOST`, `MAIL_PORT` | `MAIL_HOST`, `MAIL_PORT` | Server und Port des Postausgangs, meist 587 (STARTTLS) oder 465 (SSL) |
| `MAIL_USERNAME`, `MAIL_PASSWORD` | `MAIL_BENUTZER`, `MAIL_KENNWORT` | Zugang zum Postfach |
| `MAIL_FROM_ADDRESS`, `MAIL_FROM_NAME` | `MAIL_ABSENDER`, `MAIL_ABSENDERNAME` | Absender, z. B. `munus@example.org` und der Name des Verbands |

Antworten auf Serienmails gehen an die E-Mail-Adresse des Benutzers, der sie verschickt.

So prüfst du den Versand:

1. Nach einer Änderung der `.env` auf dem Webspace `php artisan config:cache` ausführen; auf
   dem NAS den Container neu starten.
2. Unter **Versand → Serienmail** einen Empfängerkreis wählen, Betreff und Text eintragen und
   **Testmail an mich** klicken. Die Mail geht an deine eigene Adresse.
3. Kommt nichts an, steht der Fehler im Versandprotokoll und im Protokoll der Anwendung
   (`storage/logs/laravel.log`). Häufige Ursachen: falscher Port, Kennwort, oder der Anbieter
   verlangt, dass die Absenderadresse zum Postfach gehört.

!!! tip "Testumgebung"

    Mit `MAIL_UMLEITUNG=test@example.org` gehen alle Serienmails an diese eine Adresse. So lässt
    sich eine Testinstallation mit echten Abläufen ausprobieren, ohne dass jemand Post bekommt.

Damit Newsletter nicht im Spam landen und große Mailanbieter die Schaltfläche zum Abmelden
zeigen, sollte euer Mailanbieter die Mails mit DKIM signieren; bei den meisten Anbietern ist
das voreingestellt.
