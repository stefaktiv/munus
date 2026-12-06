package org.munus.anmeldung.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.DatePicker
import androidx.compose.material3.DatePickerDialog
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.MenuAnchorType
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberDatePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import org.munus.anmeldung.logik.Regeln
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneOffset

/** Scrollbarer Seiteninhalt mit Rand */
@Composable
fun Seite(modifier: Modifier = Modifier, inhalt: @Composable ColumnScope.() -> Unit) {
    Column(
        modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
        content = inhalt,
    )
}

@Composable
fun Ueberschrift(text: String) {
    Text(text, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold,
        modifier = Modifier.padding(top = 12.dp))
}

@Composable
fun Leise(text: String) {
    Text(text, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
}

@Composable
fun Hinweis(text: String, fehler: Boolean = false) {
    Surface(
        color = if (fehler) MaterialTheme.colorScheme.errorContainer else MaterialTheme.colorScheme.secondaryContainer,
        shape = MaterialTheme.shapes.medium,
        modifier = Modifier.fillMaxWidth(),
    ) {
        Text(text, modifier = Modifier.padding(12.dp),
            color = if (fehler) MaterialTheme.colorScheme.onErrorContainer else MaterialTheme.colorScheme.onSecondaryContainer)
    }
}

@Composable
fun Karte(onClick: (() -> Unit)? = null, inhalt: @Composable ColumnScope.() -> Unit) {
    val farben = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface)
    val rand = CardDefaults.outlinedCardBorder()
    if (onClick != null) {
        Card(onClick = onClick, colors = farben, border = rand, modifier = Modifier.fillMaxWidth()) {
            Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(2.dp), content = inhalt)
        }
    } else {
        Card(colors = farben, border = rand, modifier = Modifier.fillMaxWidth()) {
            Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(2.dp), content = inhalt)
        }
    }
}

@Composable
fun Marke(text: String, warnung: Boolean = false) {
    Surface(
        color = if (warnung) MaterialTheme.colorScheme.errorContainer else MaterialTheme.colorScheme.secondaryContainer,
        shape = MaterialTheme.shapes.extraLarge,
    ) {
        Text(text, style = MaterialTheme.typography.labelMedium, modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp),
            color = if (warnung) MaterialTheme.colorScheme.onErrorContainer else MaterialTheme.colorScheme.onSecondaryContainer)
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun Reihe(inhalt: @Composable () -> Unit) {
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) { inhalt() }
}

@Composable
fun Feld(
    beschriftung: String,
    wert: String,
    onWert: (String) -> Unit,
    modifier: Modifier = Modifier.fillMaxWidth(),
    tastatur: KeyboardType = KeyboardType.Text,
    maxLaenge: Int = 100,
    zeilen: Int = 1,
) {
    OutlinedTextField(
        value = wert,
        onValueChange = { onWert(it.take(maxLaenge)) },
        label = { Text(beschriftung) },
        singleLine = zeilen == 1,
        minLines = zeilen,
        keyboardOptions = KeyboardOptions(keyboardType = tastatur),
        modifier = modifier,
    )
}

/** Zwei Felder nebeneinander */
@Composable
fun Paar(links: @Composable (Modifier) -> Unit, rechts: @Composable (Modifier) -> Unit, gewichtLinks: Float = 1f) {
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
        links(Modifier.weight(gewichtLinks))
        rechts(Modifier.weight(1f))
    }
}

/** Datum als TT.MM.JJJJ eingeben oder aus dem Kalender wählen; gespeichert wird JJJJ-MM-TT */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DatumFeld(beschriftung: String, iso: String, onIso: (String) -> Unit, modifier: Modifier = Modifier.fillMaxWidth()) {
    var text by remember { mutableStateOf(Regeln.datumText(iso)) }
    var kalender by remember { mutableStateOf(false) }
    OutlinedTextField(
        value = text,
        onValueChange = { neu ->
            text = neu.take(10)
            onIso(Regeln.datumEinlesen(text))
        },
        label = { Text(beschriftung) },
        placeholder = { Text("TT.MM.JJJJ") },
        singleLine = true,
        isError = text.isNotEmpty() && Regeln.datumEinlesen(text).isEmpty(),
        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Text),
        trailingIcon = {
            IconButton(onClick = { kalender = true }) { Icon(Icons.Default.DateRange, contentDescription = "Kalender öffnen") }
        },
        modifier = modifier,
    )
    if (kalender) {
        val start = Regeln.datum(iso)?.atStartOfDay(ZoneOffset.UTC)?.toInstant()?.toEpochMilli()
        val zustand = rememberDatePickerState(initialSelectedDateMillis = start)
        DatePickerDialog(
            onDismissRequest = { kalender = false },
            confirmButton = {
                TextButton(onClick = {
                    zustand.selectedDateMillis?.let { ms ->
                        val d: LocalDate = Instant.ofEpochMilli(ms).atZone(ZoneOffset.UTC).toLocalDate()
                        text = Regeln.datumText(d.toString())
                        onIso(d.toString())
                    }
                    kalender = false
                }) { Text("Übernehmen") }
            },
            dismissButton = { TextButton(onClick = { kalender = false }) { Text("Abbrechen") } },
        ) { DatePicker(state = zustand) }
    }
}

/** Auswahlliste; [optionen]: Wert zu angezeigtem Text */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun Auswahl(beschriftung: String, wert: String, optionen: List<Pair<String, String>>,
            modifier: Modifier = Modifier.fillMaxWidth(), onWert: (String) -> Unit) {
    var offen by remember { mutableStateOf(false) }
    ExposedDropdownMenuBox(expanded = offen, onExpandedChange = { offen = it }, modifier = modifier) {
        OutlinedTextField(
            value = optionen.firstOrNull { it.first == wert }?.second ?: wert,
            onValueChange = {},
            readOnly = true,
            label = { Text(beschriftung) },
            trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = offen) },
            modifier = Modifier.menuAnchor(MenuAnchorType.PrimaryNotEditable).fillMaxWidth(),
        )
        ExposedDropdownMenu(expanded = offen, onDismissRequest = { offen = false }) {
            for ((w, t) in optionen) {
                DropdownMenuItem(text = { Text(t) }, onClick = { onWert(w); offen = false })
            }
        }
    }
}
