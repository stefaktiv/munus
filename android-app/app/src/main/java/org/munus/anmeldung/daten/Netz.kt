package org.munus.anmeldung.daten

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.serialization.decodeFromString
import org.munus.anmeldung.logik.Freizeitliste
import org.munus.anmeldung.logik.Verbandsliste
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URI

/** Lädt die öffentlichen Listen (nur HTTPS, ohne Cookies und ohne Angaben zur Person). */
object Netz {

    private const val ZEITLIMIT_MS = 15_000
    private const val MAX_BYTES = 5 * 1024 * 1024

    private suspend fun holen(adresse: String): String = withContext(Dispatchers.IO) {
        val url = URI(adresse).toURL()
        if (url.protocol != "https") throw IOException("Nur HTTPS-Adressen sind erlaubt: $adresse")
        val verbindung = url.openConnection() as HttpURLConnection
        try {
            verbindung.connectTimeout = ZEITLIMIT_MS
            verbindung.readTimeout = ZEITLIMIT_MS
            verbindung.instanceFollowRedirects = true
            verbindung.setRequestProperty("Accept", "application/json")
            verbindung.useCaches = false
            if (verbindung.responseCode != 200) throw IOException("HTTP ${verbindung.responseCode}")
            val bytes = verbindung.inputStream.use { it.readNBytesKompatibel(MAX_BYTES) }
            String(bytes, Charsets.UTF_8)
        } finally {
            verbindung.disconnect()
        }
    }

    suspend fun verbandsliste(adresse: String): Verbandsliste {
        val liste = json.decodeFromString<Verbandsliste>(holen(adresse))
        if (liste.format != "munus-verbandsliste") throw IOException("Unbekanntes Format der Verbandsliste")
        return liste
    }

    suspend fun freizeitliste(adresse: String): Freizeitliste {
        val liste = json.decodeFromString<Freizeitliste>(holen(adresse))
        if (liste.format != "munus-freizeitliste") throw IOException("Unbekanntes Format der Freizeitliste")
        return liste
    }

    private fun java.io.InputStream.readNBytesKompatibel(max: Int): ByteArray {
        val puffer = java.io.ByteArrayOutputStream()
        val block = ByteArray(16 * 1024)
        while (true) {
            val n = read(block)
            if (n < 0) break
            puffer.write(block, 0, n)
            if (puffer.size() > max) throw IOException("Antwort zu groß")
        }
        return puffer.toByteArray()
    }
}
