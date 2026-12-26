package com.jk.player

import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import android.app.Activity

/**
 * Start par "JK Store" branding batave (badhi JK Store app ma same): logo + naam.
 * Pachi khud j MainActivity khole. Koi network call nathi, etle kayareya atki nathi jatu.
 */
class SplashActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val logo = ImageView(this).apply {
            setImageResource(R.drawable.jk_store_logo)
            val s = Ui.dp(this@SplashActivity, 96)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val brand = TextView(this).apply {
            text = "JK Store"
            textSize = 22f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            val lp = LinearLayout.LayoutParams(-2, -2)
            lp.topMargin = Ui.dp(this@SplashActivity, 16)
            layoutParams = lp
        }
        val tagline = TextView(this).apply {
            text = "presents"
            textSize = 13f
            setTextColor(resources.getColor(R.color.text_secondary))
            gravity = Gravity.CENTER
            val lp = LinearLayout.LayoutParams(-2, -2)
            lp.topMargin = Ui.dp(this@SplashActivity, 4)
            layoutParams = lp
        }

        setContentView(FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#121212"))
            addView(LinearLayout(this@SplashActivity).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                addView(logo)
                addView(brand)
                addView(tagline)
            }, FrameLayout.LayoutParams(-2, -2, Gravity.CENTER))
        })

        Handler(Looper.getMainLooper()).postDelayed({
            if (!isFinishing && !isDestroyed) {
                startActivity(Intent(this, MainActivity::class.java))
                finish()
            }
        }, 1100L)
    }
}
