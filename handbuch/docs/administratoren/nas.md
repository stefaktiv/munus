# Installation auf einem NAS mit Zugang über VPN

Auf einem NAS läuft Munus als **Container** zusammen mit einer eigenen Datenbank. Das NAS
steht im eigenen Netz, z. B. im Büro oder im Gemeindehaus. Aus dem Internet ist die
Verwaltung nicht erreichbar; von unterwegs geht es über das VPN des Routers.

```
Arbeitsplatz im Büro ──────────────┐
                                   ├──► Router ──► NAS: Munus + Datenbank
Laptop unterwegs ══ VPN (Internet) ═┘
```

## Was du brauchst

- ein NAS oder einen kleinen Server mit **Docker und Compose**:
    - Synology: **Container Manager** (DSM 7.2 oder neuer),
    - QNAP: **Container Station**,
    - sonst: Docker Engine mit dem Compose-Plugin.
- etwa **1 GB freien Arbeitsspeicher** und **2 GB Plattenplatz** für den Anfang,
- für den Mailversand die Zugangsdaten eines **SMTP-Postfachs** (Server, Port, Benutzer,
  Kennwort),
- für den Zugang von unterwegs einen Router mit **VPN**, z. B. eine Fritzbox.

Munus gibt es als fertiges Abbild `ghcr.io/stefaktiv/munus-web` für Intel/AMD- und
ARM-Prozessoren. Du musst nichts selbst bauen.

## 1. Ordner und zwei Dateien anlegen

1. Leg auf dem NAS einen Ordner an, z. B. `docker/munus`. In ihm liegen später auch alle
   Daten.
2. Lade aus dem Repository `stefaktiv/munus` die beiden Dateien aus dem Ordner
   `munus-web/docker/` herunter und leg sie in diesen Ordner:
    - `docker-compose.yml` (unverändert),
    - `einstellungen.env.muster`, gespeichert unter dem Namen **`.env`**.

!!! tip "Dateien, die mit einem Punkt beginnen"

    Windows und macOS blenden Dateien wie `.env` gern aus oder hängen beim Speichern `.txt`
    an. Prüfe in der Dateiverwaltung des NAS, dass die Datei wirklich `.env` heißt.

## 2. Einstellungen in der `.env`

Öffne die `.env` mit dem Texteditor des NAS (Synology: Text Editor aus dem Paket-Zentrum) und
trag ein:

| Eintrag | Bedeutung |
|---|---|
| `MUNUS_ADRESSE` | Adresse, unter der Munus im Browser erreichbar ist, z. B. `http://nas.local:8080` oder `http://192.168.178.20:8080` |
| `MUNUS_PORT` | Port auf dem NAS, Vorgabe `8080`. Nur ändern, wenn er schon belegt ist. |
| `DB_KENNWORT` | ein langes Zufallskennwort für die Datenbank |
| `DB_ROOT_KENNWORT` | ein zweites, anderes langes Zufallskennwort |
| `MAIL_MAILER` | `smtp`, damit Munus Mails wirklich verschickt. Mit `log` landen Mails nur im Protokoll. |
| `MAIL_HOST`, `MAIL_PORT` | Server und Port des Postfachs (meist 587) |
| `MAIL_BENUTZER`, `MAIL_KENNWORT` | Zugang zu diesem Postfach |
| `MAIL_ABSENDER`, `MAIL_ABSENDERNAME` | Absender der Mails, z. B. `munus@example.org` und den Namen des Verbands |
| `MUNUS_ONLINE_…` | Verbindung zur Onlinekomponente; zunächst leer lassen |

Die Kennwörter für die Datenbank musst du dir nicht merken; sie stehen nur in dieser Datei.
Ein Kennwortmanager erzeugt gute Zufallskennwörter.

!!! warning "Datenbankkennwort nach dem ersten Start nicht mehr ändern"

    Die Datenbank übernimmt `DB_KENNWORT` nur beim allerersten Start. Änderst du es danach in
    der `.env`, kann Munus die Datenbank nicht mehr erreichen.

Die `.env` enthält Kennwörter. Gib sie nicht weiter und leg sie in keinen öffentlich
freigegebenen Ordner.

## 3. Munus starten

