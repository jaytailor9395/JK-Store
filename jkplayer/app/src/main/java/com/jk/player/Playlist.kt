package com.jk.player

import org.json.JSONArray
import org.json.JSONObject

/** Ek playlist: naam, m3u link, optional EPG (TV guide) link, PIN thi lock. */
data class Playlist(var name: String, var url: String, var epg: String? = null, var locked: Boolean = false)

fun loadPlaylists(json: String): MutableList<Playlist> {
    val out = mutableListOf<Playlist>()
    val arr = JSONArray(json)
    for (i in 0 until arr.length()) {
        val o = arr.getJSONObject(i)
        out.add(Playlist(o.getString("n"), o.getString("u"), o.optString("e").ifEmpty { null }, o.optBoolean("l", false)))
    }
    return out
}

fun savePlaylists(items: List<Playlist>): String {
    val arr = JSONArray()
    items.forEach { p ->
        val o = JSONObject().put("n", p.name).put("u", p.url).put("l", p.locked)
        if (p.epg != null) o.put("e", p.epg)
        arr.put(o)
    }
    return arr.toString()
}
