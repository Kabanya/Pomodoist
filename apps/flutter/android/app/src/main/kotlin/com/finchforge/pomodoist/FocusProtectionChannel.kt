package com.finchforge.pomodoist

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant

/** Method channel that connects Flutter Focus state to the accessibility service. */
object FocusProtectionChannel {
    private const val CHANNEL = "pomodoist/distractions"

    fun attach(activity: FlutterActivity, engine: FlutterEngine) {
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        FocusAccessibilityService.foregroundListener = { payload ->
            runCatching { channel.invokeMethod("foregroundApp", payload) }
        }
        FocusAccessibilityService.blockedListener = { payload ->
            runCatching { channel.invokeMethod("blockedAttempt", payload) }
        }
        channel.setMethodCallHandler { call, result ->
            try {
                handle(activity, call, result)
            } catch (error: Exception) {
                result.error("distraction_failed", error.message, null)
            }
        }
    }

    private fun handle(
        activity: FlutterActivity,
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        when (call.method) {
            "capabilities" -> {
                val enabled = FocusAccessibilityService.isEnabled(activity)
                result.success(
                    mapOf(
                        "supported" to true,
                        "platform" to "android",
                        "discoveryAvailable" to true,
                        "adapter" to "android-accessibility",
                        "reason" to if (enabled) null else "accessibility_required",
                    ),
                )
            }
            "accessibilityEnabled" -> result.success(
                FocusAccessibilityService.isEnabled(activity),
            )
            "openAccessibilitySettings" -> {
                activity.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                result.success(true)
            }
            "setProtection" -> {
                val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                val expiresAt = (args["expiresAt"] as? String)?.let {
                    runCatching { Instant.parse(it).toEpochMilli() }.getOrNull()
                } ?: 0L
                FocusProtectionStore.write(
                    activity,
                    active = args["active"] == true,
                    expiresAt = expiresAt,
                    blockedApps = (args["blockedApps"] as? List<*>)
                        ?.filterIsInstance<String>() ?: emptyList(),
                    blockedDomains = (args["blockedDomains"] as? List<*>)
                        ?.filterIsInstance<String>() ?: emptyList(),
                    taskTitle = args["taskTitle"] as? String ?: "",
                    remainingSeconds = (args["remainingSeconds"] as? Number)?.toInt() ?: 0,
                    countdown = args["countdown"] != false,
                )
                FocusAccessibilityService.notifyProtectionChanged()
                val state = FocusProtectionStore.read(activity)
                result.success(
                    FocusAccessibilityService.instance != null &&
                        state.isEnforced() &&
                        (state.blockedApps.isNotEmpty() || state.blockedDomains.isNotEmpty()),
                )
            }
            "clearProtection" -> {
                FocusProtectionStore.write(
                    activity,
                    active = false,
                    expiresAt = 0L,
                    blockedApps = emptyList(),
                    blockedDomains = emptyList(),
                    taskTitle = "",
                    remainingSeconds = 0,
                    countdown = true,
                )
                FocusAccessibilityService.notifyProtectionChanged()
                result.success(null)
            }
            "startDiscovery" -> {
                FocusProtectionStore.setDiscovery(activity, true)
                result.success(null)
            }
            "stopDiscovery" -> {
                FocusProtectionStore.setDiscovery(activity, false)
                result.success(null)
            }
            "installedApps" -> result.success(installedApps(activity))
            "showFocusWindow" -> {
                FocusProtectionStore.showFocusWindow(activity)
                result.success(null)
            }
            "allowQuit", "openSafariExtensionSettings" -> result.success(null)
            else -> result.notImplemented()
        }
    }

    private fun installedApps(activity: FlutterActivity): List<Map<String, Any?>> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return activity.packageManager
            .queryIntentActivities(intent, 0)
            .asSequence()
            .mapNotNull { resolve ->
                val packageName = resolve.activityInfo?.packageName ?: return@mapNotNull null
                if (packageName == activity.packageName) return@mapNotNull null
                val info = resolve.activityInfo?.applicationInfo ?: return@mapNotNull null
                val name = activity.packageManager
                    .getApplicationLabel(info)
                    .toString()
                mapOf(
                    "id" to "android:$packageName",
                    "name" to name.ifBlank { packageName },
                    "platform" to "android",
                )
            }
            .distinctBy { it["id"] }
            .sortedBy { (it["name"] as String).lowercase() }
            .toList()
    }
}
