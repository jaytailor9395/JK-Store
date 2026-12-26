package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import java.io.File;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** User ka apna hisaab, sirf phone me: save ki hui apps, purani search, install history, badge. Aur search ki samajh. */
final class Shelf {
    private static final int MAX_LOG = 100, MAX_RECENT = 8;

    private static SharedPreferences p(Context c) { return c.getSharedPreferences("shelf", Context.MODE_PRIVATE); }

    private static Set<String> set(Context c, String k) { return new HashSet<>(p(c).getStringSet(k, Collections.emptySet())); }

    // ---------------------------------------------------------------- save (dil)

    static boolean saved(Context c, String pkg) { return p(c).getStringSet("saved", Collections.emptySet()).contains(pkg); }

    /** true = ab save hai. */
    static boolean flip(Context c, String pkg) {
        Set<String> s = set(c, "saved");
        boolean on = s.add(pkg);
        if (!on) s.remove(pkg);
        p(c).edit().putStringSet("saved", s).apply();
        return on;
    }

    // ---------------------------------------------------------------- search

    static List<String> recent(Context c) {
        List<String> out = new ArrayList<>();
        for (String s : p(c).getString("recent", "").split("\n")) if (!s.isEmpty()) out.add(s);
        return out;
    }

    static void searched(Context c, String q) {
        q = q.replace('\n', ' ').trim();
        if (q.length() < 2) return;
        LinkedHashSet<String> s = new LinkedHashSet<>();
        s.add(q);
        for (String old : recent(c)) if (!old.equalsIgnoreCase(q) && s.size() < MAX_RECENT) s.add(old);
        p(c).edit().putString("recent", android.text.TextUtils.join("\n", s)).apply();
    }

    static void forgetSearch(Context c) { p(c).edit().remove("recent").apply(); }

    private static String low(String s) { return s.toLowerCase(Locale.ROOT).trim(); }

    /** 0 = sabse sahi, 1-2 = theek, 10+ = spelling paas ki, -1 = nahi mili. */
    static int match(App a, String query) {
        String q = low(query), name = low(a.name);
        if (q.isEmpty()) return 0;
        if (name.startsWith(q)) return 0;
        String all = name + " " + low(a.summary) + " " + low(a.category) + " " + low(Lang.t(a.category)) + " " + low(a.developer);
        if (name.contains(q)) return 1;
        if (all.contains(q)) return 2;
        String[] have = all.split("[^\\p{L}\\p{M}\\p{N}]+");
        int sum = 0;
        for (String w : q.split("\\s+")) {
            int best = 99, room = w.length() >= 7 ? 2 : w.length() >= 4 ? 1 : 0;
            for (String h : have) {
                if (h.startsWith(w)) { best = 0; break; }
                best = Math.min(best, distance(w, h));
                if (h.length() > w.length()) best = Math.min(best, distance(w, h.substring(0, w.length()))); // aadha likha shabd
            }
            if (best > room) return -1;
            sum += best;
        }
        return sum == 0 ? 3 : 10 + sum;
    }

    /** Kitne akshar galat: badla, chhoota, zyada, ya do ulte. */
    static int distance(String a, String b) {
        int[][] d = new int[a.length() + 1][b.length() + 1];
        for (int i = 0; i <= a.length(); i++) d[i][0] = i;
        for (int j = 0; j <= b.length(); j++) d[0][j] = j;
        for (int i = 1; i <= a.length(); i++) for (int j = 1; j <= b.length(); j++) {
            int k = a.charAt(i - 1) == b.charAt(j - 1) ? 0 : 1;
            d[i][j] = Math.min(Math.min(d[i - 1][j], d[i][j - 1]) + 1, d[i - 1][j - 1] + k);
            if (i > 1 && j > 1 && a.charAt(i - 1) == b.charAt(j - 2) && a.charAt(i - 2) == b.charAt(j - 1)) d[i][j] = Math.min(d[i][j], d[i - 2][j - 2] + 1);
        }
        return d[a.length()][b.length()];
    }

    static List<App> search(String q) {
        List<App> out = new ArrayList<>();
        final java.util.Map<App, Integer> rank = new java.util.HashMap<>();
        for (App a : Catalog.apps) {
            int r = match(a, q);
            if (r >= 0) { out.add(a); rank.put(a, r); }
        }
        Collections.sort(out, (x, y) -> rank.get(x) - rank.get(y));
        return out;
    }

