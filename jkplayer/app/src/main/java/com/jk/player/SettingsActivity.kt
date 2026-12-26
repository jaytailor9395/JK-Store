package com.jk.player

import android.app.AlertDialog
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.text.InputType
import android.widget.*

class SettingsActivity : GuardedActivity() {
    private lateinit var pinBtn: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val ua = Ui.field(this, "User-Agent").apply { setText(Net.userAgent(this@SettingsActivity)) }
        val uaSave = Ui.pill(this, "User-Agent save karo").apply {
            setOnClickListener {
                Net.setUserAgent(this@SettingsActivity, ua.text.toString())
                Toast.makeText(this@SettingsActivity, "Save thayu", Toast.LENGTH_SHORT).show()
            }
        }
        val uaReset = Ui.pill(this, "Default", outline = true).apply {
            setOnClickListener { ua.setText(Net.defaultUserAgent()) }
        }
        val referer = Ui.field(this, "Referer (khali = auto, stream na pota na domain nu)").apply {
            setText(Net.referer(this@SettingsActivity) ?: "")
        }
        val refSave = Ui.pill(this, "Referer save karo").apply {
            setOnClickListener {
                Net.setReferer(this@SettingsActivity, referer.text.toString())
                Toast.makeText(this@SettingsActivity, "Save thayu", Toast.LENGTH_SHORT).show()
            }
        }
        pinBtn = Ui.pill(this, "")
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
        val pad = Ui.dp(this, 20)
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            setBackgroundColor(Color.parseColor("#121212"))
            addView(Ui.header(this@SettingsActivity, "Settings"))
            addView(LinearLayout(this@SettingsActivity).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(pad, pad, pad, pad)
                addView(Ui.sectionLabel(this@SettingsActivity, "USER-AGENT"))
                addView(ua)
                addView(LinearLayout(this@SettingsActivity).apply {
                    addView(uaSave, LinearLayout.LayoutParams(-2, -2).apply { rightMargin = Ui.dp(this@SettingsActivity, 12) })
                    addView(uaReset)
                })
                addView(Ui.sectionLabel(this@SettingsActivity, "REFERER"))
                addView(referer)
                addView(refSave, LinearLayout.LayoutParams(-2, -2))
                addView(Ui.sectionLabel(this@SettingsActivity, "PARENTAL LOCK"))
                addView(pinBtn, LinearLayout.LayoutParams(-2, -2))
                addView(Ui.sectionLabel(this@SettingsActivity, "ABOUT"))
                addView(Ui.pill(this@SettingsActivity, "Terms & Conditions", outline = true).apply {
                    setOnClickListener { startActivity(Intent(this@SettingsActivity, LegalActivity::class.java).putExtra("doc", "terms")) }
                }, LinearLayout.LayoutParams(-2, -2).apply { topMargin = Ui.dp(this@SettingsActivity, 4) })
                addView(Ui.pill(this@SettingsActivity, "Privacy Policy", outline = true).apply {
                    setOnClickListener { startActivity(Intent(this@SettingsActivity, LegalActivity::class.java).putExtra("doc", "privacy")) }
                }, LinearLayout.LayoutParams(-2, -2).apply { topMargin = Ui.dp(this@SettingsActivity, 8) })
                addView(TextView(this@SettingsActivity).apply {
                    val v = packageManager.getPackageInfo(packageName, 0).versionName
                    text = "JK Player $v - by ${Legal.DEVELOPER}\nUses AndroidX Media3 (ExoPlayer) and AndroidX SplashScreen, Apache License 2.0."
                    setTextColor(Color.parseColor("#8A93A6"))
                    textSize = 12f
                    setPadding(0, Ui.dp(this@SettingsActivity, 14), 0, 0)
                })
            })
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
