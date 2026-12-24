package com.finchforge.pomodoist

import android.content.Context
import android.content.Intent
import android.content.SharedPreferences

/** Protection state shared by the Flutter engine and the accessibility service. */
data class FocusProtectionState(
    val active: Boolean,
    val expiresAt: Long,
    val blockedApps: Set<String>,
    val blockedDomains: Set<String>,
    val taskTitle: String,
    val remainingSeconds: Int,
    val countdown: Boolean,
    val discovery: Boolean,
) {
    fun isEnforced(now: Long = System.currentTimeMillis()): Boolean =
        active && expiresAt > now
}

object FocusProtectionStore {
    private const val PREFS = "pomodoist_focus_protection"
    private const val KEY_ACTIVE = "active"
    private const val KEY_EXPIRES_AT = "expiresAt"
    private const val KEY_APPS = "blockedApps"
    private const val KEY_DOMAINS = "blockedDomains"
    private const val KEY_TASK = "taskTitle"
    private const val KEY_REMAINING = "remainingSeconds"
    private const val KEY_COUNTDOWN = "countdown"
    private const val KEY_DISCOVERY = "discovery"

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun read(context: Context): FocusProtectionState {
        val prefs = prefs(context)
        return FocusProtectionState(
            active = prefs.getBoolean(KEY_ACTIVE, false),
            expiresAt = prefs.getLong(KEY_EXPIRES_AT, 0L),
            blockedApps = prefs.getStringSet(KEY_APPS, emptySet())?.toSet() ?: emptySet(),
            blockedDomains = prefs.getStringSet(KEY_DOMAINS, emptySet())?.toSet() ?: emptySet(),
            taskTitle = prefs.getString(KEY_TASK, "") ?: "",
            remainingSeconds = prefs.getInt(KEY_REMAINING, 0),
            countdown = prefs.getBoolean(KEY_COUNTDOWN, true),
            discovery = prefs.getBoolean(KEY_DISCOVERY, false),
        )
    }

    fun write(
        context: Context,
        active: Boolean,
        expiresAt: Long,
        blockedApps: Collection<String>,
        blockedDomains: Collection<String>,
        taskTitle: String,
        remainingSeconds: Int,
        countdown: Boolean,
    ) {
        prefs(context).edit()
            .putBoolean(KEY_ACTIVE, active)
            .putLong(KEY_EXPIRES_AT, expiresAt)
            .putStringSet(KEY_APPS, blockedApps.toSet())
            .putStringSet(KEY_DOMAINS, blockedDomains.toSet())
            .putString(KEY_TASK, taskTitle)
            .putInt(KEY_REMAINING, remainingSeconds)
            .putBoolean(KEY_COUNTDOWN, countdown)
            .apply()
    }

    fun setDiscovery(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_DISCOVERY, enabled).apply()
    }

    /** Open the running Pomodoist task from a native shield. */
    fun showFocusWindow(context: Context) {
        try {
            context.startActivity(
                Intent(context, MainActivity::class.java).addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                ),
            )
        } catch (_: Exception) {
            // The launcher entry remains available if the task cannot resume.
        }
    }
}
