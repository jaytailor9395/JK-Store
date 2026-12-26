package com.jk.player

import android.graphics.Color
import android.os.Bundle
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Shows the Terms & Conditions or Privacy Policy, fully offline, from the text in Legal.kt.
 * Reached from the splash's first-launch links, and from Settings > About at any time.
 */
class LegalActivity : GuardedActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val which = intent.getStringExtra("doc") ?: "terms"
        val title = if (which == "privacy") "Privacy Policy" else "Terms & Conditions"
        val text = if (which == "privacy") Legal.PRIVACY else Legal.TERMS

        val pad = Ui.dp(this, 20)
        val body = TextView(this).apply {
            this.text = text
            setTextColor(Color.parseColor("#D8D2CF"))
            textSize = 14f
            setLineSpacing(Ui.dp(this@LegalActivity, 2).toFloat(), 1f)
            setPadding(pad, pad, pad, pad)
            setTextIsSelectable(true)
        }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            setBackgroundColor(Color.parseColor("#121212"))
            addView(Ui.header(this@LegalActivity, title))
            addView(ScrollView(this@LegalActivity).apply { addView(body) }, LinearLayout.LayoutParams(-1, 0, 1f))
        })
    }
}