=== "Synology (Container Manager)"

    1. Öffne den **Container Manager** und wähle **Projekt → Erstellen**.
    2. Gib einen Projektnamen ein, z. B. `munus`.
    3. Setz den **Pfad** auf den Ordner aus Schritt 1.
    4. Wähle **Vorhandene docker-compose.yml verwenden** und schließe den Assistenten ab.

    Der Container Manager lädt die Abbilder und startet Munus und die Datenbank.

=== "QNAP (Container Station)"

    Leg in der **Container Station** eine neue Anwendung aus der `docker-compose.yml` an.
    Achte darauf, dass die Einstellungen aus der `.env` ankommen. Die genauen Schritte
    beschreibt QNAP in der Hilfe der Container Station. Alternativ geht es über SSH auf der
    Kommandozeile (nächster Reiter).

=== "Kommandozeile"

    Im Ordner aus Schritt 1:

    ```bash
    docker compose up -d
    ```

Beim ersten Start legt Munus die Tabellen und die Grunddaten an und erzeugt den
**Anwendungsschlüssel**. Löschfristen, Abgleich mit der Zentraldatei und das Abholen aus der
Onlinekomponente erledigt der Container selbst; einen Cronjob brauchst du nicht. Das dauert etwa eine Minute. Danach meldet der Container den Zustand
**healthy** (gesund).

## 4. Ersten Benutzer anlegen

=== "Synology (Container Manager)"

    1. **Container** → `munus-munus-1` → **Terminal** → **Erstellen**.
    2. Eingeben:

        ```bash
        gosu application php artisan munus:benutzer-anlegen
        ```

=== "Kommandozeile"

    ```bash
    docker compose exec munus gosu application php artisan munus:benutzer-anlegen
    ```

Munus fragt nach Vorname, Nachname, E-Mail-Adresse und einem **Startkennwort** (mindestens
8 Zeichen). Dieser Benutzer bekommt die Rolle *Verwaltung* und darf alles außer der
Datensicherung (siehe unten).

