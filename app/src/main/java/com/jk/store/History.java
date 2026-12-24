package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Ghanti (bell) ke andar ki list; sirf phone me rehti hai. */
final class History {
    private static final int MAX = 40;

    static final class Item {
        String pkg, title, text;
        long time;
        boolean unread;
    }

    private static SharedPreferences prefs(Context c) { return c.getSharedPreferences("history", Context.MODE_PRIVATE); }

    static synchronized List<Item> all(Context c) {
        List<Item> out = new ArrayList<>();
        long read = prefs(c).getLong("read", 0);
        try {
            JSONArray a = new JSONArray(prefs(c).getString("items", "[]"));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                Item x = new Item();
                x.pkg = o.getString("pkg");
                x.title = o.getString("title");
                x.text = o.getString("text");
                x.time = o.getLong("time");
                x.unread = x.time > read;
                out.add(x);
            }
        } catch (JSONException e) {
            prefs(c).edit().remove("items").apply();
        }
        return out;
    }

    static synchronized void add(Context c, String pkg, String title, String text) {
        try {
            JSONArray a = new JSONArray();
            a.put(new JSONObject().put("pkg", pkg).put("title", title).put("text", text).put("time", System.currentTimeMillis()));
            for (Item x : all(c)) {
                if (a.length() >= MAX) break;
                a.put(new JSONObject().put("pkg", x.pkg).put("title", x.title).put("text", x.text).put("time", x.time));
            }
            prefs(c).edit().putString("items", a.toString()).apply();
        } catch (JSONException e) {
            android.util.Log.w("JKStore", "history", e);
        }
    }

    static int unread(Context c) {
        int n = 0;
        for (Item x : all(c)) if (x.unread) n++;
        return n;
    }

    static void markRead(Context c) { prefs(c).edit().putLong("read", System.currentTimeMillis()).apply(); }
    static synchronized void clear(Context c) { prefs(c).edit().remove("items").apply(); }

    private History() {}
}
