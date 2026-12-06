package org.munus.anmeldung.logik

import java.text.NumberFormat
import java.time.LocalDate
import java.time.OffsetDateTime
import java.time.Period
import java.time.format.DateTimeFormatter
import java.util.Locale

/*
 * Fachliche Regeln der App, ohne Android-Abhängigkeiten (Unit-Tests in src/test).
 * Sie entsprechen der PWA (web-online/app/app.js) und docs/app.md.
 */
object Regeln {

    /** Höchstlänge des Hinweisfelds im Anmeldeformular (Spalte in Munus: 250 Zeichen) */
    const val HINWEIS_MAX = 250

    /** Zeichen, die das Anmeldeformular nicht annimmt (MUNUS_VERBOTENE_ZEICHEN), dazu Zeilenumbrüche */
    private val VERBOTEN = Regex("[&=§!%?<>\\r\\n]")
    private val VERBOTEN_EINGABE = Regex("[&=§!%?<>]")

    private val DATUM = DateTimeFormatter.ofPattern("dd.MM.yyyy", Locale.GERMANY)

    fun datum(text: String?): LocalDate? =
        text?.takeIf { it.length >= 10 }?.let { runCatching { LocalDate.parse(it.substring(0, 10)) }.getOrNull() }

    fun datumText(text: String?): String = datum(text)?.format(DATUM) ?: ""

    fun zeitraumText(fz: Freizeit): String =
        if (fz.ende.isNullOrEmpty() || fz.ende == fz.beginn) datumText(fz.beginn)
        else datumText(fz.beginn) + " – " + datumText(fz.ende)

    fun preisText(betrag: Double): String = NumberFormat.getCurrencyInstance(Locale.GERMANY).format(betrag)

    /** Alter in ganzen Jahren am Stichtag, null ohne gültiges Geburtsdatum */
    fun alterAm(geburtsdatum: String?, stichtag: LocalDate?): Int? {
        val g = datum(geburtsdatum) ?: return null
        val s = stichtag ?: return null
        return Period.between(g, s).years
    }

    /** Höchstalter 99 bedeutet „ohne Obergrenze“ */
    private fun obergrenze(fz: Freizeit): Int? = fz.alterMax?.takeIf { it < 99 }

    fun altersText(fz: Freizeit): String {
        val min = fz.alterMin?.takeIf { it > 0 }
        val max = obergrenze(fz)
        return when {
            min != null && max != null -> "$min bis $max Jahre"
            min != null -> "ab $min Jahren"
            max != null -> "bis $max Jahre"
            else -> ""
        }
    }

    /** Passt die Person vom Alter her? Maßgeblich ist das Alter am ersten Tag der Freizeit. */
    fun altersPassend(person: Person, fz: Freizeit): Boolean {
        val alter = alterAm(person.geburtsdatum, datum(fz.beginn)) ?: return true
        val min = fz.alterMin?.takeIf { it > 0 }
        val max = obergrenze(fz)
        if (min != null && alter < min) return false
        if (max != null && alter > max) return false
        return true
    }

    fun anmeldeschlussVorbei(fz: Freizeit, jetzt: OffsetDateTime = OffsetDateTime.now()): Boolean =
        fz.anmeldeschluss?.let { runCatching { OffsetDateTime.parse(it).isBefore(jetzt) }.getOrDefault(false) } ?: false

    /** Text für das Hinweisfeld bereinigen: keine Zeichen, die das Formular ablehnt */
    fun bereinigen(text: String?): String =
        (text ?: "").replace(VERBOTEN, " ").replace(Regex("\\s+"), " ").trim()

    /** Angaben einer Person, ergänzt um die Angaben des Haushalts */
    data class Angaben(
        val nachname: String, val vorname: String, val geburtsdatum: String, val geschlecht: String, val religion: String,
        val strasse: String, val hausnummer: String, val buchstabe: String, val zusatz: String, val plz: String, val ort: String,
        val email: String, val telVorwahl: String, val telNummer: String, val handyVorwahl: String, val handyNummer: String,
        val notfallName: String, val notfallTel: String,
    )

