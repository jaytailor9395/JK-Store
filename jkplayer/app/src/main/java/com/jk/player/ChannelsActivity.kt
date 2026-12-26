package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.*
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

class ChannelsActivity : GuardedActivity() {
    companion object { var playing: List<M3u.Channel> = emptyList() }

    private var all: List<M3u.Channel> = emptyList()
    private var shown: List<M3u.Channel> = emptyList()
    private var epg: Map<String, List<Epg.Prog>> = emptyMap()
    private lateinit var status: TextView
    private lateinit var groups: Spinner
    private lateinit var list: ListView
    private lateinit var search: EditText
    private lateinit var listAdapter: ChannelAdapter
    private val prefs by lazy { getSharedPreferences("channels", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val url = intent.getStringExtra("url") ?: return finish()
        val epgUrl = intent.getStringExtra("epg")
        status = TextView(this).apply { textSize = 16f; setPadding(32, 24, 32, 24) }
        val refresh = Button(this).apply { text = "Refresh"; setOnClickListener { load(url, epgUrl) } }
        groups = Spinner(this)
        search = EditText(this).apply { hint = "Channel shodho"; setSingleLine() }
        search.addTextChangedListener(object : android.text.TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) = refilter()
            override fun afterTextChanged(s: android.text.Editable?) {}
        })
        listAdapter = ChannelAdapter()
        list = ListView(this)
        list.adapter = listAdapter
        list.setOnItemClickListener { _, _, i, _ ->
            val ch = shown[i]
            val open = { playing = shown; startActivity(Intent(this, PlayerActivity::class.java).putExtra("index", i)) }
            if (ch.url in locked()) Pin.check(this, open) else open()
        }
        list.setOnItemLongClickListener { _, _, i, _ ->
            val ch = shown[i]
            val fav = favorites(); val lock = locked()
            AlertDialog.Builder(this).setTitle(ch.name)
                .setItems(arrayOf(if (ch.url in fav) "Favorite mathi kadho" else "Favorite ma umero", if (ch.url in lock) "Unlock" else "Lock")) { _, which ->
                    when (which) {
                        0 -> toggle("fav", ch.url)
                        1 -> if (ch.url in lock) Pin.check(this) { toggle("locked", ch.url) } else toggle("locked", ch.url)
                    }
                    refilter()
                }.show()
            true
        }
        groups.onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
            override fun onItemSelected(p: AdapterView<*>?, v: View?, i: Int, id: Long) = show(groups.selectedItem as String)
            override fun onNothingSelected(p: AdapterView<*>?) {}
        }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            addView(refresh); addView(status); addView(search); addView(groups)
            addView(list, LinearLayout.LayoutParams(-1, 0, 1f))
        })
        load(url, epgUrl)
    }

    private fun load(url: String, epgUrl: String?) {
        status.text = "Load thay che..."
        thread {
            val result = runCatching { M3u.parse(download(url), url) }
            runOnUiThread {
                if (isDestroyed) return@runOnUiThread
                result.onSuccess { channels ->
                    all = channels
                    status.text = if (channels.isEmpty()) "Koi channel na malyu" else "${channels.size} channel"
                    val names = listOf("All", "Favorites", "Recent") + channels.map { it.group }.distinct().sorted()
                    groups.adapter = ArrayAdapter(this, android.R.layout.simple_spinner_dropdown_item, names)
                    show("All")
                }.onFailure { status.text = "Load na thayu: ${it.message}" }
            }
        }
        if (!epgUrl.isNullOrBlank()) thread {
            runCatching { Epg.fetch(epgUrl, Net.userAgent(this)) }.onSuccess { e ->
                epg = e
                runOnUiThread { if (!isDestroyed) listAdapter.notifyDataSetChanged() }
            }
        }
    }

    private fun download(url: String, hops: Int = 5): String {
        if (hops <= 0) error("bahu redirect thaya")
        val c = URL(url).openConnection() as HttpURLConnection
        c.connectTimeout = 15000
        c.readTimeout = 20000
        c.instanceFollowRedirects = true
        c.setRequestProperty("User-Agent", Net.userAgent(this))
        try {
            when (c.responseCode) {
                200 -> { /* aagad vadho */ }
                301, 302, 303, 307, 308 -> {
                    val next = c.getHeaderField("Location") ?: error("redirect par link nathi")
                    return download(java.net.URL(java.net.URL(url), next).toString(), hops - 1)
                }
                else -> error("server error ${c.responseCode}")
            }
            val out = ByteArrayOutputStream()
            val buf = ByteArray(16384)
            c.inputStream.use { input ->
                while (true) {
                    val n = input.read(buf)
                    if (n < 0) break
                    out.write(buf, 0, n)
                    if (out.size() > 10_000_000) error("file bahu moti che")
                }
            }
            return out.toString("UTF-8")
        } finally { c.disconnect() }
    }

    private fun favorites(): Set<String> = prefs.getStringSet("fav", emptySet()) ?: emptySet()
    private fun locked(): Set<String> = prefs.getStringSet("locked", emptySet()) ?: emptySet()

    private fun toggle(key: String, url: String) {
        val set = (prefs.getStringSet(key, emptySet()) ?: emptySet()).toMutableSet()
        if (!set.add(url)) set.remove(url)
        prefs.edit().putStringSet(key, set).apply()
    }

    private fun refilter() { (groups.selectedItem as? String)?.let { show(it) } }

    override fun onResume() {
        super.onResume()
        refilter()
    }

    private fun show(group: String) {
        val byGroup = when (group) {
            "All" -> all
            "Favorites" -> favorites().let { f -> all.filter { it.url in f } }
            "Recent" -> (prefs.getString("recent", "") ?: "").split("\n").mapNotNull { u -> all.firstOrNull { it.url == u } }
            else -> all.filter { it.group == group }
        }
        val q = search.text.toString().trim()
        shown = byGroup.filter { it.name.contains(q, ignoreCase = true) }
        listAdapter.notifyDataSetChanged()
    }

    private inner class ChannelAdapter : BaseAdapter() {
        override fun getCount() = shown.size
        override fun getItem(i: Int) = shown[i]
        override fun getItemId(i: Int) = i.toLong()
        override fun getView(i: Int, convertView: View?, parent: ViewGroup?): View {
            val v = convertView ?: LayoutInflater.from(this@ChannelsActivity)
                .inflate(android.R.layout.simple_list_item_2, parent, false)
            val ch = shown[i]
            val fav = favorites(); val lock = locked()
            val mark = (if (ch.url in lock) "\uD83D\uDD12 " else "") + (if (ch.url in fav) "\u2605 " else "")
            v.findViewById<TextView>(android.R.id.text1).text = mark + ch.name
            val sub = v.findViewById<TextView>(android.R.id.text2)
            val now = epg[ch.tvgId]
            if (now == null) {
                sub.visibility = View.GONE
            } else {
                val (cur, next) = Epg.nowNext(now, System.currentTimeMillis())
                val parts = mutableListOf<String>()
                if (cur != null) parts.add(cur.title)
                if (next != null) parts.add("have pachi: " + next.title)
                if (parts.isEmpty()) { sub.visibility = View.GONE } else {
                    sub.visibility = View.VISIBLE
                    sub.text = parts.joinToString(" • ")
                }
            }
            return v
        }
    }
}
