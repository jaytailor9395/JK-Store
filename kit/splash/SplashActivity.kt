// JK Store start-splash: apni app ke package folder me daalo. Pehli line me apna package likho,
// ane MainActivity::class.java jagya e tamari pehli (real) activity nu naam lakho.
package com.jk.yourapp

import android.app.Activity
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

/**
 * Start par "JK Store" branding batave (logo + naam, ~1 second), pachi khud j asli pehli
 * activity khole. Koi network call nathi, etle kayareya atki nathi jatu, offline pan chale.
 *
 * Manifest ma: AndroidManifest.xml ma LAUNCHER + (hoy to) LEANBACK_LAUNCHER intent-filter
 * MainActivity parthi hatavi ne SplashActivity ma lagavo, ane MainActivity exported="false" rakho.
 * jk_store_logo.png apna res/drawable-nodpi/ folder ma nakho (ahiya thi copy karo).
 */
class SplashActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val logo = ImageView(this).apply {
            setImageResource(R.drawable.jk_store_logo)
            val s = dp(96)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val brand = TextView(this).apply {
            text = "JK Store"
            textSize = 22f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            val lp = LinearLayout.LayoutParams(-2, -2); lp.topMargin = dp(16)
            layoutParams = lp
        }
        val tagline = TextView(this).apply {
            text = "presents"
            textSize = 13f
            setTextColor(Color.parseColor("#B3ACAA"))
            gravity = Gravity.CENTER
            val lp = LinearLayout.LayoutParams(-2, -2); lp.topMargin = dp(4)
            layoutParams = lp
        }

        setContentView(FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#121212")) // apni app ni bg color sathe match karo
            addView(LinearLayout(this@SplashActivity).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                addView(logo); addView(brand); addView(tagline)
            }, FrameLayout.LayoutParams(-2, -2, Gravity.CENTER))
        })

        Handler(Looper.getMainLooper()).postDelayed({
            if (!isFinishing && !isDestroyed) {
                startActivity(Intent(this, MainActivity::class.java)) // apni asli pehli activity
                finish()
            }
        }, 1100L)
    }

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()
}
