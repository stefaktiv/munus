package org.munus.anmeldung

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.List
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import org.munus.anmeldung.ui.AnmeldenSeite
import org.munus.anmeldung.ui.FreizeitSeite
import org.munus.anmeldung.ui.FreizeitenSeite
import org.munus.anmeldung.ui.HaushaltSeite
import org.munus.anmeldung.ui.MehrSeite
import org.munus.anmeldung.ui.MunusThema
import org.munus.anmeldung.ui.PersonSeite
import org.munus.anmeldung.ui.PersonenSeite
import org.munus.anmeldung.ui.VerbaendeSeite

class MainActivity : ComponentActivity() {

    private val zustand: AppZustand by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent { MunusThema { App(zustand) } }
    }
}

private data class Reiter(val ziel: String, val text: String, val symbol: ImageVector)

private val REITER = listOf(
    Reiter("freizeiten", "Freizeiten", Icons.Default.Home),
    Reiter("personen", "Personen", Icons.Default.Person),
    Reiter("verbaende", "Verbände", Icons.AutoMirrored.Filled.List),
    Reiter("mehr", "Mehr", Icons.Default.MoreVert),
)

/** Zu welchem Reiter gehört eine Seite? */
private fun reiterVon(route: String?): String = when (val teil = route?.substringBefore('/')) {
    "freizeit", "anmelden", null, "freizeiten" -> "freizeiten"
    "person", "haushalt", "personen" -> "personen"
    else -> teil
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun App(zustand: AppZustand) {
    val nav = rememberNavController()
    val stand by zustand.stand.collectAsState()
    val laden by zustand.laden.collectAsState()
    val verbaende by zustand.verbaende.collectAsState()
    val eintrag by nav.currentBackStackEntryAsState()
    val route = eintrag?.destination?.route
    val aktiv = reiterVon(route)
    val unterseite = route != null && REITER.none { it.ziel == route }

    fun titel(): String = when (route?.substringBefore('/')) {
        "freizeit" -> "Freizeit"
        "anmelden" -> "Anmelden"
        "haushalt" -> "Haushalt"
        "person" -> "Person"
        "personen" -> "Personen"
        "verbaende" -> "Verbände"
        "mehr" -> "Mehr"
        else -> "Freizeiten"
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(titel()) },
                navigationIcon = {
                    if (unterseite) IconButton(onClick = { nav.popBackStack() }) {
                        Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Zurück")
                    }
                })
        },
        bottomBar = {
            NavigationBar {
                for (r in REITER) {
                    NavigationBarItem(
                        selected = aktiv == r.ziel,
                        onClick = { reiterOeffnen(nav, r.ziel) },
                        icon = { Icon(r.symbol, contentDescription = null) },
                        label = { Text(r.text) })
                }
            }
        },
    ) { abstand ->
        NavHost(nav, startDestination = "freizeiten", modifier = Modifier.padding(abstand)) {
            composable("freizeiten") {
                FreizeitenSeite(zustand, stand, laden,
                    zuVerbaenden = { reiterOeffnen(nav, "verbaende") },
                    zuFreizeit = { v, f -> nav.navigate("freizeit/$v/$f") })
            }
            composable("freizeit/{v}/{f}") { e ->
                val v = e.arguments?.getString("v")?.toIntOrNull() ?: 0
                val f = e.arguments?.getString("f")?.toIntOrNull() ?: 0
                FreizeitSeite(zustand.eintrag(v, f),
                    zuAnmelden = { ma -> nav.navigate("anmelden/$v/$f/${if (ma) "ma" else "tn"}") },
                    zurueck = { nav.popBackStack() })
            }
            composable("anmelden/{v}/{f}/{art}") { e ->
                val v = e.arguments?.getString("v")?.toIntOrNull() ?: 0
                val f = e.arguments?.getString("f")?.toIntOrNull() ?: 0
                AnmeldenSeite(zustand.eintrag(v, f), stand, mitarbeiter = e.arguments?.getString("art") == "ma",
                    zuPersonNeu = { nav.navigate("person/neu") },
                    zurueck = { nav.popBackStack() })
            }
            composable("personen") {
                PersonenSeite(stand, zuHaushalt = { nav.navigate("haushalt") }, zuPerson = { nav.navigate("person/$it") })
            }
            composable("haushalt") { HaushaltSeite(zustand, stand.haushalt, fertig = { nav.popBackStack() }) }
            composable("person/{id}") { e ->
                PersonSeite(zustand, stand, e.arguments?.getString("id") ?: "neu", fertig = { nav.popBackStack() })
            }
            composable("verbaende") {
                VerbaendeSeite(zustand, stand, verbaende, zuFreizeiten = { reiterOeffnen(nav, "freizeiten") })
            }
            composable("mehr") { MehrSeite(zustand) }
        }
    }
}

private fun reiterOeffnen(nav: NavHostController, ziel: String) {
    nav.navigate(ziel) {
        popUpTo("freizeiten") { saveState = true }
        launchSingleTop = true
        restoreState = true
    }
}
