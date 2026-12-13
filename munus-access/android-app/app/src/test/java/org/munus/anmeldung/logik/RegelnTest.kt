package org.munus.anmeldung.logik

import kotlinx.serialization.json.Json
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.LocalDate
import java.time.OffsetDateTime

class RegelnTest {

    private val json = Json { ignoreUnknownKeys = true; coerceInputValues = true; explicitNulls = false }

    private fun freizeit(
        id: Int = 1, beginn: String = "2027-07-10", min: Int? = 8, max: Int? = 12, art: Int = 1000,
        zusatz: Boolean = true, tn: Boolean = true, ma: Boolean = false, schluss: String? = null,
    ) = Freizeit(
        id = id, titel = "Zeltlager $id", art = Katalogwert(art, "Freizeit"), zusatzangaben = zusatz, beginn = beginn,
        ende = "2027-07-20", alterMin = min, alterMax = max, anmeldeschluss = schluss,
        teilnehmeranmeldung = tn, mitarbeiteranmeldung = ma, anmeldung = "https://anmeldung.example.org/formular.php?fz=$id",
    )

    private val haushalt = Haushalt(
        strasse = "Musterweg", hausnummer = "5", plz = "12345", ort = "Musterstadt", email = "familie@example.org",
        erz1Name = "Erika Muster", erz1Tel = "0123 456", notfallName = "Oma Muster", notfallTel = "0987 654",
    )
    private val kind = Person(id = "a", vorname = "Max", nachname = "Muster", geburtsdatum = "2016-08-01", geschlecht = "m")

    @Test fun alterAmStichtag() {
        assertEquals(10, Regeln.alterAm("2016-08-01", LocalDate.parse("2027-07-31")))
        assertEquals(11, Regeln.alterAm("2016-08-01", LocalDate.parse("2027-08-01")))
        assertEquals(null, Regeln.alterAm("", LocalDate.now()))
    }

    @Test fun altersgrenzen() {
        assertTrue(Regeln.altersPassend(kind, freizeit()))
        assertFalse(Regeln.altersPassend(kind, freizeit(min = 13, max = 99)))
        assertTrue(Regeln.altersPassend(kind, freizeit(min = 0, max = 99)))
        assertEquals("ab 13 Jahren", Regeln.altersText(freizeit(min = 13, max = 99)))
        assertEquals("8 bis 12 Jahre", Regeln.altersText(freizeit()))
    }

    @Test fun zusatzHinweisNurBeiFreizeitenUndMinderjaehrigen() {
        val hinweis = Regeln.zusatzHinweis(kind, haushalt, freizeit())
        assertEquals("Notfallkontakt: Oma Muster, 0987 654 / Erziehungsberechtigt: Erika Muster, 0123 456", hinweis)
        assertEquals("", Regeln.zusatzHinweis(kind, haushalt, freizeit(zusatz = false)))
        val erwachsen = kind.copy(geburtsdatum = "1990-01-01")
        assertEquals("Notfallkontakt: Oma Muster, 0987 654", Regeln.zusatzHinweis(erwachsen, haushalt, freizeit()))
    }

    @Test fun formularWerte() {
        val werte = Regeln.formularWerte(freizeit(), kind, haushalt, "Vegetarisch & glutenfrei!\nDanke", false, "").toMap()
        assertEquals("1", werte["fz"])
        assertEquals("20160801", werte["PGT"])
        assertEquals("Musterweg", werte["AST"])
        assertEquals("familie@example.org", werte["EMA"])
        assertEquals("Vegetarisch glutenfrei Danke", werte["HIN"])
        assertFalse(werte.containsKey("sp"))
        assertFalse(werte.containsKey("ABS"))
        val ma = Regeln.formularWerte(freizeit(), kind, haushalt, "", true, "MUSTER23").toMap()
        assertEquals("ma", ma["sp"])
        assertEquals("MUSTER23", ma["mc"])
    }

