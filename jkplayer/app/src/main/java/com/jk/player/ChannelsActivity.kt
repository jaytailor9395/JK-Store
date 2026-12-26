package com.jk.player

import android.app.AlertDialog
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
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
        val name = intent.getStringExtra("name") ?: "Channels"

        status = TextView(this).apply { textSize = 14f; setTextColor(Color.parseColor("#B3ACAA")) }
        val refresh = Ui.iconButton(this, "\u21BB", "Refresh").apply { setOnClickListener { load(url, epgUrl) } }
        groups = Spinner(this).apply { setBackgroundResource(R.drawable.bg_input) }
        search = Ui.field(this, "Channel shodho")
        search.addTextChangedListener(object : android.text.TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) = refilter()
            override fun afterTextChanged(s: android.text.Editable?) {}
        })
        listAdapter = ChannelAdapter()
        list = ListView(this)
        list.divider = null
        list.dividerHeight = Ui.dp(this, 8)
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
        val pad = Ui.dp(this, 16)
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            setBackgroundColor(Color.parseColor("#121212"))
            addView(Ui.header(this@ChannelsActivity, name, refresh))
            addView(LinearLayout(this@ChannelsActivity).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(pad, Ui.dp(this@ChannelsActivity, 12), pad, 0)
                addView(status)
                addView(search)
                addView(groups, LinearLayout.LayoutParams(-1, -2).apply { topMargin = Ui.dp(this@ChannelsActivity, 8) })
            })
            addView(list, LinearLayout.LayoutParams(-1, 0, 1f).apply { setMargins(pad, Ui.dp(this@ChannelsActivity, 8), pad, pad) })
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
            val ch = shown[i]
            val fav = favorites(); val lock = locked()
            val mark = (if (ch.url in lock) "\uD83D\uDD12 " else "") + (if (ch.url in fav) "\u2605 " else "")
            val row = LinearLayout(this@ChannelsActivity).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setBackgroundResource(R.drawable.bg_card_ripple)
                val p = Ui.dp(this@ChannelsActivity, 14)
                setPadding(p, p, p, p)
            }
            row.addView(TextView(this@ChannelsActivity).apply {
                text = "\u25B6"; textSize = 16f; setTextColor(Color.parseColor("#FF6B4A"))
                setPadding(0, 0, Ui.dp(this@ChannelsActivity, 14), 0)
            })
            val texts = LinearLayout(this@ChannelsActivity).apply { orientation = LinearLayout.VERTICAL }
            texts.addView(TextView(this@ChannelsActivity).apply {
                text = mark + ch.name; textSize = 16f; setTextColor(Color.WHITE)
            })
            val now = epg[ch.tvgId]
            val sub = TextView(this@ChannelsActivity).apply { textSize = 13f; setTextColor(Color.parseColor("#B3ACAA")) }
            if (now != null) {
                val (cur, next) = Epg.nowNext(now, System.currentTimeMillis())
                val parts = mutableListOf<String>()
                if (cur != null) parts.add(cur.title)
                if (next != null) parts.add("have pachi: " + next.title)
                if (parts.isNotEmpty()) sub.text = parts.joinToString(" \u2022 ") else sub.visibility = View.GONE
            } else sub.visibility = View.GONE
            texts.addView(sub)
            row.addView(texts, LinearLayout.LayoutParams(0, -2, 1f))
            return row
        }
    }
}
