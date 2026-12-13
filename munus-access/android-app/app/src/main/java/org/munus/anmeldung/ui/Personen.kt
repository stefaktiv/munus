package org.munus.anmeldung.ui

import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import org.munus.anmeldung.AppZustand
import org.munus.anmeldung.logik.Haushalt
import org.munus.anmeldung.logik.Person
import org.munus.anmeldung.logik.Regeln
import org.munus.anmeldung.logik.Stand
import java.time.LocalDate
import java.util.UUID

@Composable
fun PersonenSeite(stand: Stand, zuHaushalt: () -> Unit, zuPerson: (String) -> Unit) {
    val h = stand.haushalt
    Seite {
        Leise("Alle Angaben werden nur auf diesem Gerät gespeichert.")
        Karte(onClick = zuHaushalt) {
            Text("Haushalt", fontWeight = FontWeight.SemiBold)
            val adresse = listOf(listOf(h.strasse, h.hausnummer + h.buchstabe).filter { it.isNotBlank() }.joinToString(" "),
                listOf(h.plz, h.ort).filter { it.isNotBlank() }.joinToString(" ")).filter { it.isNotBlank() }.joinToString(", ")
            Leise(adresse.ifEmpty { "Anschrift, Kontakt, Erziehungsberechtigte und Notfallkontakt eintragen" })
        }
        Ueberschrift("Personen")
        if (stand.personen.isEmpty()) Leise("Noch keine Personen gespeichert.")
        for (p in stand.personen) {
            Karte(onClick = { zuPerson(p.id) }) {
                Text(p.name, fontWeight = FontWeight.SemiBold)
                if (p.geburtsdatum.isNotEmpty()) {
                    Leise("geboren am ${Regeln.datumText(p.geburtsdatum)} · ${Regeln.alterAm(p.geburtsdatum, LocalDate.now())} Jahre")
                }
            }
        }
        Button(onClick = { zuPerson("neu") }) { Text("Person hinzufügen") }
    }
}

/** Gemeinsame Felder für Anschrift und Kontakt; [werte] wird direkt geändert */
private class Felder(start: Map<String, String>) {
    val werte = androidx.compose.runtime.mutableStateMapOf<String, String>().apply { putAll(start) }
    operator fun get(name: String) = werte[name] ?: ""
}

@Composable
private fun AdressFelder(f: Felder) {
    Paar({ m -> Feld("Straße", f["strasse"], { f.werte["strasse"] = it }, m) },
        { m -> Feld("Nr.", f["hausnummer"], { f.werte["hausnummer"] = it }, m, KeyboardType.Number, 5) }, gewichtLinks = 2.5f)
    Paar({ m -> Feld("Buchstabe", f["buchstabe"], { f.werte["buchstabe"] = it }, m, maxLaenge = 1) },
        { m -> Feld("Adresszusatz", f["zusatz"], { f.werte["zusatz"] = it }, m) })
    Paar({ m -> Feld("PLZ", f["plz"], { f.werte["plz"] = it }, m, KeyboardType.Number, 10) },
        { m -> Feld("Ort", f["ort"], { f.werte["ort"] = it }, m) }, gewichtLinks = 0.7f)
}

@Composable
private fun KontaktFelder(f: Felder) {
    Feld("E-Mail", f["email"], { f.werte["email"] = it.trim() }, tastatur = KeyboardType.Email, maxLaenge = 100)
    Paar({ m -> Feld("Telefon Vorwahl", f["tel_vorwahl"], { f.werte["tel_vorwahl"] = it }, m, KeyboardType.Phone, 6) },
        { m -> Feld("Telefon Rufnummer", f["tel_nummer"], { f.werte["tel_nummer"] = it }, m, KeyboardType.Phone, 10) })
    Paar({ m -> Feld("Handy Vorwahl", f["handy_vorwahl"], { f.werte["handy_vorwahl"] = it }, m, KeyboardType.Phone, 6) },
        { m -> Feld("Handy Rufnummer", f["handy_nummer"], { f.werte["handy_nummer"] = it }, m, KeyboardType.Phone, 10) })
}

private fun pruefWerte(f: Felder): Map<String, String> = mapOf(
    "Straße" to f["strasse"], "Hausnummer" to f["hausnummer"], "Buchstabe" to f["buchstabe"], "Adresszusatz" to f["zusatz"],
    "PLZ" to f["plz"], "Ort" to f["ort"], "E-Mail" to f["email"],
    "Telefon Vorwahl" to f["tel_vorwahl"], "Telefon Rufnummer" to f["tel_nummer"],
    "Handy Vorwahl" to f["handy_vorwahl"], "Handy Rufnummer" to f["handy_nummer"],
    "Notfallkontakt Name" to f["notfall_name"], "Notfallkontakt Telefon" to f["notfall_tel"],
)

