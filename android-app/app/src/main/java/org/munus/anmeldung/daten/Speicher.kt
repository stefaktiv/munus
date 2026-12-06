package org.munus.anmeldung.daten

import android.content.Context
import kotlinx.serialization.decodeFromString
import kotlinx.serialization.json.Json
import org.munus.anmeldung.logik.Stand
import java.io.File

/** JSON-Einstellungen: unbekannte Felder ignorieren, fehlende mit Standardwerten füllen */
val json = Json {
    ignoreUnknownKeys = true
    coerceInputValues = true
    explicitNulls = false
    encodeDefaults = true
}

/**
 * Speichert alle Angaben als JSON-Datei im privaten Speicher der App. Andere Apps
 * haben darauf keinen Zugriff; Cloud-Sicherung und Geräteübertragung sind im
 * Manifest ausgeschlossen (res/xml/datenextraktion.xml).
 */
class Speicher(context: Context) {

    private val datei = File(context.filesDir, "stand.json")

    fun laden(): Stand = runCatching { json.decodeFromString<Stand>(datei.readText()) }.getOrElse { Stand() }

    fun speichern(stand: Stand) {
        val neu = File(datei.parentFile, datei.name + ".neu")
        neu.writeText(json.encodeToString(Stand.serializer(), stand))
        if (!neu.renameTo(datei)) {
            datei.delete()
            neu.renameTo(datei)
        }
    }

    fun loeschen() {
        datei.delete()
    }

    companion object {
        /** Sicherung für einen Gerätewechsel (ohne zwischengespeicherte Listen) */
        fun sicherungText(stand: Stand): String =
            json.encodeToString(Stand.serializer(), stand.copy(format = "munus-app-sicherung", listen = emptyMap()))

        /** Sicherung einlesen; null, wenn die Datei keine Sicherung dieser App ist */
        fun sicherungLesen(text: String): Stand? =
            runCatching { json.decodeFromString<Stand>(text) }.getOrNull()
                ?.takeIf { it.format == "munus-app-sicherung" }
                ?.copy(format = "munus-app", listen = emptyMap())
    }
}
