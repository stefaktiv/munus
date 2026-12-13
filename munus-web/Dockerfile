# Munus (Webanwendung) als Container: nginx und PHP-FPM, dazu der Zeitplan (Löschfristen,
# Zentraldatei). Anleitung: docs/installation-docker.md
#
# Bauen:  docker build -t munus-web .
# Starten: mit docker/docker-compose.yml (Anwendung und MariaDB)
FROM webdevops/php-nginx:8.4-alpine

ARG MUNUS_VERSION=unbekannt

ENV WEB_DOCUMENT_ROOT=/app/public \
    APP_ENV=production \
    APP_DEBUG=false \
    LOG_CHANNEL=stderr \
    php.memory_limit=512M \
    php.upload_max_filesize=32M \
    php.post_max_size=40M \
    php.max_execution_time=300

WORKDIR /app

# Abhängigkeiten zuerst, damit dieser Schritt bei Änderungen am Code zwischengespeichert bleibt
COPY --chown=application:application composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --no-interaction --no-progress --prefer-dist

COPY --chown=application:application . .
RUN composer dump-autoload --optimize --no-dev \
    && CACHE_STORE=array php artisan package:discover \
    && CACHE_STORE=array php artisan filament:assets \
    && echo "$MUNUS_VERSION" > version.txt \
    && rm -f .env \
    && cp docker/30-munus.sh /opt/docker/provision/entrypoint.d/30-munus.sh \
    && cp docker/zeitplan.conf /opt/docker/etc/supervisor.d/munus-zeitplan.conf \
    && chown -R application:application /app

# Daten der Anwendung (Schlüssel, Sicherungen, Vorlagen, Protokolle)
VOLUME /app/storage

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1/up || exit 1