@Composable
fun HaushaltSeite(zustand: AppZustand, h: Haushalt, fertig: () -> Unit) {
    val f = remember {
        Felder(mapOf("strasse" to h.strasse, "hausnummer" to h.hausnummer, "buchstabe" to h.buchstabe, "zusatz" to h.zusatz,
            "plz" to h.plz, "ort" to h.ort, "email" to h.email, "tel_vorwahl" to h.telVorwahl, "tel_nummer" to h.telNummer,
            "handy_vorwahl" to h.handyVorwahl, "handy_nummer" to h.handyNummer, "erz1_name" to h.erz1Name, "erz1_tel" to h.erz1Tel,
            "erz2_name" to h.erz2Name, "erz2_tel" to h.erz2Tel, "notfall_name" to h.notfallName, "notfall_tel" to h.notfallTel))
    }
    var fehler by remember { mutableStateOf(emptyList<String>()) }
    Seite {
        if (fehler.isNotEmpty()) Hinweis(fehler.joinToString("\n"), fehler = true)
        Leise("Diese Angaben gelten für alle Personen, soweit bei einer Person nichts anderes eingetragen ist.")
        Ueberschrift("Anschrift"); AdressFelder(f)
        Ueberschrift("Kontakt"); KontaktFelder(f)
        Ueberschrift("Erziehungsberechtigte")
        Leise("Wird bei Freizeiten für minderjährige Teilnehmer im Hinweisfeld mitgeschickt.")
        Paar({ m -> Feld("Name", f["erz1_name"], { f.werte["erz1_name"] = it }, m) },
            { m -> Feld("Telefon", f["erz1_tel"], { f.werte["erz1_tel"] = it }, m, KeyboardType.Phone, 30) })
        Paar({ m -> Feld("Name", f["erz2_name"], { f.werte["erz2_name"] = it }, m) },
            { m -> Feld("Telefon", f["erz2_tel"], { f.werte["erz2_tel"] = it }, m, KeyboardType.Phone, 30) })
        Ueberschrift("Notfallkontakt während der Freizeit")
        Paar({ m -> Feld("Name", f["notfall_name"], { f.werte["notfall_name"] = it }, m) },
            { m -> Feld("Telefon", f["notfall_tel"], { f.werte["notfall_tel"] = it }, m, KeyboardType.Phone, 30) })
        Button(onClick = {
            fehler = Regeln.pruefen(pruefWerte(f) + mapOf("Erziehungsberechtigte" to f["erz1_name"] + f["erz2_name"] + f["erz1_tel"] + f["erz2_tel"]))
            if (fehler.isEmpty()) {
                zustand.haushaltSpeichern(Haushalt(
                    strasse = f["strasse"].trim(), hausnummer = f["hausnummer"].trim(), buchstabe = f["buchstabe"].trim(),
                    zusatz = f["zusatz"].trim(), plz = f["plz"].trim(), ort = f["ort"].trim(), email = f["email"].trim(),
                    telVorwahl = f["tel_vorwahl"].trim(), telNummer = f["tel_nummer"].trim(),
                    handyVorwahl = f["handy_vorwahl"].trim(), handyNummer = f["handy_nummer"].trim(),
                    erz1Name = f["erz1_name"].trim(), erz1Tel = f["erz1_tel"].trim(), erz2Name = f["erz2_name"].trim(),
                    erz2Tel = f["erz2_tel"].trim(), notfallName = f["notfall_name"].trim(), notfallTel = f["notfall_tel"].trim()))
                fertig()
            }
        }) { Text("Speichern") }
        OutlinedButton(onClick = fertig) { Text("Abbrechen") }
    }
}

