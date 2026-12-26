package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import org.json.JSONException;
import org.json.JSONObject;

/** Mahine ka hisaab, streak, points. Sab isi phone me; kahin nahi jaata. */
final class Ledger {
    static final int[] LEVEL = {0, 100, 300, 700, 1500, 3000};
    static final String[] NAMES = {"Bronze", "Silver", "Gold", "Platinum", "Diamond", "JK Legend"};
    static final String[] KEYS = {"install", "update", "open", "bytes", "saved"};

    static SharedPreferences p(Context c) { return c.getSharedPreferences("ledger", Context.MODE_PRIVATE); }

    static long now() { return Clock.now() > 0 ? Clock.now() : System.currentTimeMillis(); }
    static int day() { return (int) ((now() + 19800000L) / 86400000L); } // India ka din
    static String month(int back) {
        java.util.Calendar k = java.util.Calendar.getInstance(java.util.TimeZone.getTimeZone("Asia/Kolkata"));
        k.setTimeInMillis(now());
        k.set(java.util.Calendar.DATE, 1);
        k.add(java.util.Calendar.MONTH, -back);
        return String.format(java.util.Locale.US, "%d-%02d", k.get(java.util.Calendar.YEAR), k.get(java.util.Calendar.MONTH) + 1);
    }

    static JSONObject of(Context c, String month) {
        try { return new JSONObject(p(c).getString("m_" + month, "{}")); } catch (JSONException e) { return new JSONObject(); }
    }

    private static synchronized void add(Context c, String key, long n, String app) {
        try {
            String m = month(0);
            JSONObject o = of(c, m);
            o.put(key, o.optLong(key) + n);
            if (app != null) {
                JSONObject a = o.optJSONObject("apps") == null ? new JSONObject() : o.getJSONObject("apps");
                o.put("apps", a.put(app, a.optInt(app) + 1));
            }
            p(c).edit().putString("m_" + m, o.toString()).apply();
        } catch (JSONException e) {
            Diary.fail("ledger", e);
        }
    }

    static void installed(Context c, boolean fresh, long bytes) {
        add(c, fresh ? "install" : "update", 1, null);
        add(c, "bytes", bytes, null);
        points(c, fresh ? 20 : 5);
    }

    static void saved(Context c, long n) { add(c, "saved", n, null); }
    static void opened(Context c, App a) { add(c, "open", 1, a.pkg); }

    /** Poore saal ka jod: KEYS ke kram me. */
    static long[] year(Context c, String year) {
        long[] v = new long[KEYS.length];
        for (int m = 1; m <= 12; m++) {
            JSONObject o = of(c, String.format(java.util.Locale.US, "%s-%02d", year, m));
            for (int i = 0; i < v.length; i++) v[i] += o.optLong(KEYS[i]);
        }
        return v;
    }

    /** JK Store se sabse zyada kholi app; months ek ya zyada. */
    static App top(Context c, String... months) {
        java.util.Map<String, Integer> n = new java.util.HashMap<>();
        for (String m : months) {
            JSONObject a = of(c, m).optJSONObject("apps");
            if (a != null) for (java.util.Iterator<String> i = a.keys(); i.hasNext(); ) { String k = i.next(); n.put(k, (n.containsKey(k) ? n.get(k) : 0) + a.optInt(k)); }
        }
        App best = null;
        for (App a : Catalog.apps) if (n.containsKey(a.pkg) && (best == null || n.get(a.pkg) > n.get(best.pkg))) best = a;
        return best;
    }

    // ---------------------------------------------------------------- streak aur points

    /** Aaj app khuli. true = aaj ki pehli baar. */
    static boolean visit(Context c) {
        int d = day(), last = p(c).getInt("last", 0);
        if (d <= last) return false;
        int run = d == last + 1 ? p(c).getInt("streak", 0) + 1 : 1;
        p(c).edit().putInt("last", d).putInt("streak", run).putInt("best", Math.max(run, p(c).getInt("best", 0))).putInt("days", p(c).getInt("days", 0) + 1).apply();
        points(c, 10 + 2 * Math.min(run, 7));
        return true;
    }

    static void pack(Context c) { p(c).edit().putInt("packs", p(c).getInt("packs", 0) + 1).apply(); points(c, 10); }

    static int streak(Context c) { return day() <= p(c).getInt("last", 0) + 1 ? p(c).getInt("streak", 0) : 0; }
    static int points(Context c) { return p(c).getInt("points", 0); }
    static void points(Context c, int more) {
        int was = level(c);
        p(c).edit().putInt("points", points(c) + more).apply();
        if (level(c) > was) Sound.play(c, Sound.BADGE);
    }

    static int level(Context c) {
        int n = 0;
        while (n + 1 < LEVEL.length && points(c) >= LEVEL[n + 1]) n++;
        return n;
    }

    private Ledger() {}
}
