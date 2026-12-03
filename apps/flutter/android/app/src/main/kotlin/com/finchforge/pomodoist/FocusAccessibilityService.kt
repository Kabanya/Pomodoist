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
            val state = FocusProtectionStore.read(this@FocusAccessibilityService)
            if (!state.isEnforced()) {
                hideShield()
            } else if (currentPackage != null) {
                evaluate(currentPackage!!)
            }
            handler.postDelayed(this, 1_000L)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        Log.d(TAG, "service connected")
        handler.post(ticker)
        refresh()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val packageName = event.packageName?.toString() ?: return
        if (packageName == this.packageName) {
            // Content events from the shield itself keep it stable. A real
            // window change means Pomodoist is in front, so release the shield.
            if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED &&
                event.className?.toString()?.contains("FocusShieldActivity") != true
            ) {
                currentPackage = packageName
                hideShield()
            }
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
        if (!state.isEnforced()) {
            hideShield()
            return
        }
        currentPackage?.let { evaluate(it) }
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
        evaluate(packageName)
    }

    private fun evaluate(packageName: String) {
        val state = FocusProtectionStore.read(this)
        if (!state.isEnforced()) {
            hideShield()
            return
        }
        val blockedPackages = state.blockedApps.map { it.removePrefix("android:") }.toSet()
        if (packageName in blockedPackages) {
            showShield(packageName, null)
            notifyBlocked(packageName, null)
            return
        }
        if (state.blockedDomains.isNotEmpty() && packageName in BROWSER_PACKAGES) {
            // While the shield covers the browser, the active window no longer
            // exposes the address bar. Keep the host that triggered the shield
            // so a null scan does not tear it down and flicker.
            val host = currentBrowserHost() ?: FocusShieldActivity.hostFor(packageName)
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

    private fun currentBrowserHost(): String? {
        val root = rootInActiveWindow ?: return null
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
            Log.d(TAG, "shield started for $packageName host=$host")
        } catch (error: Exception) {
            Log.e(TAG, "shield failed", error)
        }
    }

    private fun hideShield() {
        FocusShieldActivity.finishShield()
    }
}
