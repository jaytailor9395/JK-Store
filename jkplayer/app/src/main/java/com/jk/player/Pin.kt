package com.jk.player

import android.app.AlertDialog
import android.content.Context
import android.text.InputType
import android.widget.EditText
import java.security.MessageDigest

/** Parental lock: ek 4+ digit PIN, hash kari ne save thay chhe, asli PIN kyarey save nathi thatu. */
object Pin {
    private fun prefs(c: Context) = c.getSharedPreferences("security", Context.MODE_PRIVATE)
    private fun hash(pin: String) = MessageDigest.getInstance("SHA-256").digest(pin.toByteArray())
        .joinToString("") { "%02x".format(it) }

    fun isSet(c: Context) = prefs(c).contains("pin")

    fun set(c: Context, pin: String) { prefs(c).edit().putString("pin", hash(pin)).apply() }

    fun clear(c: Context) { prefs(c).edit().remove("pin").apply() }

    /** PIN sachu hoy to j onOk chale. PIN set j na hoy to lock no matlab nathi, seedhu onOk. */
    fun check(c: Context, onOk: () -> Unit) {
        if (!isSet(c)) { onOk(); return }
        val field = EditText(c).apply {
            hint = "PIN"
            inputType = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD
        }
        val dialog = AlertDialog.Builder(c).setTitle("Lock thayelu che").setMessage("PIN nakho").setView(field)
            .setPositiveButton("Kholo", null).setNegativeButton("Cancel", null).show()
        dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
            if (hash(field.text.toString()) == prefs(c).getString("pin", "")) { dialog.dismiss(); onOk() }
            else field.error = "Khotu PIN"
        }
    }
}
