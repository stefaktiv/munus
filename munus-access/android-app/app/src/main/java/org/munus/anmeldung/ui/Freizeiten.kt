package org.munus.anmeldung.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import org.munus.anmeldung.AppZustand
import org.munus.anmeldung.Laden
import org.munus.anmeldung.logik.Filter
import org.munus.anmeldung.logik.Regeln
import org.munus.anmeldung.logik.Stand

@Composable
fun FreizeitenSeite(zustand: AppZustand, stand: Stand, laden: Laden, zuVerbaenden: () -> Unit, zuFreizeit: (Int, Int) -> Unit) {
    if (stand.verbaende.isEmpty()) {
        Seite {
            Hinweis("Willkommen! Wähle zuerst die Verbände aus, deren Freizeiten du sehen möchtest.")
            Hinweis("Unter „Personen“ kannst du die Angaben deiner Kinder oder von dir selbst speichern. " +
                "Sie bleiben auf diesem Gerät und werden erst beim Anmelden an den Verband übertragen.")
            Button(onClick = zuVerbaenden) { Text("Verbände auswählen") }
        }
        return
    }

    LaunchedEffect(stand.verbaende) {
        if (laden.eintraege.isEmpty()) zustand.freizeitenLaden()
    }

    if (laden.laeuft && laden.eintraege.isEmpty()) {
        Column(Modifier.fillMaxWidth().padding(32.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            CircularProgressIndicator()
            Leise("Freizeiten werden geladen …")
        }
        return
    }

    val f = stand.filter
    val person = stand.personen.find { it.id == f.person }
    val treffer = Regeln.filtern(laden.eintraege, f, person)
    var filterOffen by remember { mutableStateOf(false) }

    LazyColumn(
        modifier = Modifier.fillMaxWidth(),
        contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        if (laden.fehler.isNotEmpty()) item { Hinweis("Nicht erreichbar: ${laden.fehler.joinToString()}. Bitte später erneut versuchen.", fehler = true) }
        if (laden.veraltet.isNotEmpty()) item { Hinweis("Ohne Verbindung – gezeigt wird der zuletzt geladene Stand von: ${laden.veraltet.joinToString()}.") }
        item {
            Karte(onClick = { filterOffen = !filterOffen }) {
                val aktiv = listOfNotNull(
                    person?.let { "für ${it.name}" }, "Art".takeIf { f.arten.isNotEmpty() },
                    "Zeitraum".takeIf { f.von.isNotEmpty() || f.bis.isNotEmpty() }, "Suche".takeIf { f.suche.isNotEmpty() },
                    "Mitarbeiter".takeIf { f.mitarbeiter })
                Text("Filter" + if (aktiv.isEmpty()) "" else ": " + aktiv.joinToString(), fontWeight = FontWeight.SemiBold)
                if (filterOffen) FilterFelder(zustand, stand, laden)
            }
        }
        item { Leise(if (treffer.size == 1) "1 Freizeit" else "${treffer.size} Freizeiten") }
        if (treffer.isEmpty()) item { Leise("Keine passenden Freizeiten gefunden.") }
        items(treffer, key = { "${it.verband.id}/${it.fz.id}" }) { e ->
            val fz = e.fz
            Karte(onClick = { zuFreizeit(e.verband.id, fz.id) }) {
                Text(fz.titel, fontWeight = FontWeight.SemiBold, style = MaterialTheme.typography.titleMedium)
                fz.untertitel?.let { Leise(it) }
                Leise(listOfNotNull(
                    Regeln.zeitraumText(fz),
                    fz.ort?.let { o -> if (fz.land != null && fz.land != "Deutschland") "$o (${fz.land})" else o },
                    Regeln.altersText(fz).ifEmpty { null },
                    Regeln.preisText(fz.preis)).joinToString(" · "))
                Reihe {
                    if (stand.verbaende.size > 1) Marke(e.verband.kuerzel.ifEmpty { e.verband.name })
                    fz.art.text?.let { Marke(it) }
                    fz.status?.takeIf { it.wert != 1 }?.text?.let { Marke(it, warnung = true) }
                    if (Regeln.anmeldeschlussVorbei(fz)) Marke("Anmeldeschluss vorbei", warnung = true)
                }
            }
        }
        item {
            OutlinedButton(onClick = { zustand.freizeitenLaden(erzwingen = true) }, enabled = !laden.laeuft) {
                Text(if (laden.laeuft) "Wird geladen …" else "Neu laden")
            }
        }
    }
}

@Composable
private fun FilterFelder(zustand: AppZustand, stand: Stand, laden: Laden) {
    val f = stand.filter
    fun setzen(neu: Filter) = zustand.filterSetzen(neu)
    val arten = laden.eintraege.map { it.fz.art }.distinctBy { it.wert }.sortedBy { it.wert }

    Column(Modifier.padding(top = 8.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Auswahl("Passend für", f.person,
            listOf("" to "alle Freizeiten") + stand.personen.map { it.id to it.name }) { setzen(f.copy(person = it)) }
        Paar(
            { m -> DatumFeld("Beginn ab", f.von, { setzen(f.copy(von = it)) }, m) },
            { m -> DatumFeld("Beginn bis", f.bis, { setzen(f.copy(bis = it)) }, m) })
        Feld("Suche (Titel, Ort, Beschreibung)", f.suche, { setzen(f.copy(suche = it)) })
        if (arten.size > 1) {
            Leise("Art")
            for (art in arten) {
                val an = f.arten.isEmpty() || art.wert in f.arten
                Haken(art.text ?: "Art ${art.wert}", an) { neu ->
                    val alle = arten.map { it.wert }
                    val gewaehlt = (if (f.arten.isEmpty()) alle else f.arten).let { if (neu) it + art.wert else it - art.wert }.distinct()
                    setzen(f.copy(arten = if (gewaehlt.size == alle.size) emptyList() else gewaehlt))
                }
            }
        }
        Haken("auch Freizeiten mit abgelaufenem Anmeldeschluss", f.abgelaufen) { setzen(f.copy(abgelaufen = it)) }
        Haken("nur Freizeiten mit Mitarbeiteranmeldung", f.mitarbeiter) { setzen(f.copy(mitarbeiter = it)) }
        TextButton(onClick = { setzen(Filter()) }) { Text("Filter zurücksetzen") }
    }
}

@Composable
fun Haken(text: String, an: Boolean, onAendern: (Boolean) -> Unit) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Checkbox(checked = an, onCheckedChange = onAendern)
        Text(text)
    }
}