    fun angaben(p: Person, h: Haushalt): Angaben {
        val eigene = p.eigeneAdresse
        return Angaben(
            nachname = p.nachname, vorname = p.vorname, geburtsdatum = p.geburtsdatum,
            geschlecht = p.geschlecht, religion = p.religion,
            strasse = if (eigene) p.strasse else h.strasse,
            hausnummer = if (eigene) p.hausnummer else h.hausnummer,
            buchstabe = if (eigene) p.buchstabe else h.buchstabe,
            zusatz = if (eigene) p.zusatz else h.zusatz,
            plz = if (eigene) p.plz else h.plz,
            ort = if (eigene) p.ort else h.ort,
            email = p.email.ifEmpty { h.email },
            telVorwahl = if (p.telNummer.isNotEmpty()) p.telVorwahl else h.telVorwahl,
            telNummer = p.telNummer.ifEmpty { h.telNummer },
            handyVorwahl = if (p.handyNummer.isNotEmpty()) p.handyVorwahl else h.handyVorwahl,
            handyNummer = p.handyNummer.ifEmpty { h.handyNummer },
            notfallName = p.notfallName.ifEmpty { h.notfallName },
            notfallTel = if (p.notfallName.isNotEmpty()) p.notfallTel else h.notfallTel,
        )
    }

    /**
     * Vorschlag für das Hinweisfeld: Notfallkontakt und – bei Minderjährigen am Beginn
     * der Freizeit – die Erziehungsberechtigten. Nur bei Freizeiten mit „zusatzangaben“.
     */
    fun zusatzHinweis(p: Person, h: Haushalt, fz: Freizeit): String {
        if (!fz.zusatzangaben) return ""
        val a = angaben(p, h)
        fun kontakt(name: String, tel: String) = bereinigen(listOf(name, tel).filter { it.isNotBlank() }.joinToString(", "))
        val teile = mutableListOf<String>()
        if (a.notfallName.isNotBlank() || a.notfallTel.isNotBlank()) teile += "Notfallkontakt: " + kontakt(a.notfallName, a.notfallTel)
        val alter = alterAm(p.geburtsdatum, datum(fz.beginn))
        if (alter != null && alter < 18) {
            val erz = listOf(kontakt(h.erz1Name, h.erz1Tel), kontakt(h.erz2Name, h.erz2Tel)).filter { it.isNotEmpty() }
            if (erz.isNotEmpty()) teile += "Erziehungsberechtigt: " + erz.joinToString("; ")
        }
        return bereinigen(teile.joinToString(" / ")).take(HINWEIS_MAX)
    }

    /** Felder, die per POST an formular.php gehen (Namen wie in docs/app.md); leere Werte entfallen */
    fun formularWerte(fz: Freizeit, p: Person, h: Haushalt, hinweis: String, mitarbeiter: Boolean, code: String): List<Pair<String, String>> {
        val a = angaben(p, h)
        val werte = mutableListOf(
            "fz" to fz.id.toString(), "qi" to "App",
            "PNN" to a.nachname, "PVN" to a.vorname, "PGT" to a.geburtsdatum.replace("-", ""),
            "PGS" to a.geschlecht, "PRL" to a.religion,
            "AST" to a.strasse, "ANR" to a.hausnummer, "ABS" to a.buchstabe, "AZS" to a.zusatz,
            "APL" to a.plz, "AOR" to a.ort, "EMA" to a.email,
            "TVW" to a.telVorwahl, "TRN" to a.telNummer, "HVW" to a.handyVorwahl, "HRN" to a.handyNummer,
            "HIN" to bereinigen(hinweis).take(HINWEIS_MAX),
        )
        if (mitarbeiter) {
            werte += "sp" to "ma"
            werte += "mc" to code
        }
        return werte.map { (k, v) -> k to v.replace(Regex("[\\r\\n]+"), " ").trim() }.filter { it.second.isNotEmpty() }
    }

