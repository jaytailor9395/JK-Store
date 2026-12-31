package com.jk.store;

import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.view.View;
import android.widget.ImageView;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Ek JK game ka apna card: level, rank, pichhle match. Game khud deti hai (content://<package>.jk/profile), sirf padhne ke liye; kahin bheja nahi jaata. Tareeka: kit/game. */
final class GameCard {
    interface Got { void got(List<GameCard> list); }

    String who, name, rank, color;
    int level, points, coins, play, win, streak, trophies;
    final List<String[]> stats = new ArrayList<>();
    final List<JSONObject> matches = new ArrayList<>();

    static void all(Context c, Got cb) {
        Context x = c.getApplicationContext();
        new Thread(() -> {
            List<GameCard> out = new ArrayList<>();
            for (App a : Catalog.apps) if (a.installed(x) >= 0) add(out, one(x, a.pkg));
            if (BuildConfig.DEBUG) add(out, one(x, "com.jk.volleyball.test"));
            Catalog.UI.post(() -> cb.got(out));
        }, "cards").start();
    }

    private static void add(List<GameCard> l, GameCard g) { if (g != null) l.add(g); }

    /** null = game card nahi deti ya abhi kheli nahi gayi. */
    static GameCard one(Context c, String pkg) {
        if (!App.safe(pkg)) return null;
        try (Cursor q = c.getContentResolver().query(Uri.parse("content://" + pkg + ".jk/profile"), null, null, null, null)) {
            if (q == null || !q.moveToFirst()) return null;
            String s = q.getString(0);
            return s == null || s.length() > 100000 ? null : from(pkg, new JSONObject(s));
        } catch (JSONException | RuntimeException e) { // galat game baaki ko na roke
            Diary.fail("card", e);
            return null;
        }
    }

    private static String cut(String s, int n) { return s.length() > n ? s.substring(0, n) : s; }

    static GameCard from(String pkg, JSONObject o) throws JSONException {
        GameCard g = new GameCard();
        g.who = pkg;
        App a = Catalog.find(pkg);
        g.name = a != null ? a.name : cut(o.optString("game", pkg), 30);
        g.level = Math.max(0, o.optInt("level"));
        g.rank = cut(o.optString("rank"), 20);
        g.color = o.optString("color");
        g.points = o.optInt("points");
        g.coins = o.optInt("coins");
        g.play = o.optInt("play");
        g.win = o.optInt("win");
        g.streak = o.optInt("streak");
        g.trophies = o.optInt("trophies");
        JSONArray s = o.optJSONArray("stats"), h = o.optJSONArray("hist");
        for (int i = 0; s != null && i < s.length() && i < 6; i++) g.stats.add(new String[] {cut(s.getJSONArray(i).getString(0), 16), cut(s.getJSONArray(i).getString(1), 10)});
        for (int i = 0; h != null && i < h.length() && i < 40; i++) g.matches.add(h.getJSONObject(i));
        return g;
    }

    /** Rank ke naam har bhasha me, jo pata hon. */
    String rankName() { return rank.isEmpty() ? "" : Lang.t(Character.toUpperCase(rank.charAt(0)) + rank.substring(1)); }

    String line() {
        String r = rankName();
        return Lang.f("Level %d", level) + (r.isEmpty() ? "" : "  ·  " + r) + (play > 0 ? "  ·  " + Lang.f("%d match, %d jeet", play, win) : "");
    }

    View face(BaseActivity a, int size) {
        App x = Catalog.find(who);
        if (x != null) return a.icon(x, size);
        ImageView v = new ImageView(a);
        try { v.setImageDrawable(a.getPackageManager().getApplicationIcon(who)); } catch (android.content.pm.PackageManager.NameNotFoundException e) { v.setBackground(a.box(R.color.line, 12)); }
        return v;
    }
}
