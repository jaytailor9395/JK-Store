package com.jk.player

import android.app.Activity
import android.app.Dialog
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen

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
    private var legalOpen = false

    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen()
        super.onCreate(savedInstanceState)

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

    override fun onResume() {
        super.onResume()
        if (legalOpen) { legalOpen = false; scene.resume() }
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

        val terms = legalLink("Terms & Conditions") { openLegal("terms") }
        val dot = TextView(this).apply {
            text = "  \u2022  "
            setTextColor(Color.parseColor("#5A6478"))
            textSize = 11f
        }
        val privacy = legalLink("Privacy Policy") { openLegal("privacy") }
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
     * A dark branded card - same palette/feel as the splash scene itself - instead of the
     * stock system AlertDialog, so the popup never looks like a different app bolted on.
     * Used for both the first-launch consent prompt and the Terms/Privacy stub dialogs.
     */
    private fun brandedDialog(title: String, message: String, buttonText: String, onButton: () -> Unit): Dialog {
        fun dp(v: Int) = Ui.dp(this, v)
        val dialog = Dialog(this, android.R.style.Theme_Translucent_NoTitleBar)

        val titleView = TextView(this).apply {
            text = title
            setTextColor(Color.WHITE)
            textSize = 18f
            typeface = Typeface.DEFAULT_BOLD
        }
        val messageView = TextView(this).apply {
            text = message
            setTextColor(Color.parseColor("#B9C2D6"))
            textSize = 14f
            setLineSpacing(dp(3).toFloat(), 1f)
            val lp = LinearLayout.LayoutParams(-1, -2)
            lp.topMargin = dp(10); lp.bottomMargin = dp(22)
            layoutParams = lp
        }
        val button = TextView(this).apply {
            text = buttonText
            setTextColor(Color.parseColor("#10131F"))
            typeface = Typeface.DEFAULT_BOLD
            textSize = 15f
            gravity = Gravity.CENTER
            setPadding(0, dp(13), 0, dp(13))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#F5A524"))
                cornerRadius = dp(26).toFloat()
            }
            isFocusable = true
            isFocusableInTouchMode = false
            isClickable = true
            contentDescription = buttonText
            setOnClickListener { dialog.dismiss(); onButton() }
        }
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val p = dp(24)
            setPadding(p, p, p, dp(20))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1A2036"))
                cornerRadius = dp(18).toFloat()
                setStroke(dp(1), Color.parseColor("#2E3A55"))
            }
            addView(titleView)
            addView(messageView)
            addView(button)
        }
        val host = FrameLayout(this).apply {
            setPadding(dp(32), 0, dp(32), 0)
            addView(card, FrameLayout.LayoutParams(-1, -2))
        }

        dialog.setContentView(host)
        dialog.setCancelable(false)
        dialog.window?.apply {
            setBackgroundDrawable(android.graphics.drawable.ColorDrawable(Color.TRANSPARENT))
            setDimAmount(0.65f)
            setLayout(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
            addFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND)
        }
        dialog.setOnShowListener { button.requestFocus() }
        return dialog
    }

    /** Tapping a link pauses the scene, opens the real page, and resumes cleanly on return. */
    private fun openLegal(doc: String) {
        scene.pause()
        legalOpen = true
        startActivity(Intent(this, LegalActivity::class.java).putExtra("doc", doc))
    }

    private fun proceed() {
        if (proceeded) return
        proceeded = true
        val prefs = getSharedPreferences("legal", MODE_PRIVATE)
        if (!prefs.getBoolean("accepted", false)) {
            brandedDialog(
                "Welcome",
                "By continuing, you agree to the Terms & Conditions and Privacy Policy.",
                "Continue"
            ) {
                prefs.edit().putBoolean("accepted", true).apply()
                goNext()
            }.show()
        } else {
            goNext()
        }
    }

    private fun goNext() {
        if (isFinishing || isDestroyed) return
        // JK Player has no account/sign-in system - it never did, and this update doesn't add
        // one (that needs a Google/Firebase project set up outside this code first). Straight home.
        startActivity(Intent(this, MainActivity::class.java))
        finish()
    }
}