    /** Likhte-likhte dikhne wale sujhaav: app ke naam, phir category. */
    static List<String> hints(String q) {
        LinkedHashSet<String> s = new LinkedHashSet<>();
        String l = low(q);
        for (App a : search(q)) if (!low(a.name).equals(l)) s.add(a.name);
        for (App a : Catalog.apps) if (low(a.category).startsWith(l) && !low(a.category).equals(l)) s.add(a.category);
        List<String> out = new ArrayList<>(s);
        return out.subList(0, Math.min(5, out.size()));
    }

    // ---------------------------------------------------------------- aaj ki app, top 10

    /** Har din sabke phone par wahi ek app; naya din, nayi app. */
    static App today() {
        List<App> all = new ArrayList<>();
        for (App a : Catalog.apps) if (a.supported()) all.add(a);
        if (all.isEmpty()) return null;
        Collections.sort(all, (x, y) -> x.pkg.compareTo(y.pkg));
        long now = System.currentTimeMillis(), day = (now + java.util.TimeZone.getDefault().getOffset(now)) / 86400000L;
        return all.get((int) (day % all.size()));
    }

    static List<App> top(int max) {
        List<App> all = new ArrayList<>(Catalog.apps);
        Collections.sort(all, (x, y) -> Long.compare(y.downloads, x.downloads));
        return all.subList(0, Math.min(max, all.size()));
    }

    // ---------------------------------------------------------------- category me nayi app

    static boolean fresh(Context c, String category) {
        if (Catalog.apps.isEmpty()) return false;
        if (!p(c).contains("known")) { // pehli baar: sab kuch naya hai, isliye nishan kisi par nahi
            Set<String> s = new HashSet<>();
            for (App a : Catalog.apps) s.add(a.pkg);
            p(c).edit().putStringSet("known", s).apply();
            return false;
        }
        Set<String> s = p(c).getStringSet("known", Collections.emptySet());
        for (App a : Catalog.apps) if (a.category.equals(category) && !s.contains(a.pkg)) return true;
        return false;
    }

    static void looked(Context c, String category) {
        if (!p(c).contains("known")) return;
        Set<String> s = set(c, "known");
        boolean more = false;
        for (App a : Catalog.apps) if (a.category.equals(category)) more |= s.add(a.pkg);
        if (more) p(c).edit().putStringSet("known", s).apply();
    }

    // ---------------------------------------------------------------- install aur update ki history

    static final class Entry { String pkg, name, from, to; long time; }