Ruf dann `MUNUS_ADRESSE` im Browser auf und melde dich an. Munus verlangt sofort ein neues
Kennwort (wie bei der [Installation auf einem Webspace](webspace.md#7-erste-anmeldung)).

## 5. Verschlüsselt mit https (empfohlen)

Auch im eigenen Netz sollte die Verbindung verschlüsselt sein. Dafür schaltest du den
Reverse-Proxy des NAS vor Munus.

**Synology:**

1. **Systemsteuerung → Anmeldeportal → Erweitert → Reverse Proxy → Erstellen**.
2. Quelle: Protokoll `HTTPS`, ein eigener Hostname (z. B. `munus.example.org`), Port `443`.
3. Ziel: Protokoll `HTTP`, Hostname `localhost`, Port wie `MUNUS_PORT` (z. B. `8080`).
4. Ein Zertifikat für den Hostnamen richtest du unter **Systemsteuerung → Sicherheit →
   Zertifikat** ein.

Erst mit https lassen sich **Passkeys** nutzen (Anmeldung ohne Kennwort über Windows Hello,
Fingerabdruck oder Handy). Ein Passkey gilt nur für die Domain, unter der er angelegt wurde;
zieht Munus auf eine andere Domain um, legt jeder Benutzer seinen Passkey neu an.

Trag dann in der `.env` ein:

```
MUNUS_ADRESSE=https://munus.example.org
MUNUS_PROXYS=*
MUNUS_NUR_HTTPS=true
```

und starte das Projekt neu (auf der Kommandozeile `docker compose up -d`).

## 6. Zugang von unterwegs über VPN

!!! danger "Keine Portfreigabe für Munus"

    Gib den Port von Munus im Router **nicht** frei. Die Verwaltung gehört nicht offen ins
    Internet. Von unterwegs geht es nur über ein VPN.

Ein **VPN** (virtuelles privates Netz) verbindet den Laptop oder das Smartphone verschlüsselt
mit dem eigenen Netz. Danach ist Munus unterwegs unter derselben Adresse erreichbar wie im
Büro.

Die meisten Router bringen ein VPN schon mit. Die **Fritzbox** kann VPN-Verbindungen mit
**WireGuard** und mit **IPsec** aufnehmen; WireGuard ist am einfachsten einzurichten, auf dem
Smartphone genügt das Abscannen eines QR-Codes. Wie die Einrichtung genau geht, beschreibt der
Hersteller deines Routers:

- Fritzbox: Hilfe unter fritz.com, Stichwort „VPN mit FRITZ!Box“,
- andere Router: im Handbuch unter „VPN“ oder „Fernzugriff“,
- NAS: Synology und QNAP haben auch eigene VPN-Server als Paket, falls der Router keines
  kann.

!!! tip "Gleiche Adressbereiche vermeiden"

    Ein VPN klappt nicht, wenn das Netz unterwegs (z. B. im Hotel) denselben Adressbereich nutzt
    wie das eigene Netz, etwa beide `192.168.178.x`. Stell den Router im Büro deshalb auf
    einen weniger üblichen Bereich um, z. B. `192.168.47.x`, bevor du die VPN-Zugänge
    verteilst.

Für jeden Benutzer, der von unterwegs arbeitet, legst du im Router einen eigenen VPN-Zugang
an. Scheidet jemand aus, löschst du seinen VPN-Zugang und sperrst seinen Benutzer in Munus.

## Daten und Datensicherung

Alle Daten liegen im Ordner aus Schritt 1:

| Ordner | Inhalt |
|---|---|
| `daten/` | Anwendungsschlüssel (`app_key`), hochgeladene Dateien, Vorlagen, Protokolle |
| `datenbank/` | die Datenbank |

!!! danger "Der Anwendungsschlüssel ist unersetzlich"

    Mit `daten/app_key` sind besonders schutzwürdige Angaben verschlüsselt, z. B. Religion,
    Krankheiten und eingesehene Führungszeugnisse. Geht die Datei verloren, sind diese
    Angaben nicht mehr lesbar. Bewahr eine Kopie an einem sicheren Ort auf.

So sicherst du:

1. Das Recht **Datensicherung** gehört bewusst zu keiner Rolle, auch nicht zur Verwaltung.
   Gib es dir selbst unter **Verwaltung → Benutzer**.
2. Lade in Munus unter **Verwaltung → Datensicherung** regelmäßig eine Sicherung herunter. Sie
   enthält alle Tabellen und Dateien als ZIP-Datei mit Kennwort und ist auch ohne den
   Anwendungsschlüssel lesbar. Bewahr sie außerhalb des NAS auf.
3. Sichere zusätzlich den ganzen Ordner aus Schritt 1 mit der Sicherung des NAS (Synology:
   Hyper Backup) auf ein anderes Gerät. Für eine in sich stimmige Kopie der Datenbank hältst
   du das Projekt vorher an.

## Aktualisieren

=== "Synology (Container Manager)"

    1. Erstelle eine Datensicherung.
    2. Halte das Projekt `munus` an.
    3. Aktualisiere unter **Image** das Abbild `ghcr.io/stefaktiv/munus-web`.
    4. Erstelle das Projekt `munus` neu, damit es mit dem neuen Abbild startet.

=== "Kommandozeile"

    ```bash
    docker compose pull
    docker compose up -d
    ```

Änderungen am Datenmodell spielt Munus beim Start selbst ein. Wer eine bestimmte Fassung
festhalten will, trägt sie in der `.env` ein, z. B.
`MUNUS_ABBILD=ghcr.io/stefaktiv/munus-web:2.0.0-beta.7`.

## Wenn etwas nicht klappt

| Meldung oder Verhalten | Ursache und Abhilfe |
|---|---|
| „Bitte MUNUS_ADRESSE in der .env eintragen“ (ebenso `DB_KENNWORT`) | Die `.env` fehlt, heißt anders (z. B. `.env.txt`) oder der Eintrag ist leer. |
| Munus startet nicht, im Protokoll „Die Datenbank ist nicht erreichbar“ | `DB_KENNWORT` wurde nach dem ersten Start geändert. Altes Kennwort wieder eintragen. |
| Endlose Weiterleitung nach https | Hinter dem Reverse-Proxy fehlt `MUNUS_PROXYS=*`. |
| Die Seite lädt nicht | Stimmt der Port? Läuft das Projekt? Protokoll ansehen: Container Manager → Container → `munus-munus-1` → **Protokoll**, oder `docker compose logs munus`. |
