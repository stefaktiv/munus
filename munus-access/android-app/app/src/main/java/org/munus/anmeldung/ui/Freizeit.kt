package org.munus.anmeldung.ui

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.CalendarContract
import android.widget.Toast
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import org.munus.anmeldung.AnmeldeActivity
import org.munus.anmeldung.logik.Freizeit
import org.munus.anmeldung.logik.Regeln
import org.munus.anmeldung.logik.Stand
import java.time.ZoneId

@Composable
fun FreizeitSeite(eintrag: Regeln.Eintrag?, zuAnmelden: (Boolean) -> Unit, zurueck: () -> Unit) {
    val context = LocalContext.current
    if (eintrag == null) {
        Seite {
            Leise("Diese Freizeit wurde nicht gefunden. Vielleicht ist sie nicht mehr online.")
            OutlinedButton(onClick = zurueck) { Text("Zur Übersicht") }
        }
        return
    }
    val (_, liste, fz) = eintrag
    Seite {
        Text(fz.titel, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.SemiBold)
        fz.untertitel?.let { Leise(it) }
        Reihe {
            fz.art.text?.let { Marke(it) }
            if (Regeln.anmeldeschlussVorbei(fz)) Marke("Anmeldeschluss vorbei", warnung = true)
        }
        val angaben = listOf(
            "Zeitraum" to Regeln.zeitraumText(fz),
            "Ort" to listOfNotNull(fz.ort, fz.land).joinToString(", "),
            "Abfahrt" to (fz.abfahrtsort ?: ""),
            "Alter" to Regeln.altersText(fz),
            "Preis" to Regeln.preisText(fz.preis) + (fz.preisInfo?.let { "\n$it" } ?: ""),
            "Frühbucher" to (fz.fruehbucher?.let { "${Regeln.preisText(it.preis)} bei Anmeldung bis ${Regeln.datumText(it.bis)}" } ?: ""),
            "Anmeldeschluss" to (fz.anmeldeschluss?.let { Regeln.datumText(it) } ?: ""),
            "Status" to (fz.status?.text ?: ""),
            "Leitung" to (fz.leitung ?: ""),
            "Leistungen" to (fz.leistungen ?: ""),
            "Weitere Leistungen" to (fz.leistungenExtern ?: ""),
            "Veranstalter" to liste.verband.name,
        ).filter { it.second.isNotBlank() }
        for ((name, wert) in angaben) {
            Row(Modifier.fillMaxWidth()) {
                Text(name, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.width(130.dp))
                Text(wert, modifier = Modifier.weight(1f))
            }
        }
        fz.beschreibung?.let { Text(it, modifier = Modifier) }

        when {
            fz.anmeldungExtern != null -> Button(onClick = { oeffnen(context, fz.anmeldungExtern) }) { Text("Zur Anmeldung beim Veranstalter") }
            fz.teilnehmeranmeldung -> Button(onClick = { zuAnmelden(false) }) { Text("Anmelden") }
        }
        if (fz.mitarbeiteranmeldung) OutlinedButton(onClick = { zuAnmelden(true) }) { Text("Als Mitarbeiter anmelden") }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            OutlinedButton(onClick = { kalender(context, fz, liste.verband.name) }) { Text("In den Kalender") }
            OutlinedButton(onClick = { teilen(context, fz) }) { Text("Teilen") }
        }
        liste.verband.datenschutz?.let { TextButton(onClick = { oeffnen(context, it) }) { Text("Datenschutzerklärung des Veranstalters") } }
        liste.verband.reisebedingungen?.let { TextButton(onClick = { oeffnen(context, it) }) { Text("Teilnahmebedingungen") } }
    }
}

