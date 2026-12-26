package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.os.Bundle
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.WindowCompat

/**
 * JK Player start screen. The system SplashScreen API shows the launcher icon first
 * (no jump/flash), then this activity continues the scene from the exact same icon:
 * SplashView draws the opening icon, light beams, progress line and bars; this class
 * overlays the real (tappable, focusable) "from JK Store · Verified" footer and the
 * Terms & Conditions / Privacy Policy links, and decides what happens next.
 */
class SplashActivity : Activity() {
    private lateinit var scene: SplashView
    private var proceeded = false

    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen()
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)

        scene = SplashView(this) { proceed() }

        val footer = buildFooter()
        footer.alpha = 0f
        footer.animate().alpha(1f).setStartDelay(900L).setDuration(500L).start()

        val root = FrameLayout(this).apply {
            addView(scene, FrameLayout.LayoutParams(-1, -1))
            addView(footer, FrameLayout.LayoutParams(-2, -2, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL).apply {
                bottomMargin = Ui.dp(this@SplashActivity, 28)
            })
            setOnClickListener { scene.skip() }
        }
        setContentView(root)
    }

    private fun buildFooter(): LinearLayout {
        val storeLogo = ImageView(this).apply {
            setImageResource(R.drawable.ic_jk_store_splash)
            val s = Ui.dp(this@SplashActivity, 22)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val fromText = TextView(this).apply {
            text = "from  "
            textSize = 11f
            setTextColor(Color.parseColor("#8A93A6"))
        }
        val storeName = TextView(this).apply {
            text = "JK Store"
            textSize = 13f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            val lp = LinearLayout.LayoutParams(-2, -2); lp.marginStart = Ui.dp(this@SplashActivity, 6); lp.marginEnd = Ui.dp(this@SplashActivity, 6)
            layoutParams = lp
        }
        val verifiedIcon = ImageView(this).apply {
            setImageResource(R.drawable.ic_verified)
            val s = Ui.dp(this@SplashActivity, 14)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val brandRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            addView(fromText); addView(storeLogo); addView(storeName); addView(verifiedIcon)
        }

        val terms = legalLink("Terms & Conditions") { showLegalStub("Terms & Conditions") }
        val dot = TextView(this).apply {
            text = "  \u2022  "
            setTextColor(Color.parseColor("#5A6478"))
            textSize = 11f
        }
        val privacy = legalLink("Privacy Policy") { showLegalStub("Privacy Policy") }
        val legalRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            val lp = LinearLayout.LayoutParams(-2, -2); lp.topMargin = Ui.dp(this@SplashActivity, 8)
            layoutParams = lp
            addView(terms); addView(dot); addView(privacy)
        }

        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            addView(brandRow); addView(legalRow)
        }
    }

    private fun legalLink(label: String, onClick: () -> Unit): TextView = TextView(this).apply {
        text = label
        textSize = 11f
        setTextColor(Color.parseColor("#8A93A6"))
        isFocusable = true
        isFocusableInTouchMode = false
        isClickable = true
        contentDescription = label
        setOnClickListener { onClick() }
    }

    /**
     * Pending: the real Terms & Conditions / Privacy Policy pages. Written once the icon and
     * splash scene are approved - needs the server/consent/Google Sign-In details confirmed first.
     */
    private fun showLegalStub(title: String) {
        scene.pause()
        AlertDialog.Builder(this)
            .setTitle(title)
            .setMessage("$title page is coming soon.")
            .setCancelable(false)
            .setPositiveButton("OK") { d, _ -> d.dismiss(); scene.resume() }
            .show()
    }

    private fun proceed() {
        if (proceeded) return
        proceeded = true
        val prefs = getSharedPreferences("legal", MODE_PRIVATE)
        if (!prefs.getBoolean("accepted", false)) {
            AlertDialog.Builder(this)
                .setTitle("Welcome")
                .setMessage("By continuing, you agree to the Terms & Conditions and Privacy Policy.")
                .setCancelable(false)
                .setPositiveButton("Continue") { d, _ ->
                    prefs.edit().putBoolean("accepted", true).apply()
                    d.dismiss()
                    goNext()
                }
                .show()
        } else {
            goNext()
        }
    }

    private fun goNext() {
        if (isFinishing || isDestroyed) return
        // TODO (pending your OK): Google Sign-In check goes here before MainActivity.
        startActivity(Intent(this, MainActivity::class.java))
        finish()
    }
}
