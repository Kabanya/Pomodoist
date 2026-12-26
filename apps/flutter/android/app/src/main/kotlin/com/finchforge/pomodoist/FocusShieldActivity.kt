package com.finchforge.pomodoist

import android.app.Activity
import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityManager
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import android.window.OnBackInvokedDispatcher

/**
 * Full-screen shield shown instead of a blocked application or website.
 *
 * A real activity is used (instead of a window overlay) so touches, the back
 * gesture and screen readers all behave predictably. The accessibility service
 * starts it again whenever the blocked application returns to the foreground.
 */
class FocusShieldActivity : Activity() {
    companion object {
        private const val TAG = "PomodoistShield"

        const val EXTRA_PACKAGE = "package"
        const val EXTRA_HOST = "host"
        const val EXTRA_TASK_TITLE = "taskTitle"

        @Volatile
        private var current: FocusShieldActivity? = null

        val protectedPackage: String?
            get() = current?.takeUnless { it.isFinishing }?.shieldPackage

        fun isShowingFor(packageName: String, host: String?): Boolean {
            val activity = current ?: return false
            return activity.shieldPackage == packageName && activity.shieldHost == host
        }

        /** Host that opened the current browser shield, used when the address bar is covered. */
        fun hostFor(packageName: String): String? {
            val activity = current ?: return null
            return if (activity.shieldPackage == packageName) activity.shieldHost else null
        }

        fun finishShield() {
            current?.finish()
        }
    }

    private var shieldPackage: String = ""
    private var shieldHost: String? = null
    private var taskTitle: String = ""
    private var countdown: TextView? = null
    private val handler = Handler(Looper.getMainLooper())

    private val ticker = object : Runnable {
        override fun run() {
            val state = FocusProtectionStore.read(this@FocusShieldActivity)
            if (!state.isEnforced()) {
                finish()
                return
            }
            tick(state)
            handler.postDelayed(this, 1_000L)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        current = this
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        window.setStatusBarColor(Color.parseColor("#151412"))
        window.setNavigationBarColor(Color.parseColor("#151412"))
        @Suppress("DEPRECATION")
        window.decorView.systemUiVisibility =
            View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
                View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or
                View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION or
                View.SYSTEM_UI_FLAG_FULLSCREEN or
                View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
        readExtras(intent)
        val state = FocusProtectionStore.read(this)
        if (!state.isEnforced()) {
            finish()
            return
        }
        setContentView(buildContent())
        tick(state)
        handler.post(ticker)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            onBackInvokedDispatcher.registerOnBackInvokedCallback(
                OnBackInvokedDispatcher.PRIORITY_DEFAULT,
            ) {
                // Stay on the shield; leaving is only possible through Focus.
            }
        }
    }

    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        readExtras(intent)
        setContentView(buildContent())
    }

    override fun onResume() {
        super.onResume()
        current = this
    }

    override fun onStop() {
        super.onStop()
        // Switching away (Home, recents) releases the shield; the service
        // starts a fresh one if the blocked app returns.
        finish()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        if (current === this) current = null
        super.onDestroy()
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        // Back cannot dismiss protection.
    }

    private fun readExtras(intent: android.content.Intent?) {
        shieldPackage = intent?.getStringExtra(EXTRA_PACKAGE).orEmpty()
        shieldHost = intent?.getStringExtra(EXTRA_HOST)
        taskTitle = intent?.getStringExtra(EXTRA_TASK_TITLE).orEmpty()
    }

    private fun tick(state: FocusProtectionState) {
        val counter = countdown ?: return
        if (!state.countdown) {
            counter.visibility = View.GONE
            return
        }
        counter.visibility = View.VISIBLE
        val remaining = if (state.remainingSeconds > 0) {
            state.remainingSeconds.toLong()
        } else {
            ((state.expiresAt - System.currentTimeMillis()) / 1_000L).coerceAtLeast(0L)
        }
        counter.text = formatDuration(remaining)
        if (state.taskTitle != taskTitle) {
            taskTitle = state.taskTitle
            setContentView(buildContent())
        }
    }

    private fun buildContent(): View {
        val context: Context = this
        val root = FrameLayout(context).apply {
            setBackgroundColor(Color.parseColor("#151412"))
            isClickable = true
            isFocusable = true
        }
        val column = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(32), dp(32), dp(32), dp(32))
        }
        root.addView(
            column,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT,
            ),
        )
        val icon = ImageView(context).apply {
            setImageResource(applicationInfo.icon)
            contentDescription = null
        }
        column.addView(icon, LinearLayout.LayoutParams(dp(96), dp(96)).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            bottomMargin = dp(28)
        })
        column.addView(label("Focus is protected", 28f, Color.parseColor("#F5F1E8"), true))
        val appName = appLabel(shieldPackage)
        val host = shieldHost
        column.addView(
            label(
                if (host != null) "$host is blocked during Focus."
                else "$appName is blocked during Focus.",
                16f,
                Color.parseColor("#D8D2C4"),
                false,
            ).apply { gravity = Gravity.CENTER },
            linearParams(top = 10),
        )
        if (taskTitle.isNotBlank()) {
            column.addView(
                label("Working on $taskTitle", 14f, Color.parseColor("#A8A196"), false)
                    .apply { gravity = Gravity.CENTER },
                linearParams(top = 8),
            )
        }
        countdown = label("", 44f, Color.parseColor("#F5F1E8"), true).apply {
            gravity = Gravity.CENTER
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            isFocusable = true
            importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_YES
        }
        column.addView(countdown, linearParams(top = 22))
        column.addView(
            label(
                "Stay with one task. This ends automatically.",
                13f,
                Color.parseColor("#A8A196"),
                false,
            ).apply { gravity = Gravity.CENTER },
            linearParams(top = 4),
        )
        val button = TextView(context).apply {
            text = "Return to Focus"
            textSize = 16f
            setTextColor(Color.parseColor("#151412"))
            gravity = Gravity.CENTER
            setPadding(dp(26), dp(14), dp(26), dp(14))
            background = GradientDrawable().apply {
                cornerRadius = dp(28).toFloat()
                setColor(Color.parseColor("#F5F1E8"))
            }
            isClickable = true
            isFocusable = true
            contentDescription = "Return to Focus"
            setOnClickListener {
                FocusProtectionStore.showFocusWindow(context)
                finish()
            }
        }
        column.addView(button, linearParams(top = 30))
        val announcer = getSystemService(Context.ACCESSIBILITY_SERVICE) as? AccessibilityManager
        if (announcer?.isEnabled == true) {
            root.contentDescription = "Focus is protected. $appName is blocked."
            root.announceForAccessibility("Focus is protected. $appName is blocked.")
        }
        return root
    }

    private fun appLabel(packageName: String): String = try {
        val info = packageManager.getApplicationInfo(packageName, 0)
        packageManager.getApplicationLabel(info).toString()
    } catch (_: Exception) {
        packageName.substringAfterLast('.')
    }

    private fun formatDuration(seconds: Long): String =
        "%d:%02d".format(seconds / 60, seconds % 60)

    private fun label(text: String, size: Float, color: Int, bold: Boolean): TextView =
        TextView(this).apply {
            this.text = text
            textSize = size
            setTextColor(color)
            if (bold) typeface = Typeface.create("sans-serif", Typeface.BOLD)
            gravity = Gravity.CENTER
        }

    private fun linearParams(top: Int = 0): LinearLayout.LayoutParams =
        LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            topMargin = dp(top)
        }

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()
}