    static synchronized List<Entry> log(Context c) {
        List<Entry> out = new ArrayList<>();
        try {
            JSONArray a = new JSONArray(p(c).getString("log", "[]"));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                Entry e = new Entry();
                e.pkg = o.getString("pkg");
                e.name = o.getString("name");
                e.from = o.optString("from");
                e.to = o.optString("to");
                e.time = o.getLong("time");
                out.add(e);
            }
        } catch (JSONException e) {
            p(c).edit().remove("log").apply();
        }
        return out;
    }

    /** from khaali = nayi install. */
    static synchronized void installed(Context c, String pkg, String name, String from, String to) {
        try {
            JSONArray old = new JSONArray(p(c).getString("log", "[]")), a = new JSONArray();
            a.put(new JSONObject().put("pkg", pkg).put("name", name).put("from", from == null ? "" : from).put("to", to).put("time", System.currentTimeMillis()));
            for (int i = 0; i < old.length() && a.length() < MAX_LOG; i++) a.put(old.get(i));
            p(c).edit().putString("log", a.toString()).apply();
        } catch (JSONException e) {
            Diary.fail("install log", e);
        }
    }

    // ---------------------------------------------------------------- badge

    static final String[] BADGES = {"Pehli app", "Update hero", "5 apps", "JK Fan", "7 din lagataar", "Pack bhejne wala"};
    static final String[] HOW = {"JK Store se ek app install karo", "Ek app update karo", "5 apps install karo", "10 apps install karo", "7 din roz JK Store kholo", "Dost ko ek app pack bhejo"};
    static final int[] GOAL = {1, 1, 5, 10, 7, 1};

    /** Kitna hua; mila hua badge app hataane par bhi rehta hai. */
    static int[] progress(Context c) {
        int have = 0, updates = 0;
        for (App a : Catalog.apps) if (!a.pkg.equals(c.getPackageName()) && a.installed(c) >= 0) have++;
        Set<String> ever = new HashSet<>();
        for (Entry e : log(c)) { ever.add(e.pkg); if (!e.from.isEmpty()) updates++; }
        int n = Math.max(have, ever.size()), won = p(c).getInt("badges", 0);
        int[] v = {n, updates, n, n, Ledger.p(c).getInt("best", 0), Ledger.p(c).getInt("packs", 0)};
        for (int i = 0; i < v.length; i++) {
            if (v[i] >= GOAL[i]) won |= 1 << i;
            v[i] = (won >> i & 1) != 0 ? GOAL[i] : v[i];
        }
        if (won != p(c).getInt("badges", 0)) p(c).edit().putInt("badges", won).apply();
        return v;
    }

    // ---------------------------------------------------------------- jagah

    /** App ki file (APK) phone me kitni jagah leti hai. App ka apna data isme nahi. */
    static long bytes(Context c, String pkg) {
        try {
            ApplicationInfo i = c.getPackageManager().getApplicationInfo(pkg, 0);
            long n = new File(i.sourceDir).length();
            if (i.splitSourceDirs != null) for (String s : i.splitSourceDirs) n += new File(s).length();
            return n;
        } catch (PackageManager.NameNotFoundException e) {
            return 0;
        }
    }

    static String size(long n) {
        return n < 1048576 ? Math.max(1, n / 1024) + " KB" : n < 1073741824 ? String.format(Locale.US, "%.1f MB", n / 1048576.0) : String.format(Locale.US, "%.2f GB", n / 1073741824.0);
    }

    // ---------------------------------------------------------------- backup

    static String backup(Context c) throws JSONException {
        JSONArray a = new JSONArray();
        for (App x : Catalog.apps) if (x.installed(c) >= 0 && !x.pkg.equals(c.getPackageName())) a.put(new JSONObject().put("package", x.pkg).put("name", x.name));
        return new JSONObject().put("jkstore", 1).put("apps", a).put("saved", new JSONArray(p(c).getStringSet("saved", Collections.emptySet()))).toString(1);
    }

    /** Backup file ki apps ke package. Save ki hui apps wapas dil me. */
    static List<String> restore(Context c, String json) throws JSONException {
        JSONObject o = new JSONObject(json);
        if (o.optInt("jkstore") != 1) throw new JSONException("JK Store ka backup nahi");
        List<String> out = new ArrayList<>();
        JSONArray a = o.getJSONArray("apps");
        for (int i = 0; i < a.length(); i++) out.add(a.getJSONObject(i).getString("package"));
        JSONArray s = o.optJSONArray("saved");
        if (s != null) {
            Set<String> have = set(c, "saved");
            for (int i = 0; i < Math.min(500, s.length()); i++) have.add(s.getString(i));
            p(c).edit().putStringSet("saved", have).apply();
        }
        return out;
    }

    // ---------------------------------------------------------------- category ka apna icon aur rang

    private static final String[][] KINDS = {
        {"sport", "cricket", "football", "fitness"}, {"tool", "utilit", "product", "system"}, {"game", "puzzle", "arcade"},
        {"entertain", "video", "movie", "music", "tv", "photo", "stream"}, {"educat", "book", "news", "learn", "study"}, {"social", "chat", "communicat", "message"}};
    private static final int[] ICONS = {R.drawable.ic_c_sport, R.drawable.ic_c_tool, R.drawable.ic_c_game, R.drawable.ic_c_play, R.drawable.ic_c_book, R.drawable.ic_c_chat};
    private static final int[] TONES = {2, 1, 3, 0, 4, 5}; // BaseActivity ke rangon ki ginti

    private static int kind(String category) {
        String s = low(category);
        for (int i = 0; i < KINDS.length; i++) for (String k : KINDS[i]) if (s.contains(k)) return i;
        return -1;
    }

    static boolean game(App a) { return kind(a.category) == 2; }

    static int icon(String category) { int k = kind(category); return k < 0 ? R.drawable.ic_cats : ICONS[k]; }
    static int tone(String category) { int k = kind(category); return k < 0 ? (low(category).hashCode() & 0x7fffffff) % 6 : TONES[k]; }

    static List<String> categories() { return new ArrayList<>(new java.util.TreeSet<>(names())); }
    private static List<String> names() {
        List<String> s = new ArrayList<>();
        for (App a : Catalog.apps) s.add(a.category);
        return s;
    }

    private Shelf() {}
}
