package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle
import android.text.InputType
import android.widget.*

class SettingsActivity : GuardedActivity() {
    private lateinit var pinBtn: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val ua = EditText(this).apply {
            setText(Net.userAgent(this@SettingsActivity))
            hint = "User-Agent"
        }
        val uaSave = Button(this).apply {
            text = "User-Agent save karo"
            setOnClickListener {
                Net.setUserAgent(this@SettingsActivity, ua.text.toString())
                Toast.makeText(this@SettingsActivity, "Save thayu", Toast.LENGTH_SHORT).show()
            }
        }
        val uaReset = Button(this).apply {
            text = "Default par pacha jao"
            setOnClickListener { ua.setText(Net.defaultUserAgent()) }
        }
        pinBtn = Button(this)
        refreshPinBtn()
        pinBtn.setOnClickListener {
            if (Pin.isSet(this)) {
                AlertDialog.Builder(this).setTitle("Parental lock")
                    .setItems(arrayOf("PIN badlo", "Lock kadhi nakho")) { _, which ->
                        if (which == 0) askPin { Pin.set(this, it); refreshPinBtn() }
                        else Pin.check(this) { Pin.clear(this); refreshPinBtn() }
                    }.show()
            } else askPin { Pin.set(this, it); refreshPinBtn() }
        }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            setPadding(32, 32, 32, 32)
            addView(TextView(this@SettingsActivity).apply { text = "Settings"; textSize = 26f; setPadding(0, 0, 0, 32) })
            addView(TextView(this@SettingsActivity).apply {
                text = "User-Agent (koi specific service mate badlo):"; setPadding(0, 0, 0, 8)
            })
            addView(ua)
            addView(LinearLayout(this@SettingsActivity).apply { addView(uaSave); addView(uaReset) })
            addView(TextView(this@SettingsActivity).apply {
                text = "Parental lock:"; setPadding(0, 48, 0, 8)
            })
            addView(pinBtn)
        })
    }

    private fun refreshPinBtn() {
        pinBtn.text = if (Pin.isSet(this)) "PIN set che" else "PIN set karo"
    }

    private fun askPin(onSet: (String) -> Unit) {
        val field = EditText(this).apply {
            hint = "4 ke vadhare ank"
            inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
        }
        val d = AlertDialog.Builder(this).setTitle("Navu PIN").setView(field)
            .setPositiveButton("Save", null).setNegativeButton("Cancel", null).show()
        d.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
            val p = field.text.toString()
            if (p.length < 4) { field.error = "Ochhama ochhu 4 ank"; return@setOnClickListener }
            onSet(p)
            d.dismiss()
        }
    }
}