    /** Eine Freizeit mit dem Verband, aus dessen Liste sie stammt */
    data class Eintrag(val verband: GemerkterVerband, val liste: Freizeitliste, val fz: Freizeit)

    fun filtern(eintraege: List<Eintrag>, f: Filter, person: Person?, heute: LocalDate = LocalDate.now(),
                jetzt: OffsetDateTime = OffsetDateTime.now()): List<Eintrag> {
        val suche = f.suche.trim().lowercase(Locale.GERMANY)
        return eintraege.filter { (_, _, fz) ->
            val anmeldbar = if (f.mitarbeiter) fz.mitarbeiteranmeldung else fz.teilnehmeranmeldung || fz.anmeldungExtern != null
            anmeldbar &&
                (person == null || f.mitarbeiter || altersPassend(person, fz)) &&
                (f.arten.isEmpty() || fz.art.wert in f.arten) &&
                (f.von.isEmpty() || fz.beginn >= f.von) &&
                (f.bis.isEmpty() || fz.beginn <= f.bis) &&
                (f.abgelaufen || !anmeldeschlussVorbei(fz, jetzt)) &&
                (datum(fz.beginn)?.let { !it.isBefore(heute) } ?: true) &&
                (suche.isEmpty() || listOfNotNull(fz.titel, fz.untertitel, fz.ort, fz.land, fz.beschreibung, fz.leitung)
                    .joinToString(" ").lowercase(Locale.GERMANY).contains(suche))
        }.sortedWith(compareBy({ it.fz.beginn }, { it.fz.titel }))
    }

    /**
     * Prüfungen wie im Anmeldeformular, damit dort keine Fehler auftreten.
     * [felder]: Beschriftung zu Wert; [pflicht]: Beschriftungen der Pflichtfelder.
     */
    fun pruefen(felder: Map<String, String>, pflicht: Set<String> = emptySet()): List<String> {
        val fehler = linkedSetOf<String>()
        for (name in pflicht) if (felder[name].isNullOrBlank()) fehler += "Bitte „$name“ angeben."
        for ((name, wert) in felder) {
            if (VERBOTEN_EINGABE.containsMatchIn(wert)) fehler += "„$name“ enthält ein Zeichen, das das Anmeldeformular nicht annimmt (& = § ! % ? < >)."
        }
        felder["Hausnummer"]?.let { if (it.isNotEmpty() && !it.all(Char::isDigit)) fehler += "Die Hausnummer darf nur Ziffern enthalten (Buchstaben ins Feld „Buchstabe“)." }
        for (name in listOf("Telefon Vorwahl", "Telefon Rufnummer", "Handy Vorwahl", "Handy Rufnummer")) {
            felder[name]?.let { if (it.isNotEmpty() && !it.all(Char::isDigit)) fehler += "Telefonnummern bitte nur mit Ziffern, ohne Leer- und Sonderzeichen." }
        }
        felder["E-Mail"]?.let { if (it.isNotEmpty() && !Regex("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$").matches(it)) fehler += "Die E-Mail-Adresse ist nicht gültig." }
        felder["Geburtsdatum"]?.let {
            if (it.isNotEmpty()) {
                val alter = alterAm(it, LocalDate.now())
                if (alter == null || alter < 0 || alter > 120) fehler += "Das Geburtsdatum ist nicht gültig (TT.MM.JJJJ)."
            }
        }
        return fehler.toList()
    }

    /** "20.05.2015" oder "2015-05-20" -> "2015-05-20"; sonst leer */
    fun datumEinlesen(text: String): String {
        val t = text.trim()
        datum(t)?.let { return it.toString() }
        val m = Regex("^(\\d{1,2})\\.(\\d{1,2})\\.(\\d{4})$").find(t) ?: return ""
        val (tag, monat, jahr) = m.destructured
        return runCatching { LocalDate.of(jahr.toInt(), monat.toInt(), tag.toInt()).toString() }.getOrDefault("")
    }
}
