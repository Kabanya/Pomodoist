package com.finchforge.pomodoist

import android.content.BroadcastReceiver
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.widget.Toast
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/** UI and receiver callbacks are serialized on the Android main looper. */
object FocusWidgetBridge {
    private const val CHANNEL = "pomodoist/android_focus_widget"
    private val handler = Handler(Looper.getMainLooper())
    private var foreground: FlutterEngine? = null
    private var active = false

    private fun channel(engine: FlutterEngine) =
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)

    fun attach(context: Context, engine: FlutterEngine) {
        foreground = engine
        channel(engine).setMethodCallHandler { call, result ->
            if (call.method != "update") {
                result.notImplemented()
            } else {
                FocusWidgets.publish(context, call.arguments as Map<*, *>)
                result.success(null)
            }
        }
    }

    fun detach(engine: FlutterEngine) {
        if (foreground === engine) foreground = null
        channel(engine).setMethodCallHandler(null)
    }

    fun request(context: Context, command: String, pending: BroadcastReceiver.PendingResult) {
        if (active) {
            // A single reply refreshes every instance. Never double-start on rapid taps.
            pending.finish()
            return
        }
        active = true
        val app = context.applicationContext
        var worker: FlutterEngine? = null
        var finished = false
        lateinit var timeout: Runnable
        fun finish(payload: Any?) {
            if (finished) return
            finished = true
            handler.removeCallbacks(timeout)
            try {
                if (payload is Map<*, *>) {
                    val protection = payload["protection"] as? Map<*, *>
                    if (protection != null && foreground == null) {
                        applyProtection(app, payload, protection)
                    }
                    FocusWidgets.publish(app, payload)
                } else if (command != "refresh") {
                    Toast.makeText(app, R.string.widget_error, Toast.LENGTH_SHORT).show()
                }
            } finally {
                active = false
                worker?.destroy()
                pending.finish()
            }
        }
        timeout = Runnable { finish(null) }
        handler.postDelayed(timeout, 8500)
        val ui = foreground
        try {
            if (ui != null) {
                channel(ui).invokeMethod("command", command, object : MethodChannel.Result {
                    override fun success(result: Any?) = finish(result)
                    override fun error(code: String, message: String?, details: Any?) = finish(null)
                    override fun notImplemented() = finish(null)
                })
                return
            }

            // Start the repository-only Dart entry point without opening an Activity.
            val engine = FlutterEngine(app)
            worker = engine
            channel(engine).setMethodCallHandler { call, result ->
                when (call.method) {
                    "request" -> result.success(command)
                    "done" -> {
                        result.success(null)
                        handler.post { finish(call.arguments) }
                    }
                    else -> result.notImplemented()
                }
            }
            val bundle = FlutterInjector.instance().flutterLoader().findAppBundlePath()
            engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint(
                bundle, "package:pomodoist/config/platform/android_focus_widget.dart",
                "androidFocusWidgetMain",
            ))
        } catch (_: RuntimeException) {
            finish(null)
        }
    }

    // The usual protection coordinator belongs to the UI engine. Cold widget
    // actions must update the same native store before the worker goes away.
    private fun applyProtection(context: Context, payload: Map<*, *>, rules: Map<*, *>) {
        FocusProtectionStore.write(
            context, active = rules["active"] == true,
            expiresAt = (rules["expiry"] as Number).toLong(),
            blockedApps = (rules["apps"] as List<*>).filterIsInstance<String>(),
            blockedDomains = (rules["domains"] as List<*>).filterIsInstance<String>(),
            taskTitle = payload["title"] as String,
            remainingSeconds = rules["seconds"] as Int,
            countdown = payload["end"] != null,
        )
        FocusAccessibilityService.notifyProtectionChanged()
    }
}
