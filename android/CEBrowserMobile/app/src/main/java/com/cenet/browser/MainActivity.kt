package com.cenet.browser

import android.annotation.SuppressLint
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.browser.customtabs.CustomTabColorSchemeParams
import androidx.browser.customtabs.CustomTabsIntent

/**
 * Android Native Kotlin + CustomTabs/TWA shell for CE-Net Browser.
 * Handles `ce://` and `cell://` deep-link intents, enforces CE-SCOPE-20 URI validation,
 * and bridges all 4 personal-signature locks to hardware BiometricPrompt.
 */
class MainActivity : AppCompatActivity() {

    private lateinit var webView: WebView
    private lateinit var biometricGate: CEBiometricGate

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        biometricGate = CEBiometricGate(this)

        val obsidian = Color.parseColor("#0B0E14")
        window.statusBarColor = obsidian
        window.navigationBarColor = obsidian

        webView = WebView(this).apply {
            setBackgroundColor(obsidian)
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.databaseEnabled = true
            settings.cacheMode = WebSettings.LOAD_DEFAULT
            settings.allowFileAccess = false
            settings.allowContentAccess = false
            addJavascriptInterface(NativeBridge(), "CENativeBridge")
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(
                    view: WebView,
                    request: WebResourceRequest
                ): Boolean {
                    val raw = request.url?.toString().orEmpty()
                    val safe = CEUriRouter.validate(raw)
                    if (safe == null) {
                        toast("Blocked disallowed URI (CE-SCOPE-20 fail-closed)")
                        return true
                    }
                    return when (safe.scheme?.lowercase()) {
                        "ce", "cell" -> {
                            view.loadUrl(CEUriRouter.toDisplayUrl(safe))
                            true
                        }
                        "https" -> false
                        else -> true
                    }
                }
            }
        }

        setContentView(webView)
        handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    private fun handleIncomingIntent(incoming: Intent?) {
        val raw = incoming?.dataString
        val safe = CEUriRouter.validate(raw)
        val destination = if (safe != null) {
            CEUriRouter.toDisplayUrl(safe)
        } else {
            "${CEUriRouter.DEFAULT_MOBILE_ORIGIN}/#home"
        }
        webView.loadUrl(destination)
    }

    /**
     * Launches an authorized HTTPS URL inside Chrome Custom Tabs (TWA-compatible)
     * with Golden CE-Net Browser v0.3.0 obsidian toolbar tinting.
     */
    fun openInCustomTab(httpsUrl: String) {
        val safe = CEUriRouter.validate(httpsUrl) ?: return
        if (!"https".equals(safe.scheme, ignoreCase = true)) return
        val colors = CustomTabColorSchemeParams.Builder()
            .setToolbarColor(Color.parseColor("#0B0E14"))
            .setNavigationBarColor(Color.parseColor("#0B0E14"))
            .build()
        val intent = CustomTabsIntent.Builder()
            .setDefaultColorSchemeParams(colors)
            .setShowTitle(true)
            .build()
        intent.launchUrl(this, safe)
    }

    private fun toast(message: String) {
        runOnUiThread {
            Toast.makeText(this, message, Toast.LENGTH_SHORT).show()
        }
    }

    inner class NativeBridge {
        @JavascriptInterface
        fun openUri(rawUri: String) {
            val safe = CEUriRouter.validate(rawUri)
            if (safe == null) {
                toast("Blocked unsafe URI (fail-closed)")
                return
            }
            runOnUiThread {
                webView.loadUrl(CEUriRouter.toDisplayUrl(safe))
            }
        }

        @JavascriptInterface
        fun requestPasskeyGate(lockName: String, requestRef: String, targetUri: String) {
            val lock = CEPasskeyLock.fromRaw(lockName)
            if (lock == null) {
                toast("Unknown passkey lock rejected (fail-closed)")
                return
            }
            runOnUiThread {
                biometricGate.requestApproval(
                    lock = lock,
                    requestRef = requestRef,
                    targetUri = targetUri,
                    onVerified = {
                        toast("Verified ${lock.label} — opening approval queue")
                        openInCustomTab(CEUriRouter.FALLBACK_APPROVE_URL)
                    },
                    onDenied = { reason ->
                        toast(reason)
                    }
                )
            }
        }
    }
}
