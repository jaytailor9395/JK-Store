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
 * Start par batave: center ma app nu potanu icon + naam, niche "JK Store" (logo + naam)
 * ane tena niche "Verified" (checkmark sathe). Pachi khud j asli pehli activity khole.
 * Koi network call nathi, etle kayareya atki nathi jatu, offline pan chale.
 *
 * jk_store_logo.png apna res/drawable-nodpi/, ic_verified.xml apna res/drawable/ ma nakho
 * (ahiya thi copy karo). Manifest ma LAUNCHER (ane hoy to LEANBACK_LAUNCHER) intent-filter
 * MainActivity parthi hatavi ne SplashActivity ma lagavo, MainActivity exported="false" karo.
 */
class SplashActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

        val appIcon = ImageView(this).apply {
            setImageDrawable(packageManager.getApplicationIcon(packageName))
            val s = dp(84)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val appName = TextView(this).apply {
            text = packageManager.getApplicationLabel(applicationInfo)
            textSize = 17f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            val lp = LinearLayout.LayoutParams(-2, -2); lp.topMargin = dp(14)
            layoutParams = lp
        }
        val center = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            addView(appIcon); addView(appName)
        }

        val storeLogo = ImageView(this).apply {
            setImageResource(R.drawable.jk_store_logo)
            val s = dp(28)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val storeName = TextView(this).apply {
            text = "JK Store"
            textSize = 13f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            val lp = LinearLayout.LayoutParams(-2, -2); lp.marginStart = dp(8)
            layoutParams = lp
        }
        val storeRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            addView(storeLogo); addView(storeName)
        }

        val verifiedIcon = ImageView(this).apply {
            setImageResource(R.drawable.ic_verified)
            val s = dp(16)
            layoutParams = LinearLayout.LayoutParams(s, s)
        }
        val verifiedText = TextView(this).apply {
            text = "Verified"
            textSize = 13f
            setTextColor(Color.parseColor("#B3ACAA")) // apni app ni secondary text color sathe match karo
            val lp = LinearLayout.LayoutParams(-2, -2); lp.marginStart = dp(6)
            layoutParams = lp
        }
        val verifiedRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            val lp = LinearLayout.LayoutParams(-2, -2); lp.topMargin = dp(10)
            layoutParams = lp
            addView(verifiedIcon); addView(verifiedText)
        }

        val bottom = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            addView(storeRow); addView(verifiedRow)
        }

        setContentView(FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#121212")) // apni app ni bg color sathe match karo
            val pad = dp(40)
            addView(LinearLayout(this@SplashActivity).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(0, pad, 0, pad)
                addView(center, LinearLayout.LayoutParams(-1, 0, 1f).apply { gravity = Gravity.CENTER })
                addView(bottom, LinearLayout.LayoutParams(-2, -2).apply { gravity = Gravity.CENTER_HORIZONTAL })
            }, FrameLayout.LayoutParams(-1, -1))
        })

        Handler(Looper.getMainLooper()).postDelayed({
            if (!isFinishing && !isDestroyed) {
                startActivity(Intent(this, MainActivity::class.java)) // apni asli pehli activity
                finish()
            }
        }, 1200L)
    }
}
