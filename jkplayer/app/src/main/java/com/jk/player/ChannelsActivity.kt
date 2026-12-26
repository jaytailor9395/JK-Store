package com.jk.player

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.*
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

class ChannelsActivity : GuardedActivity() {
    companion object { var playing: List<M3u.Channel> = emptyList() }

    private var all: List<M3u.Channel> = emptyList()
    private var shown: List<M3u.Channel> = emptyList()
    private lateinit var status: TextView
    private lateinit var groups: Spinner
    private lateinit var list: ListView
    private lateinit var search: EditText
    private val prefs by lazy { getSharedPreferences("channels", MODE_PRIVATE) }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val url = intent.getStringExtra("url") ?: return finish()
        status = TextView(this).apply { textSize = 16f; setPadding(32, 24, 32, 24) }
        val refresh = Button(this).apply { text = "Refresh"; setOnClickListener { load(url) } }
        groups = Spinner(this)
        search = EditText(this).apply { hint = "Channel shodho"; setSingleLine() }
        search.addTextChangedListener(object : android.text.TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) {}
            override fun onTextChanged(s: CharSequence?, a: Int, b: Int, c: Int) = refilter()
            override fun afterTextChanged(s: android.text.Editable?) {}
        })
        list = ListView(this)
        list.setOnItemClickListener { _, _, i, _ ->
            playing = shown
            startActivity(Intent(this, PlayerActivity::class.java).putExtra("index", i))
        }
        list.setOnItemLongClickListener { _, _, i, _ ->
            val fav = favorites().toMutableSet()
            val added = fav.add(shown[i].url)
            if (!added) fav.remove(shown[i].url)
            prefs.edit().putStringSet("fav", fav).apply()
            Toast.makeText(this, if (added) "Favorite ma umeryu" else "Favorite mathi kadhyu", Toast.LENGTH_SHORT).show()
            refilter()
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
        load(url)
    }

    private fun load(url: String) {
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
    }

    private fun download(url: String, hops: Int = 5): String {
        if (hops <= 0) error("bahu redirect thaya")
        val c = URL(url).openConnection() as HttpURLConnection
        c.connectTimeout = 15000
        c.readTimeout = 20000
        c.instanceFollowRedirects = true
        c.setRequestProperty("User-Agent", UA)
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
        val fav = favorites()
        list.adapter = ArrayAdapter(this, android.R.layout.simple_list_item_1, shown.map { if (it.url in fav) "★ " + it.name else it.name })
    }
}
