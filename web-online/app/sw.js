/*
 * Service Worker der Munus Freizeitanmeldung: hält die Dateien der App für den
 * Start ohne Verbindung bereit. Freizeit- und Verbandslisten werden nicht hier
 * zwischengespeichert, sondern von der App selbst (zuletzt geladener Stand).
 * Bei jeder Änderung an den Dateien der App VERSION erhöhen.
 */
"use strict";

const VERSION = "munus-app-1.0.0";
const DATEIEN = [
  "./", "index.html", "app.js", "app.css", "manifest.webmanifest",
  "bilder/logo-96.png", "bilder/symbol-192.png", "bilder/symbol-512.png"
];

self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(VERSION).then((c) => c.addAll(DATEIEN)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (e) => {
  e.waitUntil(caches.keys()
    .then((namen) => Promise.all(namen.filter((n) => n.startsWith("munus-app-") && n !== VERSION).map((n) => caches.delete(n))))
    .then(() => self.clients.claim()));
});

// Nur die eigenen Dateien: zuerst das Netz (aktueller Stand), ohne Verbindung der Zwischenspeicher
self.addEventListener("fetch", (e) => {
  const url = new URL(e.request.url);
  if (e.request.method !== "GET" || url.origin !== location.origin || !url.pathname.startsWith(new URL("./", location.href).pathname)) {
    return;
  }
  e.respondWith(
    fetch(e.request)
      .then((antwort) => {
        if (antwort.ok) {
          const kopie = antwort.clone();
          caches.open(VERSION).then((c) => c.put(e.request, kopie));
        }
        return antwort;
      })
      .catch(() => caches.match(e.request, { ignoreSearch: true }).then((t) => t || caches.match("index.html")))
  );
});
