package com.finchforge.pomodoist

import android.Manifest.permission.READ_CALENDAR
import android.app.Activity
import android.content.ContentUris
import android.content.pm.PackageManager
import android.provider.CalendarContract.Calendars
import android.provider.CalendarContract.Instances
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class DeviceCalendars(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "pomodoist/device_calendars")
    private val executor = Executors.newSingleThreadExecutor()
    private var pending: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "calendars" -> when {
                    allowed() -> listCalendars(result)
                    pending != null -> result.error("busy", null, null)
                    else -> {
                        pending = result
                        activity.requestPermissions(arrayOf(READ_CALENDAR), REQUEST)
                    }
                }
                "events" -> query(result) {
                    val id = requireNotNull(call.argument<String>("id"))
                    val uri = Instances.CONTENT_URI.buildUpon()
                    ContentUris.appendId(uri, requireNotNull(call.argument<Number>("start")).toLong())
                    ContentUris.appendId(uri, requireNotNull(call.argument<Number>("end")).toLong())
                    val fields = arrayOf(Instances.TITLE, Instances.BEGIN, Instances.END, Instances.ALL_DAY)
                    val selection = "${Instances.CALENDAR_ID}=? AND (${Instances.STATUS} IS NULL OR ${Instances.STATUS}!=?)"
                    val args = arrayOf(id, Instances.STATUS_CANCELED.toString())
                    requireNotNull(activity.contentResolver.query(uri.build(), fields, selection, args, Instances.BEGIN)).use { cursor ->
                        buildList {
                            while (cursor.moveToNext()) {
                                add(mapOf("title" to cursor.getString(0).orEmpty(), "start" to cursor.getLong(1),
                                    "end" to cursor.getLong(2), "allDay" to (cursor.getInt(3) != 0)))
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun allowed() = activity.checkSelfPermission(READ_CALENDAR) == PackageManager.PERMISSION_GRANTED

    fun permissionResult(code: Int) {
        if (code != REQUEST) return
        val result = pending ?: return
        pending = null
        if (allowed()) listCalendars(result) else result.error("permission", null, null)
    }

    private fun listCalendars(result: MethodChannel.Result) = query(result) {
        val fields = arrayOf(Calendars._ID, Calendars.CALENDAR_DISPLAY_NAME, Calendars.ACCOUNT_NAME)
        requireNotNull(activity.contentResolver.query(Calendars.CONTENT_URI, fields, null, null, Calendars.CALENDAR_DISPLAY_NAME)).use { cursor ->
            buildList {
                while (cursor.moveToNext()) {
                    add(mapOf("id" to cursor.getString(0),
                        "name" to listOfNotNull(cursor.getString(1), cursor.getString(2)).joinToString(" · ")))
                }
            }
        }
    }

    private fun query(result: MethodChannel.Result, read: () -> List<Map<String, Any>>) {
        executor.execute {
            try {
                val rows = read()
                activity.runOnUiThread { result.success(rows) }
            } catch (_: Exception) {
                activity.runOnUiThread { result.error("unavailable", null, null) }
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pending = null
        executor.shutdownNow()
    }

    private companion object { const val REQUEST = 4721 }
}