@Composable
fun AnmeldenSeite(eintrag: Regeln.Eintrag?, stand: Stand, mitarbeiter: Boolean, zuPersonNeu: () -> Unit, zurueck: () -> Unit) {
    val context = LocalContext.current
    if (eintrag == null) {
        Seite { Leise("Diese Freizeit wurde nicht gefunden."); OutlinedButton(onClick = zurueck) { Text("Zurück") } }
        return
    }
    val (_, liste, fz) = eintrag
    if (stand.personen.isEmpty()) {
        Seite {
            Hinweis("Lege zuerst unter „Personen“ die Person an, die angemeldet werden soll.")
            Button(onClick = zuPersonNeu) { Text("Person anlegen") }
        }
        return
    }
    val sortiert = stand.personen.sortedByDescending { Regeln.altersPassend(it, fz) }
    val vorwahl = sortiert.firstOrNull { it.id == stand.filter.person && Regeln.altersPassend(it, fz) } ?: sortiert.first()
    var gewaehlt by remember { mutableStateOf(vorwahl.id) }
    val person = stand.personen.firstOrNull { it.id == gewaehlt } ?: vorwahl
    var hinweis by remember(gewaehlt) { mutableStateOf(Regeln.zusatzHinweis(person, stand.haushalt, fz)) }
    var code by remember { mutableStateOf("") }

    Seite {
        Text(fz.titel + " · " + Regeln.zeitraumText(fz), fontWeight = FontWeight.SemiBold)
        Ueberschrift(if (mitarbeiter) "Wer meldet sich als Mitarbeiter an?" else "Wen möchtest du anmelden?")
        for (p in sortiert) {
            val alter = Regeln.alterAm(p.geburtsdatum, Regeln.datum(fz.beginn))
            Row(verticalAlignment = Alignment.CenterVertically) {
                RadioButton(selected = p.id == gewaehlt, onClick = { gewaehlt = p.id })
                Text(p.name + (alter?.let { " ($it Jahre bei Beginn)" } ?: ""))
                if (!mitarbeiter && !Regeln.altersPassend(p, fz)) Marke("Alter passt nicht", warnung = true)
            }
        }
        if (mitarbeiter) {
            OutlinedTextField(
                value = code, onValueChange = { code = it.take(20) },
                label = { Text("Code der Mitarbeiteranmeldung (von der Freizeitleitung)") },
                singleLine = true,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Characters),
                modifier = Modifier.fillMaxWidth())
        }
        Feld("Hinweis an den Veranstalter (Feld „Hinweise, Sonstiges“)", hinweis, { hinweis = it },
            maxLaenge = Regeln.HINWEIS_MAX, zeilen = 3)
        Leise("${hinweis.length} von ${Regeln.HINWEIS_MAX} Zeichen")
        Hinweis("Mit „Weiter“ öffnet sich die Anmeldeseite des Veranstalters (${liste.verband.name}). " +
            "Die Angaben der gewählten Person werden dorthin übertragen und stehen im Formular. " +
            "Dort prüfst du sie und schickst die Anmeldung ab.")
        Button(onClick = {
            val werte = Regeln.formularWerte(fz, person, stand.haushalt, hinweis, mitarbeiter, code)
            AnmeldeActivity.starten(context, fz.anmeldung, werte)
        }) { Text("Weiter zur Anmeldeseite") }
        OutlinedButton(onClick = zurueck) { Text("Zurück") }
    }
}

fun oeffnen(context: Context, adresse: String) {
    try {
        context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(adresse)))
    } catch (e: ActivityNotFoundException) {
        Toast.makeText(context, "Kein Browser gefunden.", Toast.LENGTH_SHORT).show()
    }
}

private fun kalender(context: Context, fz: Freizeit, veranstalter: String) {
    val zone = ZoneId.systemDefault()
    val beginn = Regeln.datum(fz.beginn) ?: return
    val ende = (Regeln.datum(fz.ende) ?: beginn).plusDays(1)
    val intent = Intent(Intent.ACTION_INSERT, CalendarContract.Events.CONTENT_URI)
        .putExtra(CalendarContract.Events.TITLE, fz.titel)
        .putExtra(CalendarContract.Events.EVENT_LOCATION, listOfNotNull(fz.ort, fz.land).joinToString(", "))
        .putExtra(CalendarContract.Events.DESCRIPTION, listOfNotNull(fz.beschreibung, veranstalter, fz.anmeldung).joinToString("\n"))
        .putExtra(CalendarContract.EXTRA_EVENT_ALL_DAY, true)
        .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, beginn.atStartOfDay(zone).toInstant().toEpochMilli())
        .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, ende.atStartOfDay(zone).toInstant().toEpochMilli())
    try {
        context.startActivity(intent)
    } catch (e: ActivityNotFoundException) {
        Toast.makeText(context, "Keine Kalender-App gefunden.", Toast.LENGTH_SHORT).show()
    }
}

private fun teilen(context: Context, fz: Freizeit) {
    val text = "${fz.titel} (${Regeln.zeitraumText(fz)}) ${fz.anmeldungExtern ?: fz.anmeldung}"
    val intent = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
    context.startActivity(Intent.createChooser(intent, "Freizeit teilen"))
}