@Composable
fun PersonSeite(zustand: AppZustand, stand: Stand, id: String, fertig: () -> Unit) {
    val alt = stand.personen.find { it.id == id }
    val neu = alt == null
    val p = alt ?: Person(id = UUID.randomUUID().toString(), nachname = stand.personen.firstOrNull()?.nachname ?: "")
    val f = remember(id) {
        Felder(mapOf("vorname" to p.vorname, "nachname" to p.nachname, "geburtsdatum" to p.geburtsdatum,
            "geschlecht" to p.geschlecht, "religion" to p.religion,
            "strasse" to p.strasse, "hausnummer" to p.hausnummer, "buchstabe" to p.buchstabe, "zusatz" to p.zusatz,
            "plz" to p.plz, "ort" to p.ort, "email" to p.email, "tel_vorwahl" to p.telVorwahl, "tel_nummer" to p.telNummer,
            "handy_vorwahl" to p.handyVorwahl, "handy_nummer" to p.handyNummer,
            "notfall_name" to p.notfallName, "notfall_tel" to p.notfallTel))
    }
    var eigeneAdresse by remember(id) { mutableStateOf(p.eigeneAdresse) }
    var fehler by remember { mutableStateOf(emptyList<String>()) }
    var loeschenFragen by remember { mutableStateOf(false) }
    val religionen = zustand.religionen()

    Seite {
        if (fehler.isNotEmpty()) Hinweis(fehler.joinToString("\n"), fehler = true)
        Paar({ m -> Feld("Vorname", f["vorname"], { f.werte["vorname"] = it }, m) },
            { m -> Feld("Nachname", f["nachname"], { f.werte["nachname"] = it }, m) })
        DatumFeld("Geburtsdatum", f["geburtsdatum"], { f.werte["geburtsdatum"] = it })
        Auswahl("Geschlecht", f["geschlecht"], listOf("" to "bitte wählen", "männlich" to "männlich", "weiblich" to "weiblich")) {
            f.werte["geschlecht"] = it
        }
        if (religionen.isNotEmpty()) {
            Auswahl("Religion / Gemeinde", f["religion"], listOf("" to "keine Angabe") + religionen.map { it to it }) { f.werte["religion"] = it }
        } else {
            Feld("Religion / Gemeinde", f["religion"], { f.werte["religion"] = it })
        }
        Ueberschrift("Abweichende Angaben")
        Leise("Leere Felder werden aus dem Haushalt übernommen.")
        Haken("andere Anschrift als der Haushalt", eigeneAdresse) { eigeneAdresse = it }
        if (eigeneAdresse) AdressFelder(f)
        KontaktFelder(f)
        Paar({ m -> Feld("Notfallkontakt Name", f["notfall_name"], { f.werte["notfall_name"] = it }, m) },
            { m -> Feld("Notfallkontakt Telefon", f["notfall_tel"], { f.werte["notfall_tel"] = it }, m, KeyboardType.Phone, 30) })

        Button(onClick = {
            val pruef = pruefWerte(f).filterKeys { eigeneAdresse || it !in setOf("Straße", "Hausnummer", "Buchstabe", "Adresszusatz", "PLZ", "Ort") } +
                mapOf("Vorname" to f["vorname"], "Nachname" to f["nachname"], "Geburtsdatum" to f["geburtsdatum"])
            fehler = Regeln.pruefen(pruef, setOf("Vorname", "Nachname", "Geburtsdatum"))
            if (fehler.isEmpty()) {
                fun w(n: String) = if (eigeneAdresse) f[n].trim() else ""
                zustand.personSpeichern(Person(
                    id = p.id, vorname = f["vorname"].trim(), nachname = f["nachname"].trim(), geburtsdatum = f["geburtsdatum"],
                    geschlecht = f["geschlecht"], religion = f["religion"].trim(), eigeneAdresse = eigeneAdresse,
                    strasse = w("strasse"), hausnummer = w("hausnummer"), buchstabe = w("buchstabe"), zusatz = w("zusatz"),
                    plz = w("plz"), ort = w("ort"), email = f["email"].trim(),
                    telVorwahl = f["tel_vorwahl"].trim(), telNummer = f["tel_nummer"].trim(),
                    handyVorwahl = f["handy_vorwahl"].trim(), handyNummer = f["handy_nummer"].trim(),
                    notfallName = f["notfall_name"].trim(), notfallTel = f["notfall_tel"].trim()))
                fertig()
            }
        }) { Text("Speichern") }
        OutlinedButton(onClick = fertig) { Text("Abbrechen") }
        if (!neu) {
            OutlinedButton(onClick = { loeschenFragen = true },
                colors = ButtonDefaults.outlinedButtonColors(contentColor = MaterialTheme.colorScheme.error)) { Text("Löschen") }
        }
    }
    if (loeschenFragen) {
        AlertDialog(
            onDismissRequest = { loeschenFragen = false },
            title = { Text("Person löschen?") },
            text = { Text("${p.name} wird von diesem Gerät gelöscht.") },
            confirmButton = { TextButton(onClick = { zustand.personLoeschen(p.id); loeschenFragen = false; fertig() }) { Text("Löschen") } },
            dismissButton = { TextButton(onClick = { loeschenFragen = false }) { Text("Abbrechen") } })
    }
}
