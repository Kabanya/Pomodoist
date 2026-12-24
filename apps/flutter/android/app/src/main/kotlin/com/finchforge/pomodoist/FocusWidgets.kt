package com.finchforge.pomodoist

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.util.TypedValue
import android.widget.RemoteViews

class CompactWidget : TimerWidget()
class FocusWidget : TimerWidget()
class PomoWidget : TimerWidget()

abstract class TimerWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        FocusWidgetBridge.request(context, "refresh", goAsync())
    }

    override fun onDisabled(context: Context) {
        FocusWidgets.cancelIfUnused(context)
    }
}

/** Explicit, non-exported target for immutable launcher and deadline intents. */
class FocusWidgetAction : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val command = intent.action ?: return
        FocusWidgetBridge.request(context, command, goAsync())
    }
}

object FocusWidgets {
    private val layouts = mapOf(
        CompactWidget::class.java to R.layout.widget_compact,
        FocusWidget::class.java to R.layout.widget_focus,
        PomoWidget::class.java to R.layout.widget_pomo,
    )

    private fun action(context: Context, command: String) = PendingIntent.getBroadcast(
        context, 0, Intent(context, FocusWidgetAction::class.java).setAction(command),
        PendingIntent.FLAG_IMMUTABLE,
    )

    private fun installed(context: Context): Map<ComponentName, Int> {
        val manager = AppWidgetManager.getInstance(context)
        return layouts.mapKeys { ComponentName(context, it.key) }
            .filterKeys { manager.getAppWidgetIds(it).isNotEmpty() }
    }

    fun cancelIfUnused(context: Context) {
        if (installed(context).isEmpty()) {
            FocusWidgetTimerService.stop(context)
            schedule(context, null)
        }
    }

    private fun schedule(context: Context, end: Long?) {
        val alarm = context.getSystemService(AlarmManager::class.java)
        val refresh = action(context, "refresh")
        if (end == null) {
            alarm.cancel(refresh)
            return
        }
        // Keep the deadline alarm even if Android freezes or kills this process.
        if (Build.VERSION.SDK_INT < 31 || alarm.canScheduleExactAlarms()) {
            try {
                alarm.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, end, refresh)
                return
            } catch (_: SecurityException) {
                // Permission may have changed since the check.
            }
        }
        alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, end, refresh)
    }

    fun publish(context: Context, state: Map<*, *>) {
        val widgets = installed(context)
        if (widgets.isEmpty()) return
        val end = (state["end"] as? Number)?.toLong()
        val now = System.currentTimeMillis()
        val time = if (end == null) state["time"] as String else FocusWidgetTimerService.time(end, now)
        val manager = AppWidgetManager.getInstance(context)
        for ((component, layout) in widgets) {
            manager.updateAppWidget(component, render(context, layout, state, time))
        }
        schedule(context, end)
        if (end != null && end > now) {
            val ids = widgets.keys.flatMap { manager.getAppWidgetIds(it).toList() }.toIntArray()
            FocusWidgetTimerService.start(context, ids, end, state["phase"] as String, state["link"] as String)
        } else {
            FocusWidgetTimerService.stop(context)
        }
    }

    private fun render(context: Context, layout: Int, state: Map<*, *>, time: String) =
        RemoteViews(context.packageName, layout).apply {
            val command = state["command"] as? String
            val paused = state["paused"] == true
            val rest = state["break"] == true
            val ordinal = state["ordinal"] as Int
            val total = state["total"] as Int
            val phase = state["phase"] as String
            val progress = "$ordinal/$total"
            val running = state["end"] != null
            val color = when {
                paused -> R.color.widget_muted
                rest -> R.color.widget_mint
                else -> R.color.widget_accent
            }
            setTextViewText(R.id.widget_phase,
                if (layout == R.layout.widget_pomo && ordinal > 0) "$phase · $progress" else phase)
            setTextViewText(R.id.widget_title, state["title"] as String)
            // Resource references resolve again when the launcher changes night mode.
            fun tint(id: Int) {
                if (Build.VERSION.SDK_INT >= 31) {
                    setColor(id, "setTextColor", color)
                } else {
                    setTextColor(id, context.getColor(color))
                }
            }
            tint(R.id.widget_phase)
            setTextViewText(R.id.widget_time, time)
            if (Build.VERSION.SDK_INT < 26) {
                val size = if (time.length > 5) 18f else 28f
                setTextViewTextSize(R.id.widget_time, TypedValue.COMPLEX_UNIT_SP, size)
            }

            when (layout) {
                R.layout.widget_focus -> {
                    val dots = if (total in 1..5) {
                        "●".repeat(ordinal) + "○".repeat(total - ordinal)
                    } else progress
                    setTextViewText(R.id.widget_progress, dots)
                    setContentDescription(R.id.widget_progress, progress)
                    tint(R.id.widget_progress)
                }
                R.layout.widget_pomo -> {
                    setTextViewText(R.id.widget_next, state["next"] as String)
                    setImageViewResource(R.id.widget_mascot, when {
                        paused || ordinal == 0 -> R.drawable.widget_calm
                        rest -> R.drawable.widget_rest
                        else -> R.drawable.widget_focus
                    })
                }
            }

            val launch = Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .setData(Uri.parse(state["link"] as String))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            setOnClickPendingIntent(R.id.widget_root,
                PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE))
            setImageViewResource(R.id.widget_control,
                if (running) R.drawable.widget_pause else R.drawable.widget_play)
            setContentDescription(R.id.widget_control, state["label"] as String)
            setBoolean(R.id.widget_control, "setEnabled", command != null)
            setInt(R.id.widget_control, "setImageAlpha", if (command == null) 100 else 255)
            setOnClickPendingIntent(R.id.widget_control, command?.let { action(context, it) })
        }
}