    @Test fun hinweisWirdGekuerzt() {
        val werte = Regeln.formularWerte(freizeit(), kind, haushalt, "x".repeat(400), false, "").toMap()
        assertEquals(Regeln.HINWEIS_MAX, werte["HIN"]!!.length)
    }

    @Test fun filtern() {
        val v = GemerkterVerband(1, "Verband", freizeitliste = "https://anmeldung.example.org/freizeitliste.php")
        val liste = Freizeitliste(verband = VerbandInfo(name = "Verband"))
        val heute = LocalDate.parse("2027-01-01")
        val jetzt = OffsetDateTime.parse("2027-01-01T12:00:00+01:00")
        val e = listOf(
            freizeit(1), freizeit(2, min = 16, max = 99), freizeit(3, beginn = "2026-12-01"),
            freizeit(4, schluss = "2026-12-24T23:59:00+01:00"), freizeit(5, tn = false, ma = true), freizeit(6, art = 3000),
        ).map { Regeln.Eintrag(v, liste, it) }
        fun ids(f: Filter, p: Person? = kind) = Regeln.filtern(e, f, p, heute, jetzt).map { it.fz.id }
        assertEquals(listOf(1, 6), ids(Filter()))
        assertEquals(listOf(1, 2, 6), ids(Filter(), null))
        assertEquals(listOf(1, 4, 6), ids(Filter(abgelaufen = true)))
        assertEquals(listOf(5), ids(Filter(mitarbeiter = true)))
        assertEquals(listOf(6), ids(Filter(arten = listOf(3000))))
    }

    @Test fun pruefen() {
        assertTrue(Regeln.pruefen(mapOf("Vorname" to "Max", "Hausnummer" to "5"), setOf("Vorname")).isEmpty())
        assertEquals(1, Regeln.pruefen(mapOf("Vorname" to ""), setOf("Vorname")).size)
        assertEquals(1, Regeln.pruefen(mapOf("Ort" to "A&B")).size)
        assertEquals(1, Regeln.pruefen(mapOf("Hausnummer" to "5a")).size)
        assertEquals(1, Regeln.pruefen(mapOf("E-Mail" to "keine-adresse")).size)
    }

    @Test fun datumEinlesen() {
        assertEquals("2015-05-20", Regeln.datumEinlesen("20.05.2015"))
        assertEquals("2015-05-20", Regeln.datumEinlesen("2015-05-20"))
        assertEquals("2015-05-02", Regeln.datumEinlesen("2.5.2015"))
        assertEquals("", Regeln.datumEinlesen("31.02.2015"))
        assertEquals("", Regeln.datumEinlesen("morgen"))
    }

    @Test fun freizeitlisteEinlesen() {
        val text = """
            {"format":"munus-freizeitliste","version":1,"stand":"2027-01-01T10:00:00+01:00","unbekannt":1,
             "verband":{"id":1,"name":"Musterverband","name_kurz":"MV","religionsabfrage":true},
             "religionen":["evangelisch","",  "keine"],
             "freizeiten":[{"id":1001,"titel":"Zeltlager","art":{"wert":1000,"text":"Freizeit"},"zusatzangaben":true,
               "beginn":"2027-07-10","ende":"2027-07-20","alter_min":8,"alter_max":12,"preis":289.5,
               "fruehbucher":null,"status":null,"teilnehmeranmeldung":true,"mitarbeiteranmeldung":true,
               "anmeldung":"https://anmeldung.example.org/formular.php?fz=1001"}]}
        """.trimIndent()
        val liste = json.decodeFromString(Freizeitliste.serializer(), text)
        assertEquals("munus-freizeitliste", liste.format)
        assertEquals("MV", liste.verband.nameKurz)
        assertEquals(8, liste.freizeiten.single().alterMin)
        assertEquals(null, liste.freizeiten.single().fruehbucher)
    }
}
