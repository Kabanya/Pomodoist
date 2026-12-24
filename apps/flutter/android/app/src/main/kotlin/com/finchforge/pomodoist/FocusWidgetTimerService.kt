package com.finchforge.pomodoist

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.text.format.DateFormat
import android.text.format.DateUtils
import android.widget.RemoteViews

/** One native countdown for all installed widgets. No Flutter engine is kept alive. */
class FocusWidgetTimerService : Service() {
    companion object {
        private const val CHANNEL = "focus_widget_timer"
        private const val NOTIFICATION = 44

        // A launcher Chronometer can run below zero while an alarm is delayed.
        // Publish only bounded text, rounding up the last partial second.
        fun time(end: Long, now: Long): String =
            DateUtils.formatElapsedTime(((end - now).coerceAtLeast(0L) + 999L) / 1000L)

        fun stop(context: Context) {
            context.stopService(Intent(context, FocusWidgetTimerService::class.java))
        }

        fun start(context: Context, ids: IntArray, end: Long, phase: String, link: String) {
            val intent = Intent(context, FocusWidgetTimerService::class.java)
                .putExtra("ids", ids).putExtra("end", end)
                .putExtra("phase", phase).putExtra("link", link)
            try {
                if (Build.VERSION.SDK_INT >= 26) context.startForegroundService(intent)
                else context.startService(intent)
            } catch (_: IllegalStateException) {
                // A background restore may be ineligible. Keep the static time and deadline alarm.
            }
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private var ids = intArrayOf()
    private var end = 0L
    private val tick = object : Runnable {
        override fun run() {
            val now = System.currentTimeMillis()
            if (now >= end || getSystemService(PowerManager::class.java).isInteractive) {
                val update = RemoteViews(packageName, R.layout.widget_timer)
                update.setTextViewText(R.id.widget_time, time(end, now))
                AppWidgetManager.getInstance(this@FocusWidgetTimerService)
                    .partiallyUpdateAppWidget(ids, update)
            }
            if (now < end) {
                // Align to the next second without accumulating drift.
                handler.postDelayed(this, (end - now - 1) % 1000 + 1)
            } else {
                sendBroadcast(Intent(this@FocusWidgetTimerService, FocusWidgetAction::class.java)
                    .setAction("refresh"))
                stopSelf()
            }
        }
    }

    override fun onBind(intent: Intent) = null

    override fun onStartCommand(intent: Intent, flags: Int, startId: Int): Int {
        handler.removeCallbacks(tick)
        ids = intent.getIntArrayExtra("ids")!!
        end = intent.getLongExtra("end", 0L)
        val open = Intent(Intent.ACTION_VIEW, Uri.parse(intent.getStringExtra("link")!!), this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL, getString(R.string.widget_focus), NotificationManager.IMPORTANCE_LOW)
            )
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW)
        }
        // Show the local end time without exposing the task or starting another unbounded timer.
        startForeground(NOTIFICATION, builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(intent.getStringExtra("phase"))
            .setContentText(getString(R.string.widget_ends_at, DateFormat.getTimeFormat(this).format(end)))
            .setContentIntent(PendingIntent.getActivity(this, 0, open, PendingIntent.FLAG_IMMUTABLE))
            .setOngoing(true).setOnlyAlertOnce(true).setShowWhen(false).build())
        tick.run()
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(tick)
        super.onDestroy()
    }
}
