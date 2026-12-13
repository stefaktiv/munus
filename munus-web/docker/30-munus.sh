#!/usr/bin/env bash
# Munus: Vorbereitung bei jedem Start des Containers (läuft als root vor nginx und PHP-FPM).
# Legt beim ersten Start den Anwendungsschlüssel an, wartet auf die Datenbank und spielt
# Änderungen am Datenmodell ein.
set -euo pipefail
cd /app

mkdir -p storage/app/public storage/framework/cache/data storage/framework/sessions \
    storage/framework/views storage/logs bootstrap/cache

# Der Anwendungsschlüssel verschlüsselt schutzwürdige Angaben. Er wird einmal erzeugt und liegt
# im Datenvolume; ohne ihn sind diese Angaben nicht mehr lesbar (bei der Sicherung mitnehmen).
if [ -z "${APP_KEY:-}" ]; then
    if [ ! -s storage/app_key ]; then
        php -r 'echo "base64:".base64_encode(random_bytes(32));' > storage/app_key
        echo "Munus: neuer Anwendungsschlüssel in storage/app_key erzeugt."
    fi
    echo "APP_KEY=$(cat storage/app_key)" > .env
else
    : > .env
fi
chmod 600 storage/app_key .env 2>/dev/null || true
chown -R application:application storage bootstrap/cache .env

artisan() { gosu application php artisan "$@"; }

echo "Munus: warte auf die Datenbank …"
for versuch in $(seq 1 60); do
    if gosu application php -r '
        try { new PDO("mysql:host=".getenv("DB_HOST").";port=".(getenv("DB_PORT") ?: 3306).";dbname=".getenv("DB_DATABASE"),
            getenv("DB_USERNAME"), getenv("DB_PASSWORD")); exit(0); } catch (Throwable $e) { exit(1); }'; then
        break
    fi
    if [ "$versuch" -eq 60 ]; then
        echo "Munus: FEHLER, die Datenbank ist nicht erreichbar (DB_HOST, DB_DATABASE, DB_USERNAME, DB_PASSWORD prüfen)."
        exit 1
    fi
    sleep 2
done

artisan config:clear >/dev/null
artisan migrate --force --no-interaction
artisan config:cache >/dev/null
artisan route:cache >/dev/null
artisan view:cache >/dev/null
echo "Munus: Stand $(cat version.txt 2>/dev/null || echo unbekannt) bereit."
