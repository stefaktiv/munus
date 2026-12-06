package org.munus.anmeldung.ui

import android.content.Context
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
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
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import org.munus.anmeldung.AppZustand
import org.munus.anmeldung.BuildConfig
import org.munus.anmeldung.VerbaendeZustand
import org.munus.anmeldung.logik.Stand
import java.time.LocalDate

@Composable
fun VerbaendeSeite(zustand: AppZustand, stand: Stand, verbaende: VerbaendeZustand, zuFreizeiten: () -> Unit) {
    LaunchedEffect(Unit) { zustand.verbandslisteLaden() }
    Seite {
        when (verbaende) {
            VerbaendeZustand.Laedt -> Column(Modifier.fillMaxWidth().padding(24.dp)) {
                CircularProgressIndicator(); Leise("Verbandsliste wird geladen …")
            }
            VerbaendeZustand.Fehler -> {
                Hinweis("Die Verbandsliste konnte nicht geladen werden. Bitte prüfe die Internetverbindung.", fehler = true)
                Button(onClick = { zustand.verbandslisteLaden() }) { Text("Erneut versuchen") }
            }
            is VerbaendeZustand.Fertig -> {
                Leise("Wähle die Verbände, deren Freizeiten angezeigt werden sollen.")
                val gemerkt = stand.verbaende.map { it.id }.toSet()
                for (v in verbaende.verbaende) {
                    Karte {
                        Haken(v.name + (v.art?.let { " · $it" } ?: ""), v.id in gemerkt) { zustand.verbandUmschalten(v, it) }
                    }
                }
                Button(onClick = zuFreizeiten) { Text("Freizeiten anzeigen") }
            }
        }
    }
}

@Composable
fun MehrSeite(zustand: AppZustand) {
    val context = LocalContext.current
    var loeschenFragen by remember { mutableStateOf(false) }

    val speichern = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/json")) { uri: Uri? ->
        if (uri != null) schreiben(context, uri, zustand.sicherungText())
    }
    val einlesen = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri: Uri? ->
        if (uri != null) {
            val text = runCatching { context.contentResolver.openInputStream(uri)?.use { it.readBytes().toString(Charsets.UTF_8) } }.getOrNull()
            val ok = text != null && zustand.sicherungEinlesen(text)
            Toast.makeText(context, if (ok) "Sicherung eingelesen." else "Die Datei ist keine gültige Sicherung dieser App.", Toast.LENGTH_LONG).show()
        }
    }

    Seite {
        Ueberschrift("Datensicherung")
        Text("Die Angaben liegen nur auf diesem Gerät. Für einen Gerätewechsel kannst du sie als Datei sichern und auf dem " +
            "neuen Gerät wieder einlesen (auch in der Web-App). Bewahre die Datei sicher auf; sie enthält persönliche Angaben.")
        Button(onClick = { speichern.launch("munus-freizeitanmeldung-${LocalDate.now()}.json") }) { Text("Sicherung speichern") }
        OutlinedButton(onClick = { einlesen.launch(arrayOf("application/json", "text/plain", "application/octet-stream")) }) { Text("Sicherung einlesen") }

        Ueberschrift("Datenschutz")
        Text("Diese App speichert alle Angaben ausschließlich auf diesem Gerät. Es gibt kein Benutzerkonto, und die Angaben " +
            "werden nicht an den Herausgeber der App übertragen. Eine automatische Cloud-Sicherung ist ausgeschaltet.")
        Text("Geladen werden nur die öffentlichen Freizeit- und Verbandslisten. Erst wenn du bei einer Freizeit auf " +
            "„Weiter zur Anmeldeseite“ tippst, werden die Angaben der gewählten Person an die Anmeldeseite des jeweiligen " +
            "Verbands übertragen. Was dort mit den Angaben geschieht, regelt die Datenschutzerklärung dieses Verbands.")
        OutlinedButton(onClick = { loeschenFragen = true },
            colors = ButtonDefaults.outlinedButtonColors(contentColor = MaterialTheme.colorScheme.error)) { Text("Alle Angaben löschen") }

        Ueberschrift("Über diese App")
        Text("Munus Freizeitanmeldung, Version ${BuildConfig.VERSION_NAME}. Teil von Munus, der offenen Gemeindedatenbank.",
            fontWeight = FontWeight.Normal)
    }

    if (loeschenFragen) {
        AlertDialog(
            onDismissRequest = { loeschenFragen = false },
            title = { Text("Alle Angaben löschen?") },
            text = { Text("Alle Personen, Einstellungen und gespeicherten Listen werden von diesem Gerät gelöscht.") },
            confirmButton = { TextButton(onClick = { zustand.allesLoeschen(); loeschenFragen = false }) { Text("Löschen") } },
            dismissButton = { TextButton(onClick = { loeschenFragen = false }) { Text("Abbrechen") } })
    }
}

private fun schreiben(context: Context, uri: Uri, text: String) {
    val ok = runCatching {
        context.contentResolver.openOutputStream(uri, "wt")?.use { it.write(text.toByteArray(Charsets.UTF_8)) } != null
    }.getOrDefault(false)
    Toast.makeText(context, if (ok) "Sicherung gespeichert." else "Die Sicherung konnte nicht gespeichert werden.", Toast.LENGTH_LONG).show()
}
