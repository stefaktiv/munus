# Munus Freizeitanmeldung (Android) – experimentell

> **Experimentell:** Diese App ist ein Entwurf. Sie wurde gegen die Bibliotheken übersetzt und ihre
> Logik ist mit Unit-Tests geprüft, ein vollständiger Bau mit Android Studio und ein Test auf einem
> Gerät stehen aber noch aus. Für den Einsatz ist die Web-App in `web-online/app/` vorgesehen, die
> denselben Funktionsumfang hat und ohne Installation aus einem App-Store auskommt.

Android-App zur Anmeldung bei Freizeiten von Verbänden, die Munus mit der Onlinekomponente nutzen.
Sie hat denselben Funktionsumfang wie die Web-App in `web-online/app/`; Formate und Felder stehen in
[`docs/app.md`](../docs/app.md).

- Der Nutzer wählt einen oder mehrere Verbände aus der zentralen Verbandsliste. Die App lädt deren
  Freizeitlisten (`freizeitliste.php`) und kann nach Person bzw. Alter, Art, Zeitraum und Suchbegriff filtern.
- Personen und Haushalt werden **nur auf dem Gerät** gespeichert (`filesDir/stand.json`). Es gibt kein Konto,
  und die Cloud-Sicherung von Android ist ausgeschaltet (`allowBackup=false`, `res/xml/datenextraktion.xml`).
  Für einen Gerätewechsel gibt es eine Sicherungsdatei, die auch die Web-App einliest.
- Bei der Anmeldung öffnet die App das Formular des Verbands (`formular.php`) in einer eigenen Ansicht.
  Die Angaben gehen **per POST** dorthin, damit sie nicht in Adressen oder Server-Protokollen stehen.
- Mitarbeiteranmeldungen sind nur mit dem Code der Freizeit möglich; das Formular prüft den Code.

## Bauen

Benötigt wird [Android Studio](https://developer.android.com/studio) (enthält JDK und Android SDK).

1. Ordner `android-app` in Android Studio öffnen. Beim ersten Öffnen lädt Android Studio das Android SDK
   (Plattform 35) nach. **Die Lizenzbedingungen des SDK muss man dabei selbst lesen und annehmen**; das
   geschieht bewusst nicht automatisch.
2. In `gradle.properties` die Adresse der zentralen Verbandsliste eintragen:
   ```
   munus.verbandsliste=https://…/verbandsliste.php
   ```
   Alternativ beim Bau übergeben: `./gradlew assembleRelease -Pmunus.verbandsliste=https://…/verbandsliste.php`.
   Die Adresse muss mit `https://` beginnen.
3. *Build → Generate Signed App Bundle / APK* bzw. auf der Kommandozeile `./gradlew assembleRelease`
   (eigenen Signaturschlüssel verwenden; Schlüsseldateien nie einchecken).

Unit-Tests der Logik (ohne Gerät): `./gradlew test`.

## Aufbau

| Datei | Inhalt |
|---|---|
| `logik/Modelle.kt` | Datenformate (Verbandsliste, Freizeitliste, gespeicherter Stand) |
| `logik/Regeln.kt` | Alter, Filter, Hinweistext, Formularfelder, Prüfungen (ohne Android, getestet in `src/test`) |
| `daten/Speicher.kt`, `daten/Netz.kt` | Speichern auf dem Gerät, Laden der Listen (nur `https`) |
| `AppZustand.kt` | Zustand der App (ViewModel) |
| `MainActivity.kt`, `ui/*.kt` | Oberfläche (Jetpack Compose, Material 3) |
| `AnmeldeActivity.kt` | Anmeldeformular des Verbands (WebView mit POST) |

Paketname: `org.munus.anmeldung`. Mindestversion Android 8 (API 26).
