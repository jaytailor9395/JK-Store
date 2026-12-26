package com.jk.player

import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView

/** Badha screen ma same dekhay e mate: header, button, card, input - reusable builders. */
object Ui {
    fun dp(c: Context, v: Int): Int = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v.toFloat(), c.resources.displayMetrics).toInt()

    fun header(c: Context, title: String, trailing: View? = null): LinearLayout = LinearLayout(c).apply {
        orientation = LinearLayout.HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        setBackgroundResource(R.drawable.bg_header)
        val p = dp(c, 20)
        setPadding(p, dp(c, 28), p, dp(c, 20))
        addView(TextView(c).apply {
            text = title
            textSize = 24f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
        }, LinearLayout.LayoutParams(0, -2, 1f))
        if (trailing != null) addView(trailing)
    }

    fun iconButton(c: Context, glyph: String, desc: String): TextView = TextView(c).apply {
        text = glyph
        textSize = 20f
        setTextColor(Color.WHITE)
        gravity = Gravity.CENTER
        contentDescription = desc
        val s = dp(c, 40)
        layoutParams = LinearLayout.LayoutParams(s, s)
        setBackgroundResource(R.drawable.bg_fab)
        isClickable = true
        isFocusable = true
    }

    fun pill(c: Context, label: String, outline: Boolean = false): Button = Button(c).apply {
        text = label
        isAllCaps = false
        setTextColor(if (outline) resources.getColor(R.color.accent) else Color.WHITE)
        setBackgroundResource(if (outline) R.drawable.bg_pill_outline else R.drawable.bg_pill)
        val p = dp(c, 18)
        setPadding(p, dp(c, 10), p, dp(c, 10))
        minWidth = 0
        minimumWidth = 0
        stateListAnimator = null
    }

    fun fab(c: Context, glyph: String = "+"): TextView = TextView(c).apply {
        text = glyph
        textSize = 26f
        setTextColor(Color.WHITE)
        gravity = Gravity.CENTER
        typeface = Typeface.DEFAULT_BOLD
        val s = dp(c, 56)
        layoutParams = LinearLayout.LayoutParams(s, s)
        setBackgroundResource(R.drawable.bg_fab)
        isClickable = true
        isFocusable = true
        elevation = dp(c, 4).toFloat()
    }

    fun field(c: Context, hintText: String): EditText = EditText(c).apply {
        hint = hintText
        setSingleLine()
        setBackgroundResource(R.drawable.bg_input)
        val h = dp(c, 12)
        setPadding(dp(c, 14), h, dp(c, 14), h)
        setTextColor(Color.WHITE)
        val lp = LinearLayout.LayoutParams(-1, -2)
        lp.setMargins(0, dp(c, 8), 0, dp(c, 8))
        layoutParams = lp
    }

    fun sectionLabel(c: Context, text: String): TextView = TextView(c).apply {
        this.text = text
        textSize = 13f
        setTextColor(resources.getColor(R.color.text_secondary))
        val lp = LinearLayout.LayoutParams(-2, -2)
        lp.topMargin = dp(c, 20); lp.bottomMargin = dp(c, 4)
        layoutParams = lp
    }

    fun screenTitle(c: Context, text: String): TextView = TextView(c).apply {
        this.text = text
        textSize = 24f
        typeface = Typeface.DEFAULT_BOLD
        setTextColor(Color.WHITE)
    }
}
