package com.jk.player

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.os.Bundle
import android.widget.*
import org.json.JSONArray
import org.json.JSONObject

class MainActivity : GuardedActivity() {
    private val prefs by lazy { getSharedPreferences("playlists", MODE_PRIVATE) }
    private val items = mutableListOf<Pair<String, String>>() // naam, url
    private lateinit var adapter: ArrayAdapter<String>

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val saved = JSONArray(prefs.getString("list", "[]"))
        for (i in 0 until saved.length()) saved.getJSONObject(i).let { items.add(it.getString("n") to it.getString("u")) }

        adapter = ArrayAdapter(this, android.R.layout.simple_list_item_1, items.map { it.first }.toMutableList())
        val list = ListView(this)
        list.adapter = adapter
        list.setOnItemClickListener { _, _, i, _ ->
            startActivity(Intent(this, ChannelsActivity::class.java)
                .putExtra("name", items[i].first).putExtra("url", items[i].second))
        }
        list.setOnItemLongClickListener { _, _, i, _ ->
            AlertDialog.Builder(this).setTitle(items[i].first)
                .setItems(arrayOf("Edit", "Delete")) { _, which ->
                    if (which == 0) edit(i) else { items.removeAt(i); save() }
                }.show()
            true
        }
        val add = Button(this).apply { text = "+ Playlist umero"; setOnClickListener { edit(-1) } }
        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            fitsSystemWindows = true
            setPadding(32, 32, 32, 0)
            addView(TextView(this@MainActivity).apply { text = "JK Player"; textSize = 30f; setTextColor(0xFFFFFFFF.toInt()); setPadding(16, 24, 16, 24) })
            addView(add)
            val empty = TextView(this@MainActivity).apply {
                text = "Haju koi playlist nathi.\nUpar nu button dabavi ne naam ane link umero."
                textSize = 16f; gravity = android.view.Gravity.CENTER; alpha = 0.7f
            }
            addView(empty, LinearLayout.LayoutParams(-1, 0, 1f))
            addView(list, LinearLayout.LayoutParams(-1, 0, 1f))
            list.emptyView = empty
        })
    }

    private fun edit(index: Int) {
        val name = EditText(this).apply { hint = "Naam"; setSingleLine() }
        val url = EditText(this).apply { hint = "URL (http / https)"; setSingleLine() }
        if (index >= 0) { name.setText(items[index].first); url.setText(items[index].second) }
        val box = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; addView(name); addView(url) }
        val dialog = AlertDialog.Builder(this).setTitle("Playlist").setView(box)
            .setPositiveButton("Save", null).setNegativeButton("Cancel", null).show()
        dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
            val u = url.text.toString().trim()
            if (!u.startsWith("http://") && !u.startsWith("https://")) { url.error = "Sacho URL nakho"; return@setOnClickListener }
            val item = name.text.toString().trim().ifEmpty { "Playlist" } to u
            if (index >= 0) items[index] = item else items.add(item)
            save()
            dialog.dismiss()
        }
    }

    private fun save() {
        val json = JSONArray()
        items.forEach { json.put(JSONObject().put("n", it.first).put("u", it.second)) }
        prefs.edit().putString("list", json.toString()).apply()
        adapter.clear()
        adapter.addAll(items.map { it.first })
    }
}
