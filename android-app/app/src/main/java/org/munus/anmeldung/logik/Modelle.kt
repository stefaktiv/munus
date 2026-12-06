package org.munus.anmeldung.logik

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/*
 * Datenformate der Schnittstellen (docs/app.md) und der gespeicherten Angaben.
 * Unbekannte Felder werden beim Einlesen ignoriert, damit neuere Server ältere
 * Fassungen der App nicht stören.
 */

// --- Verbandsliste (verbandsliste.php) -----------------------------------------

@Serializable
data class Verbandsliste(
    val format: String = "",
    val version: Int = 0,
    val verbaende: List<VerbandEintrag> = emptyList(),
)

@Serializable
data class VerbandEintrag(
    val id: Int,
    val name: String,
    val kuerzel: String? = null,
    val art: String? = null,
    val webseite: String? = null,
    val freizeitliste: String,
)

// --- Freizeitliste (freizeitliste.php) -----------------------------------------

@Serializable
data class Freizeitliste(
    val format: String = "",
    val version: Int = 0,
    val stand: String? = null,
    val verband: VerbandInfo,
    val religionen: List<String> = emptyList(),
    val freizeiten: List<Freizeit> = emptyList(),
)

@Serializable
data class VerbandInfo(
    val id: Int = 0,
    val name: String = "",
    @SerialName("name_kurz") val nameKurz: String? = null,
    val kuerzel: String? = null,
    val strasse: String? = null,
    val plz: String? = null,
    val ort: String? = null,
    val telefon: String? = null,
    val email: String? = null,
    val webseite: String? = null,
    val datenschutz: String? = null,
    val reisebedingungen: String? = null,
    val religionsabfrage: Boolean = false,
)

@Serializable
data class Katalogwert(val wert: Int = 0, val text: String? = null)

@Serializable
data class Fruehbucher(val preis: Double = 0.0, val bis: String = "")

@Serializable
data class Freizeit(
    val id: Int,
    val titel: String,
    val untertitel: String? = null,
    val art: Katalogwert = Katalogwert(),
    val zusatzangaben: Boolean = false,
    val ort: String? = null,
    val land: String? = null,
    val abfahrtsort: String? = null,
    val beginn: String,
    val ende: String? = null,
    @SerialName("alter_min") val alterMin: Int? = null,
    @SerialName("alter_max") val alterMax: Int? = null,
    val preis: Double = 0.0,
    @SerialName("preis_info") val preisInfo: String? = null,
    val fruehbucher: Fruehbucher? = null,
    val anmeldeschluss: String? = null,
    val status: Katalogwert? = null,
    val leitung: String? = null,
    val beschreibung: String? = null,
    val leistungen: String? = null,
    @SerialName("leistungen_extern") val leistungenExtern: String? = null,
    val teilnehmeranmeldung: Boolean = false,
    val mitarbeiteranmeldung: Boolean = false,
    val anmeldung: String,
    @SerialName("anmeldung_extern") val anmeldungExtern: String? = null,
)

// --- Gespeicherte Angaben ---------------------------------------------------------

@Serializable
data class Haushalt(
    val strasse: String = "",
    val hausnummer: String = "",
    val buchstabe: String = "",
    val zusatz: String = "",
    val plz: String = "",
    val ort: String = "",
    val email: String = "",
    @SerialName("tel_vorwahl") val telVorwahl: String = "",
    @SerialName("tel_nummer") val telNummer: String = "",
    @SerialName("handy_vorwahl") val handyVorwahl: String = "",
    @SerialName("handy_nummer") val handyNummer: String = "",
    @SerialName("erz1_name") val erz1Name: String = "",
    @SerialName("erz1_tel") val erz1Tel: String = "",
    @SerialName("erz2_name") val erz2Name: String = "",
    @SerialName("erz2_tel") val erz2Tel: String = "",
    @SerialName("notfall_name") val notfallName: String = "",
    @SerialName("notfall_tel") val notfallTel: String = "",
)

@Serializable
data class Person(
    val id: String,
    val vorname: String = "",
    val nachname: String = "",
    /** JJJJ-MM-TT */
    val geburtsdatum: String = "",
    /** "männlich", "weiblich" oder leer */
    val geschlecht: String = "",
    val religion: String = "",
    @SerialName("eigene_adresse") val eigeneAdresse: Boolean = false,
    val strasse: String = "",
    val hausnummer: String = "",
    val buchstabe: String = "",
    val zusatz: String = "",
    val plz: String = "",
    val ort: String = "",
    val email: String = "",
    @SerialName("tel_vorwahl") val telVorwahl: String = "",
    @SerialName("tel_nummer") val telNummer: String = "",
    @SerialName("handy_vorwahl") val handyVorwahl: String = "",
    @SerialName("handy_nummer") val handyNummer: String = "",
    @SerialName("notfall_name") val notfallName: String = "",
    @SerialName("notfall_tel") val notfallTel: String = "",
) {
    val name: String get() = "$vorname $nachname".trim()
}

@Serializable
data class GemerkterVerband(
    val id: Int,
    val name: String,
    val kuerzel: String = "",
    val freizeitliste: String,
)

@Serializable
data class Filter(
    /** ID der Person, für die passende Freizeiten gezeigt werden (leer = alle) */
    val person: String = "",
    /** gewählte Arten (Katalog 2); leer = alle */
    val arten: List<Int> = emptyList(),
    val von: String = "",
    val bis: String = "",
    val suche: String = "",
    val abgelaufen: Boolean = false,
    val mitarbeiter: Boolean = false,
)

@Serializable
data class GespeicherteListe(val zeit: Long, val daten: Freizeitliste)

/**
 * Alles, was die App speichert. Dasselbe Format nutzt die PWA; eine Sicherung
 * (format = "munus-app-sicherung") lässt sich deshalb in beiden einlesen.
 */
@Serializable
data class Stand(
    val format: String = "munus-app",
    val version: Int = 1,
    val haushalt: Haushalt = Haushalt(),
    val personen: List<Person> = emptyList(),
    val verbaende: List<GemerkterVerband> = emptyList(),
    val filter: Filter = Filter(),
    val listen: Map<String, GespeicherteListe> = emptyMap(),
)
