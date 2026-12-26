package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.os.Bundle
import android.widget.*
import java.net.URLEncoder

class MainActivity : GuardedActivity() {
    private val prefs by lazy { getSharedPreferences("playlists", MODE_PRIVATE) }
    private val items = mutableListOf<Playlist>()
    private lateinit var adapter: ArrayAdapter<String>

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        items.addAll(loadPlaylists(prefs.getString("list", "[]") ?: "[]"))

        adapter = ArrayAdapter(this, android.R.layout.simple_list_item_1, labels())
        val list = ListView(this)
        list.adapter = adapter
        list.setOnItemClickListener { _, _, i, _ ->
            val p = items[i]
            if (p.locked) Pin.check(this) { openPlaylist(p) } else openPlaylist(p)
        }
        list.setOnItemLongClickListener { _, _, i, _ ->
            val p = items[i]
            AlertDialog.Builder(this).setTitle(p.name)
                .setItems(arrayOf("Edit", if (p.locked) "Unlock" else "Lock", "Delete")) { _, which ->
                    when (which) {
                        0 -> edit(i)
                        1 -> { p.locked = !p.locked; save() }
                        2 -> { items.removeAt(i); save() }
                    }
                }.show()
            true
        }
        val add = Button(this).apply { text = "+ Playlist umero"; setOnClickListener { edit(-1) } }
        val settings = Button(this).apply { text = "Settings"; setOnClickListener { startActivity(Intent(this@MainActivity, SettingsActivity::class.java)) } }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            setPadding(32, 32, 32, 0)
            addView(TextView(this@MainActivity).apply { text = "JK Player"; textSize = 30f; setTextColor(0xFFFFFFFF.toInt()); setPadding(16, 24, 16, 24) })
            addView(LinearLayout(this@MainActivity).apply {
                addView(add, LinearLayout.LayoutParams(0, -2, 1f))
                addView(settings, LinearLayout.LayoutParams(0, -2, 1f))
            })
            val empty = TextView(this@MainActivity).apply {
                text = "Haju koi playlist nathi.\nUpar nu button dabavi ne naam ane link umero."
                textSize = 16f; gravity = android.view.Gravity.CENTER; alpha = 0.7f
            }
            addView(empty, LinearLayout.LayoutParams(-1, 0, 1f))
            addView(list, LinearLayout.LayoutParams(-1, 0, 1f))
            list.emptyView = empty
        })
    }

    override fun onResume() {
        super.onResume()
        refresh()
    }

    private fun openPlaylist(p: Playlist) {
        startActivity(Intent(this, ChannelsActivity::class.java)
            .putExtra("name", p.name).putExtra("url", p.url).putExtra("epg", p.epg))
    }

    private fun labels() = items.map { (if (it.locked) "\uD83D\uDD12 " else "") + it.name }

    private fun refresh() {
        adapter.clear()
        adapter.addAll(labels())
    }

    private fun edit(index: Int) {
        val xtream = CheckBox(this).apply { text = "Xtream Codes login (host + username + password)" }
        val name = EditText(this).apply { hint = "Naam"; setSingleLine() }
        val url = EditText(this).apply { hint = "Playlist URL (m3u / m3u8)"; setSingleLine() }
        val epg = EditText(this).apply { hint = "EPG / TV guide URL (optional)"; setSingleLine() }
        val server = EditText(this).apply { hint = "Server (host:port)"; setSingleLine() }
        val user = EditText(this).apply { hint = "Username"; setSingleLine() }
        val pass = EditText(this).apply { hint = "Password"; setSingleLine() }
        val m3uBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; addView(url); addView(epg) }
        val xtreamBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; addView(server); addView(user); addView(pass); visibility = android.view.View.GONE }
        xtream.setOnCheckedChangeListener { _, checked ->
            m3uBox.visibility = if (checked) android.view.View.GONE else android.view.View.VISIBLE
            xtreamBox.visibility = if (checked) android.view.View.VISIBLE else android.view.View.GONE
        }
        if (index >= 0) {
            val p = items[index]
            name.setText(p.name); url.setText(p.url); epg.setText(p.epg ?: "")
        }
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            addView(name); addView(xtream); addView(m3uBox); addView(xtreamBox)
        }
        val dialog = AlertDialog.Builder(this).setTitle("Playlist").setView(ScrollView(this).apply { addView(box) })
            .setPositiveButton("Save", null).setNegativeButton("Cancel", null).show()
        dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
            val n = name.text.toString().trim().ifEmpty { "Playlist" }
            val item: Playlist
            if (xtream.isChecked) {
                var s = server.text.toString().trim().trimEnd('/')
                if (s.isEmpty()) { server.error = "Server nakho"; return@setOnClickListener }
                if (!s.startsWith("http://") && !s.startsWith("https://")) s = "http://$s"
                val u = URLEncoder.encode(user.text.toString().trim(), "UTF-8")
                val pw = URLEncoder.encode(pass.text.toString().trim(), "UTF-8")
                if (u.isEmpty() || pw.isEmpty()) { user.error = "Username/password nakho"; return@setOnClickListener }
                item = Playlist(n, "$s/get.php?username=$u&password=$pw&type=m3u_plus&output=ts", "$s/xmltv.php?username=$u&password=$pw")
            } else {
                val u = url.text.toString().trim()
                if (!u.startsWith("http://") && !u.startsWith("https://")) { url.error = "Sacho URL nakho"; return@setOnClickListener }
                item = Playlist(n, u, epg.text.toString().trim().ifEmpty { null })
            }
            if (index >= 0) { item.locked = items[index].locked; items[index] = item } else items.add(item)
            save()
            dialog.dismiss()
        }
    }

    private fun save() {
        prefs.edit().putString("list", savePlaylists(items)).apply()
        refresh()
    }
}
