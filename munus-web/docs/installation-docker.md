# Installation mit Docker (z. B. auf einer NAS)

Munus läuft als Container zusammen mit einer MariaDB-Datenbank. Das passt gut auf eine NAS im
eigenen Netz (Synology, QNAP oder ein kleiner Server mit Docker). Das fertige Abbild gibt es
für Intel/AMD (amd64) und ARM (arm64): `ghcr.io/stefaktiv/munus-web`.

> **Sicherheit:** Munus verwaltet Personendaten. Die Verwaltung gehört nicht offen ins
> Internet: Den Port im Router nicht freigeben, von unterwegs nur über ein VPN zugreifen. Ins
> Internet gehört nur die Onlinekomponente für die Anmeldungen; sie liegt auf einem Webspace
> und enthält Daten nur bis zur Abholung ([`onlinekomponente.md`](onlinekomponente.md)).

## Was man braucht

- Docker mit Compose: auf einer Synology der **Container Manager** (DSM 7.2 oder neuer), auf
  einer QNAP die **Container Station**, sonst Docker Engine mit dem Compose-Plugin.
- Etwa 1 GB Arbeitsspeicher für Munus und Datenbank, 2 GB Plattenplatz für den Anfang.
- Für den Mailversand die Zugangsdaten eines SMTP-Postfachs.

## 1. Dateien bereitlegen

Einen Ordner anlegen, z. B. `docker/munus` auf der NAS, und hineinlegen:

- [`docker/docker-compose.yml`](../docker/docker-compose.yml)
- [`docker/einstellungen.env.muster`](../docker/einstellungen.env.muster), gespeichert als
  **`.env`**

## 2. Einstellungen in der `.env`

| Eintrag | Bedeutung |
|---|---|
| `MUNUS_ADRESSE` | Adresse im Browser, z. B. `http://nas.local:8080` |
| `MUNUS_PORT` | Port auf der NAS, Vorgabe 8080 |
| `DB_KENNWORT`, `DB_ROOT_KENNWORT` | zwei lange Zufallskennwörter für die Datenbank (nur hier gespeichert) |
| `MAIL_…` | SMTP für Serienmails und Bestätigungen; `MAIL_MAILER=smtp` setzen. Ohne SMTP landen Mails nur im Protokoll. |
| `MUNUS_ONLINE_…` | Verbindung zur Onlinekomponente (optional) |
| `HIBISCUS_DB_…` | Datenbank von Hibiscus für „Umsätze aus Hibiscus holen“ (optional, nur Leserecht auf `konto` und `umsatz`) |

Die `.env` enthält Kennwörter: nicht weitergeben und nicht in ein Repository legen.

## 3. Starten

**Synology:** Container Manager → Projekt → Erstellen, Pfad auf den Ordner aus Schritt 1
setzen, „Vorhandene docker-compose.yml verwenden“ wählen und das Projekt erstellen.

**Mit der Kommandozeile** (im Ordner aus Schritt 1):

```bash
docker compose up -d
```

Beim ersten Start legt Munus die Tabellen an und erzeugt den Anwendungsschlüssel
(`daten/app_key`). Das dauert etwa eine Minute; danach meldet der Container „healthy“.

## 4. Ersten Benutzer anlegen

```bash
docker compose exec munus gosu application php artisan munus:benutzer-anlegen
```

Auf einer Synology ohne SSH: Container Manager → Container → `munus-munus-1` → Terminal →
Erstellen, dann `gosu application php artisan munus:benutzer-anlegen` eingeben. Abgefragt
werden Vorname, Nachname, E-Mail-Adresse (Anmeldename) und ein Startkennwort, das bei der ersten
Anmeldung geändert werden muss. Danach `MUNUS_ADRESSE` im Browser aufrufen und anmelden.

## 5. Verschlüsselt mit https (empfohlen)

Den Reverse-Proxy der NAS vor Munus schalten. Auf einer Synology: Systemsteuerung →
Anmeldeportal → Erweitert → Reverse Proxy → Erstellen; Quelle `https`, ein eigener Hostname
und Port 443, Ziel `http`, `localhost` und der `MUNUS_PORT`. Ein Zertifikat gibt es unter
Systemsteuerung → Sicherheit → Zertifikat.

Dann in der `.env`:

```
MUNUS_ADRESSE=https://munus.example.org
MUNUS_PROXYS=*
MUNUS_NUR_HTTPS=true
```

und das Projekt neu starten (`docker compose up -d`).

Erst mit https lassen sich **Passkeys** nutzen (Anmeldung ohne Kennwort über Windows Hello,
Fingerabdruck oder Handy; einzurichten im Profil). Ein Passkey gilt nur für die Domain, unter der
er angelegt wurde; zieht Munus auf eine andere Domain um, legt jeder Benutzer seinen Passkey neu an.

## Daten und Datensicherung

Alle Daten liegen im Ordner aus Schritt 1:

- `daten/` – Anwendungsschlüssel, hochgeladene Dateien, Vorlagen, Protokolle
- `datenbank/` – die MariaDB-Datenbank

**Der Anwendungsschlüssel `daten/app_key` ist unersetzlich:** Mit ihm sind schutzwürdige
Angaben (z. B. Religion, Krankheiten, Führungszeugnisse) verschlüsselt. Geht er verloren, sind
sie nicht mehr lesbar.

Zur Sicherung:

1. In Munus unter **Verwaltung → Datensicherung** regelmäßig eine Sicherung herunterladen. Sie
   enthält alle Tabellen und Dateien als kennwortgeschützte ZIP-Datei, lesbar auch ohne den
   Anwendungsschlüssel. Sie gehört an einen sicheren Ort außerhalb der NAS.
2. Den ganzen Ordner aus Schritt 1 mit der Sicherung der NAS (z. B. Hyper Backup) auf ein
   anderes Gerät kopieren. Für eine in sich stimmige Kopie der Datenbank das Projekt vorher
   anhalten oder sich auf die Sicherung aus Punkt 1 stützen.

## Aktualisieren

```bash
docker compose pull
docker compose up -d
```

Änderungen am Datenmodell spielt Munus beim Start selbst ein. Vorher eine Datensicherung
erstellen. Wer eine bestimmte Fassung festhalten will, trägt sie in der `.env` ein, z. B.
`MUNUS_ABBILD=ghcr.io/stefaktiv/munus-web:0.9.0`.

## Eigenes Abbild bauen

Im Ordner `munus-web` des Repositorys:

```bash
docker build -t munus-web .
```

und in der `.env` `MUNUS_ABBILD=munus-web` eintragen.

## Fehlersuche

- `docker compose logs munus` zeigt das Protokoll von Munus, `docker compose logs datenbank`
  das der Datenbank.
- „Die Datenbank ist nicht erreichbar“: `DB_KENNWORT` wurde nach dem ersten Start geändert.
  Die Datenbank übernimmt Kennwörter nur beim allerersten Start; also das alte Kennwort wieder
  eintragen oder es in der Datenbank ändern.
- Endlose Weiterleitung nach https: `MUNUS_PROXYS=*` fehlt hinter dem Reverse-Proxy.
