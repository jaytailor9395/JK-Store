package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONObject;

/** JK ka broadcast: store/broadcast.json ka ek message. Samay hamesha server ka, India time me. */
final class Cast {
    static final int CARD = 0, POPUP = 1, PATTI = 2, NOTIFY = 3;
    private static final String[] SHOW = {"card", "popup", "patti", "notification"};

    String id, title, text, image, button, open;
    int fest;
    long from, to, countdown;
    final boolean[] show = new boolean[4];
    final Set<String> apps = new HashSet<>();

    static volatile List<Cast> all = new ArrayList<>();
    static Cast demo; // App test ka namoona, sirf isi phone me

    static Cast sample() {
        Cast x = new Cast();
        x.id = "app-test";
        x.title = "Namoona message";
        x.text = "Ye sirf test ke liye hai, sirf tumhare phone me dikh raha hai";
        x.image = "";
        x.button = "Dekho";
        x.open = "channel";
        x.fest = -1;
        return x;
    }

    static void parse(JSONArray a, String base) {
        List<Cast> l = new ArrayList<>();
        for (int i = 0; a != null && i < a.length(); i++) {
            JSONObject o = a.optJSONObject(i);
            if (o == null || o.optBoolean("hide")) continue;
            try {
                Cast x = new Cast();
                x.title = o.optString("title").trim();
                x.text = o.optString("text").trim();
                if (x.title.isEmpty() && x.text.isEmpty()) continue;
                x.id = o.getString("id");
                String u = o.optString("image");
                x.image = u.isEmpty() || u.startsWith("https://") ? u : base + u;
                x.button = o.optString("button").trim();
                x.open = o.optString("open").trim();
                x.fest = Fest.id(o.optString("festival"));
                x.from = Clock.moment(o.getString("from"));
                x.to = o.optString("to").isEmpty() ? x.from + 7 * 86400000L : Clock.moment(o.getString("to"));
                x.countdown = o.optString("countdown").isEmpty() ? 0 : Clock.moment(o.getString("countdown"));
                JSONArray s = o.optJSONArray("show"), t = o.optJSONArray("apps");
                for (int k = 0; k < SHOW.length; k++) x.show[k] = s == null ? k == CARD : s.toString().contains('"' + SHOW[k] + '"');
                for (int k = 0; t != null && k < t.length(); k++) x.apps.add(t.getString(k));
                l.add(x);
            } catch (Exception e) {
                Diary.fail("broadcast", e);
            }
        }
        Collections.sort(l, (x, y) -> Long.compare(y.from, x.from));
        all = l;
    }

    private static SharedPreferences p(Context c) { return c.getSharedPreferences("cast", Context.MODE_PRIVATE); }

    /** "apps" khaali = sabke liye; warna jiske phone me unme se koi app ho. */
    private boolean mine(Context c) {
        if (apps.isEmpty()) return true;
        for (String pkg : apps) {
            try {
                c.getPackageManager().getPackageInfo(pkg, 0);
                return true;
            } catch (android.content.pm.PackageManager.NameNotFoundException ignored) {
                // agli app dekho
            }
        }
        return false;
    }

    /** Abhi is jagah dikhne wale message, naya upar. */
    static List<Cast> live(Context c, int where) {
        long now = Clock.now();
        List<Cast> l = new ArrayList<>();
        if (demo != null && where != NOTIFY && where != POPUP) l.add(demo);
        if (now > 0) for (Cast x : all) if (x.show[where] && x.from <= now && now < x.to && x.mine(c) && !p(c).getBoolean("gone" + where + "_" + x.id, false)) l.add(x);
        return l;
    }

    /** JK Channel: khatam ho chuke message bhi. */
    static List<Cast> channel(Context c) {
        long now = Clock.now();
        List<Cast> l = new ArrayList<>();
        if (now > 0) for (Cast x : all) if (x.from <= now && l.size() < 60 && x.mine(c)) l.add(x);
        return l;
    }

    static void gone(Context c, Cast x, int where) { if (x == demo) demo = null; else if (!x.id.equals("app-test")) p(c).edit().putBoolean("gone" + where + "_" + x.id, true).apply(); }

    /** Ek message ki khabar ek hi baar. Store khula ho to sirf ghanti me, band ho to phone ki notification. */
    static void deliver(Context c, boolean open) {
        if (Clock.now() == 0) return;
        boolean first = !p(c).contains("started");
        SharedPreferences.Editor e = p(c).edit().putBoolean("started", true);
        for (Cast x : live(c, NOTIFY)) {
            e.putBoolean("gone" + NOTIFY + "_" + x.id, true);
            if (first) continue; // abhi-abhi install hui: purane message ki ghanti nahi
            if (open) History.add(c, "cast", x.title.isEmpty() ? "JK Channel" : x.title, x.text);
            else Notify.cast(c, x);
        }
        e.apply();
    }

    static int unread(Context c) {
        long seen = p(c).getLong("seen", 0);
        int n = 0;
        for (Cast x : channel(c)) if (x.from > seen) n++;
        return n;
    }

    static void read(Context c) { if (Clock.now() > 0) p(c).edit().putLong("seen", Clock.now()).apply(); }

    private Cast() {}
}
