package org.munus.anmeldung

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.ComponentActivity
import androidx.activity.OnBackPressedCallback
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.viewinterop.AndroidView
import org.munus.anmeldung.ui.MunusThema
import org.munus.anmeldung.ui.oeffnen
import java.net.URLEncoder

/**
 * Zeigt das Anmeldeformular des Verbands. Die Angaben der Person werden per POST
 * übertragen, damit sie nicht in Adressen, Browserverläufen oder Server-Protokollen
 * stehen. Seiten anderer Adressen (z.B. Datenschutzerklärung) öffnet der Browser.
 */
class AnmeldeActivity : ComponentActivity() {

    private var webView: WebView? = null
    private var titel by mutableStateOf("Anmeldung")

    @OptIn(ExperimentalMaterial3Api::class)
    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        val adresse: String = intent.getStringExtra(EXTRA_ADRESSE) ?: run { finish(); return }
        val namen = intent.getStringArrayExtra(EXTRA_NAMEN) ?: emptyArray()
        val werte = intent.getStringArrayExtra(EXTRA_WERTE) ?: emptyArray()
        val ziel: Uri = Uri.parse(adresse)
        if (ziel.scheme != "https" || ziel.host.isNullOrEmpty() || namen.size != werte.size) {
            finish()
            return
        }
        val inhalt = namen.indices.joinToString("&") { i ->
            URLEncoder.encode(namen[i], "UTF-8") + "=" + URLEncoder.encode(werte[i], "UTF-8")
        }

        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                val w = webView
                if (w != null && w.canGoBack()) w.goBack() else finish()
            }
        })

        setContent {
            MunusThema {
                Scaffold(topBar = {
                    TopAppBar(
                        title = { Text(titel, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                        navigationIcon = {
                            IconButton(onClick = { finish() }) { Icon(Icons.Default.Close, contentDescription = "Schließen") }
                        })
                }) { abstand ->
                    AndroidView(
                        modifier = Modifier.fillMaxSize().padding(abstand),
                        factory = { ctx ->
                            WebView(ctx).apply {
                                settings.javaScriptEnabled = true
                                settings.domStorageEnabled = true
                                settings.allowFileAccess = false
                                settings.allowContentAccess = false
                                webViewClient = object : WebViewClient() {
                                    override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
                                        val url = request.url
                                        if (url.scheme == "https" && url.host == ziel.host) return false
                                        oeffnen(this@AnmeldeActivity, url.toString())
                                        return true
                                    }

                                    override fun onPageFinished(view: WebView, url: String?) {
                                        titel = view.title?.takeIf { it.isNotBlank() } ?: "Anmeldung"
                                    }
                                }
                                if (savedInstanceState == null) postUrl(adresse, inhalt.toByteArray(Charsets.UTF_8))
                                else restoreState(savedInstanceState)
                                webView = this
                            }
                        })
                }
            }
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        webView?.saveState(outState)
    }

    override fun onDestroy() {
        webView?.apply {
            clearFormData()
            destroy()
        }
        webView = null
        super.onDestroy()
    }

    companion object {
        private const val EXTRA_ADRESSE = "adresse"
        private const val EXTRA_NAMEN = "namen"
        private const val EXTRA_WERTE = "werte"

        fun starten(context: Context, adresse: String, werte: List<Pair<String, String>>) {
            context.startActivity(Intent(context, AnmeldeActivity::class.java)
                .putExtra(EXTRA_ADRESSE, adresse)
                .putExtra(EXTRA_NAMEN, werte.map { it.first }.toTypedArray())
                .putExtra(EXTRA_WERTE, werte.map { it.second }.toTypedArray()))
        }
    }
}
