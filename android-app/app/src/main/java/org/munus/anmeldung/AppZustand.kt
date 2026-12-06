package org.munus.anmeldung

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import org.munus.anmeldung.daten.Netz
import org.munus.anmeldung.daten.Speicher
import org.munus.anmeldung.logik.Filter
import org.munus.anmeldung.logik.GemerkterVerband
import org.munus.anmeldung.logik.GespeicherteListe
import org.munus.anmeldung.logik.Haushalt
import org.munus.anmeldung.logik.Person
import org.munus.anmeldung.logik.Regeln
import org.munus.anmeldung.logik.Stand
import org.munus.anmeldung.logik.VerbandEintrag

/** Ergebnis beim Laden der Freizeiten */
data class Laden(
    val laeuft: Boolean = false,
    val eintraege: List<Regeln.Eintrag> = emptyList(),
    val fehler: List<String> = emptyList(),
    val veraltet: List<String> = emptyList(),
)

/** Zustand der Verbandsliste */
sealed interface VerbaendeZustand {
    data object Laedt : VerbaendeZustand
    data class Fertig(val verbaende: List<VerbandEintrag>) : VerbaendeZustand
    data object Fehler : VerbaendeZustand
}

class AppZustand(app: Application) : AndroidViewModel(app) {

    private val speicher = Speicher(app)

    private val _stand = MutableStateFlow(speicher.laden())
    val stand: StateFlow<Stand> = _stand.asStateFlow()

    private val _laden = MutableStateFlow(Laden())
    val laden: StateFlow<Laden> = _laden.asStateFlow()

    private val _verbaende = MutableStateFlow<VerbaendeZustand>(VerbaendeZustand.Laedt)
    val verbaende: StateFlow<VerbaendeZustand> = _verbaende.asStateFlow()

    private fun aendern(aenderung: (Stand) -> Stand) {
        _stand.update(aenderung)
        speicher.speichern(_stand.value)
    }

    // --- Freizeiten --------------------------------------------------------------

    fun freizeitenLaden(erzwingen: Boolean = false) {
        val gemerkt = _stand.value.verbaende
        if (gemerkt.isEmpty() || _laden.value.laeuft) return
        _laden.update { it.copy(laeuft = true) }
        viewModelScope.launch {
            val fehler = mutableListOf<String>()
            val veraltet = mutableListOf<String>()
            val eintraege = gemerkt.map { verband ->
                async {
                    val alt = _stand.value.listen[verband.freizeitliste]
                    val frisch = alt != null && System.currentTimeMillis() - alt.zeit < CACHE_DAUER_MS
                    val liste = if (frisch && !erzwingen) alt!!.daten else try {
                        Netz.freizeitliste(verband.freizeitliste).also { neu ->
                            aendern { s -> s.copy(listen = s.listen + (verband.freizeitliste to GespeicherteListe(System.currentTimeMillis(), neu))) }
                        }
                    } catch (e: Exception) {
                        if (alt != null) { veraltet += verband.name; alt.daten } else { fehler += verband.name; null }
                    }
                    liste?.freizeiten?.map { Regeln.Eintrag(verband, liste, it) } ?: emptyList()
                }
            }.awaitAll().flatten()
            _laden.value = Laden(false, eintraege, fehler, veraltet)
        }
    }

    fun eintrag(verbandId: Int, freizeitId: Int): Regeln.Eintrag? =
        _laden.value.eintraege.find { it.verband.id == verbandId && it.fz.id == freizeitId }

    fun filterSetzen(filter: Filter) = aendern { it.copy(filter = filter) }

    // --- Verbände ----------------------------------------------------------------

    fun verbandslisteLaden() {
        _verbaende.value = VerbaendeZustand.Laedt
        viewModelScope.launch {
            _verbaende.value = try {
                VerbaendeZustand.Fertig(Netz.verbandsliste(BuildConfig.VERBANDSLISTE).verbaende)
            } catch (e: Exception) {
                VerbaendeZustand.Fehler
            }
        }
    }

    fun verbandUmschalten(v: VerbandEintrag, an: Boolean) {
        aendern { s ->
            val ohne = s.verbaende.filterNot { it.id == v.id }
            s.copy(verbaende = if (an) ohne + GemerkterVerband(v.id, v.name, v.kuerzel ?: "", v.freizeitliste) else ohne)
        }
        _laden.value = Laden()
    }

    // --- Personen und Haushalt -----------------------------------------------------

    fun haushaltSpeichern(h: Haushalt) = aendern { it.copy(haushalt = h) }

    fun personSpeichern(p: Person) = aendern { s ->
        val vorhanden = s.personen.any { it.id == p.id }
        s.copy(personen = if (vorhanden) s.personen.map { if (it.id == p.id) p else it } else s.personen + p)
    }

    fun personLoeschen(id: String) = aendern { s ->
        s.copy(personen = s.personen.filterNot { it.id == id },
            filter = if (s.filter.person == id) s.filter.copy(person = "") else s.filter)
    }

    /** Auswahl „Religion / Gemeinde“ aus einer geladenen Freizeitliste */
    fun religionen(): List<String> =
        _stand.value.listen.values.firstOrNull { it.daten.religionen.isNotEmpty() }?.daten?.religionen ?: emptyList()

    // --- Sicherung ------------------------------------------------------------------

    fun sicherungText(): String = Speicher.sicherungText(_stand.value)

    fun sicherungEinlesen(text: String): Boolean {
        val neu = Speicher.sicherungLesen(text) ?: return false
        aendern { neu }
        _laden.value = Laden()
        return true
    }

    fun allesLoeschen() {
        speicher.loeschen()
        _stand.value = Stand()
        _laden.value = Laden()
    }

    companion object {
        private const val CACHE_DAUER_MS = 5 * 60 * 1000L
    }
}
