package com.finchforge.pomodoist

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Foreground application and browser address-bar observer.
 *
 * While Focus protection is active, a blocked package or a blocked host in a
 * supported browser is covered by a full-screen shield activity. The shield is
 * started again on the next window change, so it cannot be bypassed by
 * returning to the blocked application.
 */
class FocusAccessibilityService : AccessibilityService() {
    companion object {
        private const val TAG = "PomodoistFocus"

        @Volatile
        var instance: FocusAccessibilityService? = null
            private set

        @Volatile
        var foregroundListener: ((Map<String, Any>) -> Unit)? = null

        @Volatile
        var blockedListener: ((Map<String, Any>) -> Unit)? = null

        private val BROWSER_PACKAGES = setOf(
            "com.android.chrome",
            "com.chrome.beta",
            "com.chrome.dev",
            "com.chrome.canary",
            "com.brave.browser",
            "org.mozilla.firefox",
            "org.mozilla.fennec_fdroid",
            "org.mozilla.firefox_beta",
            "com.microsoft.emmx",
            "com.opera.browser",
            "com.opera.gx",
            "com.sec.android.app.sbrowser",
            "com.duckduckgo.mobile.android",
            "com.android.browser",
            "com.vivaldi.browser",
            "com.ecosia.android",
            "com.stoutner.privacybrowser.standard",
            "com.stoutner.privacybrowser.free",
            "org.chromium.webview_shell",
        )

        fun notifyProtectionChanged() {
            instance?.refresh()
        }

        fun isEnabled(context: Context): Boolean {
            val expected = ComponentName(context, FocusAccessibilityService::class.java)
            val enabled = android.provider.Settings.Secure.getString(
                context.contentResolver,
                android.provider.Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
            ) ?: return false
            return enabled.split(':').any {
                ComponentName.unflattenFromString(it) == expected
            }
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private var currentPackage: String? = null
    private var lastEmittedPackage: String? = null
    private var lastEmittedAt = 0L
    private var lastUrlScanAt = 0L

    private val ticker = object : Runnable {
        override fun run() {
            refresh()
            handler.postDelayed(this, 1_000L)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        Log.d(TAG, "service connected")
        handler.removeCallbacks(ticker)
        handler.post(ticker)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val packageName = event.packageName?.toString() ?: return
        if (packageName == this.packageName) {
            // A shield can emit WINDOW_STATE_CHANGED for a child FrameLayout.
            // MainActivity.onResume handles an actual return to Pomodoist.
            currentPackage = FocusShieldActivity.protectedPackage
            return
        }
        if (packageName == "com.android.systemui") return
        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> onForeground(packageName)
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> {
                if (packageName == currentPackage &&
                    packageName in BROWSER_PACKAGES &&
                    System.currentTimeMillis() - lastUrlScanAt > 400L
                ) {
                    lastUrlScanAt = System.currentTimeMillis()
                    evaluate(packageName)
                }
            }
        }
    }

    override fun onInterrupt() {
        hideShield()
    }

    override fun onDestroy() {
        instance = null
        handler.removeCallbacksAndMessages(null)
        hideShield()
        super.onDestroy()
    }

    fun refresh() {
        val state = FocusProtectionStore.read(this)
        if (!state.isEnforced() ||
            (state.blockedApps.isEmpty() && state.blockedDomains.isEmpty())
        ) {
            hideShield()
            return
        }
        // Android does not replay the foreground event when this service
        // reconnects. Also recover if an OEM coalesced a window transition.
        val root = rootInActiveWindow
        val visible = root?.packageName?.toString() ?: currentPackage ?: return
        if (visible == "com.android.systemui") return
        currentPackage = if (visible == packageName) {
            FocusShieldActivity.protectedPackage
        } else {
            visible
        }
        currentPackage?.let { evaluate(it, state, root) }
    }

    private fun onForeground(packageName: String) {
        currentPackage = packageName
        val state = FocusProtectionStore.read(this)
        val now = System.currentTimeMillis()
        if (state.discovery &&
            (packageName != lastEmittedPackage || now - lastEmittedAt > 30_000L)
        ) {
            lastEmittedPackage = packageName
            lastEmittedAt = now
            val label = appLabel(packageName)
            handler.post {
                foregroundListener?.invoke(
                    mapOf(
                        "id" to "android:$packageName",
                        "name" to label,
                        "platform" to "android",
                    ),
                )
            }
        }
        evaluate(packageName, state)
    }

    private fun evaluate(
        packageName: String,
        state: FocusProtectionState = FocusProtectionStore.read(this),
        root: AccessibilityNodeInfo? = null,
    ) {
        if (!state.isEnforced()) {
            hideShield()
            return
        }
        if (packageName in state.blockedApps || "android:$packageName" in state.blockedApps) {
            showShield(packageName, null)
            notifyBlocked(packageName, null)
            return
        }
        if (state.blockedDomains.isNotEmpty() && packageName in BROWSER_PACKAGES) {
            // While the shield covers the browser, the active window no longer
            // exposes the address bar. Keep the host that triggered the shield
            // so a null scan does not tear it down and flicker.
            val host = currentBrowserHost(packageName, root ?: rootInActiveWindow)
                ?: FocusShieldActivity.hostFor(packageName)
            if (host != null && matches(state.blockedDomains, host)) {
                showShield(packageName, host)
                notifyBlocked(packageName, host)
                return
            }
        }
        hideShield()
    }

    private fun notifyBlocked(packageName: String, host: String?) {
        val label = appLabel(packageName)
        handler.post {
            blockedListener?.invoke(
                mapOf(
                    "id" to "android:$packageName",
                    "name" to (host ?: label),
                    "platform" to "android",
                ),
            )
        }
    }

    private fun matches(domains: Set<String>, host: String): Boolean =
        domains.any { domain ->
            val normalized = domain.lowercase().trim().trimEnd('.')
            host == normalized || host.endsWith(".$normalized")
        }

    private fun currentBrowserHost(packageName: String, root: AccessibilityNodeInfo?): String? {
        if (root == null || root.packageName?.toString() != packageName) return null
        var bestScore = 0
        var bestHost: String? = null
        val queue = ArrayDeque<Pair<AccessibilityNodeInfo, Int>>()
        queue.add(root to 0)
        var visited = 0
        while (queue.isNotEmpty() && visited < 2_500) {
            val (node, depth) = queue.removeFirst()
            visited++
            if (depth < 40) {
                for (index in 0 until node.childCount) {
                    node.getChild(index)?.let { queue.add(it to depth + 1) }
                }
            }
            val text = node.text?.toString()?.trim().orEmpty()
            if (text.isEmpty()) continue
            val id = node.viewIdResourceName?.lowercase().orEmpty()
            val edit = node.className?.toString()?.contains("EditText") == true
            val score = when {
                id.contains("omnibox") || id.contains("url_bar") || id.contains("address") -> 3
                id.contains("url") || id.contains("location") -> 2
                edit -> 1
                else -> 0
            }
            if (score > bestScore) {
                parseHost(text)?.let {
                    if (score == 3) return it
                    bestScore = score
                    bestHost = it
                }
            }
        }
        return bestHost
    }

    private fun parseHost(text: String): String? {
        var value = text.trim()
        if (value.startsWith("Search") || value.startsWith("Search or")) return null
        if (!value.contains("://")) value = "https://$value"
        val host = try {
            Uri.parse(value).host
        } catch (_: Exception) {
            null
        } ?: return null
        val normalized = host.lowercase().trimEnd('.')
        if (!normalized.contains('.') || normalized.contains(' ')) return null
        return normalized
    }

    private fun appLabel(packageName: String): String = try {
        val info = packageManager.getApplicationInfo(packageName, 0)
        packageManager.getApplicationLabel(info).toString()
    } catch (_: PackageManager.NameNotFoundException) {
        packageName.substringAfterLast('.')
    }

    private fun showShield(packageName: String, host: String?) {
        if (FocusShieldActivity.isShowingFor(packageName, host)) return
        val state = FocusProtectionStore.read(this)
        val intent = Intent(this, FocusShieldActivity::class.java).addFlags(
            Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP,
        ).apply {
            putExtra(FocusShieldActivity.EXTRA_PACKAGE, packageName)
            putExtra(FocusShieldActivity.EXTRA_HOST, host)
            putExtra(FocusShieldActivity.EXTRA_TASK_TITLE, state.taskTitle)
        }
        try {
            startActivity(intent)
            Log.d(TAG, "shield started, website=${host != null}")
        } catch (error: Exception) {
            Log.e(TAG, "shield failed", error)
        }
    }

    private fun hideShield() {
        FocusShieldActivity.finishShield()
    }
}
