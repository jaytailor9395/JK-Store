package com.jk.player

import android.app.AlertDialog
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.*
import java.net.URLDecoder
import java.net.URLEncoder

class MainActivity : GuardedActivity() {
    private val prefs by lazy { getSharedPreferences("playlists", MODE_PRIVATE) }
    private val items = mutableListOf<Playlist>()
    private lateinit var adapter: PlaylistAdapter
    private lateinit var empty: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        items.addAll(loadPlaylists(prefs.getString("list", "[]") ?: "[]"))

        adapter = PlaylistAdapter()
        val list = ListView(this)
        list.divider = null
        list.dividerHeight = Ui.dp(this, 10)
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
        val settings = Ui.iconButton(this, "\u2699", "Settings").apply {
            setOnClickListener { startActivity(Intent(this@MainActivity, SettingsActivity::class.java)) }
        }
        val fab = Ui.fab(this).apply {
            contentDescription = "+ Playlist umero"
            setOnClickListener { edit(-1) }
        }
        empty = TextView(this).apply {
            text = "Haju koi playlist nathi.\nNiche \u2795 dabavi ne naam ane link umero."
            textSize = 16f; gravity = Gravity.CENTER; setTextColor(Color.parseColor("#B3ACAA"))
        }
        setContentView(FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#121212"))
            addView(LinearLayout(this@MainActivity).apply {
                orientation = LinearLayout.VERTICAL
                fitsSystemWindows = true
                addView(Ui.header(this@MainActivity, "JK Player", settings))
                addView(empty, LinearLayout.LayoutParams(-1, 0, 1f).apply { val p = Ui.dp(this@MainActivity, 24); setMargins(p, p, p, p) })
                addView(list, LinearLayout.LayoutParams(-1, 0, 1f).apply {
                    val p = Ui.dp(this@MainActivity, 16); setMargins(p, Ui.dp(this@MainActivity, 8), p, p)
                })
                list.emptyView = empty
            }, FrameLayout.LayoutParams(-1, -1))
            addView(fab, FrameLayout.LayoutParams(Ui.dp(this@MainActivity, 56), Ui.dp(this@MainActivity, 56), Gravity.BOTTOM or Gravity.END).apply {
                val m = Ui.dp(this@MainActivity, 20); setMargins(0, 0, m, m)
            })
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

    private fun refresh() = adapter.notifyDataSetChanged()

    private inner class PlaylistAdapter : BaseAdapter() {
        override fun getCount() = items.size
        override fun getItem(i: Int) = items[i]
        override fun getItemId(i: Int) = i.toLong()
        override fun getView(i: Int, convertView: View?, parent: ViewGroup?): View {
            val p = items[i]
            val row = LinearLayout(this@MainActivity).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setBackgroundResource(R.drawable.bg_card_ripple)
                isClickable = false
                val pad = Ui.dp(this@MainActivity, 16)
                setPadding(pad, pad, pad, pad)
            }
            row.addView(TextView(this@MainActivity).apply {
                text = "\u25B6"; textSize = 18f; setTextColor(Color.parseColor("#FF6B4A"))
                setPadding(0, 0, Ui.dp(this@MainActivity, 16), 0)
            })
            row.addView(TextView(this@MainActivity).apply {
                text = p.name
                textSize = 17f
                setTextColor(Color.WHITE)
            }, LinearLayout.LayoutParams(0, -2, 1f))
            if (p.locked) row.addView(TextView(this@MainActivity).apply {
                text = "\uD83D\uDD12"; textSize = 16f
            })
            return row
        }
    }

    private fun edit(index: Int) {
        val xtream = CheckBox(this).apply { text = "Xtream Codes login (host + username + password)"; setTextColor(Color.parseColor("#B3ACAA")) }
        val name = Ui.field(this, "Naam")
        val url = Ui.field(this, "Playlist URL (m3u / m3u8)")
        val epg = Ui.field(this, "EPG / TV guide URL (optional)")
        val server = Ui.field(this, "Server (host:port)")
        val user = Ui.field(this, "Username")
        // Password/token characters stay on the device only; masked here so they never show in plain text.
        val pass = Ui.field(this, "Password").apply {
            inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
        }
        val m3uBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; addView(url); addView(epg) }
        val xtreamBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; addView(server); addView(user); addView(pass); visibility = View.GONE }
        xtream.setOnCheckedChangeListener { _, checked ->
            m3uBox.visibility = if (checked) View.GONE else View.VISIBLE
            xtreamBox.visibility = if (checked) View.VISIBLE else View.GONE
        }
        if (index >= 0) {
            val p = items[index]
            name.setText(p.name)
            // An Xtream login is saved as one URL with the username/password inside it; decode
            // it back into its own (masked) fields instead of showing that URL in plain text.
            val xtreamUrl = Regex("^(.*)/get\\.php\\?username=([^&]+)&password=([^&]+)&type=m3u_plus&output=ts$").find(p.url)
            if (xtreamUrl != null) {
                val (host, u, pw) = xtreamUrl.destructured
                xtream.isChecked = true
                server.setText(host)
                user.setText(URLDecoder.decode(u, "UTF-8"))
                pass.setText(URLDecoder.decode(pw, "UTF-8"))
            } else {
                url.setText(p.url); epg.setText(p.epg ?: "")
            }
        }
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val pad = Ui.dp(this@MainActivity, 8)
            setPadding(pad, pad, pad, pad)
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
