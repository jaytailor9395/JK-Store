package com.jk.player

import android.content.Context

private const val DEFAULT_UA = "JKPlayer/1.1 (Android; +https://jaytailor9395.github.io/JK-Store/)"

/** User-Agent: khud Settings ma badli shakay chhe (koi specific IPTV service mate). */
object Net {
    fun userAgent(c: Context): String =
        c.getSharedPreferences("settings", Context.MODE_PRIVATE).getString("ua", null)?.takeIf { it.isNotBlank() } ?: DEFAULT_UA

    fun setUserAgent(c: Context, ua: String) {
        c.getSharedPreferences("settings", Context.MODE_PRIVATE).edit()
            .apply { if (ua.isBlank()) remove("ua") else putString("ua", ua.trim()) }.apply()
    }

    fun defaultUserAgent() = DEFAULT_UA
}
