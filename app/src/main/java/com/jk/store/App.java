package com.jk.store;

import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Build;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Store ki ek app. */
final class App {
    String pkg, name, developer, category, summary, description, whatsNew, versionName, sha256, apk, icon, updated;
    long versionCode, size, downloads, ratings;
    double rating;
    int minSdk;
    String video, before, after;       // trailer aur "pehle aur baad me" ki do photo
    boolean kids, trial;               // trial = beta tester club ka version
    App beta;                          // isi app ka aane wala version, ho to
    double ram;                        // kam se kam RAM (GB), pata ho to
    final List<String> tags = new ArrayList<>(); // mood wali khoj: quick, friends, offline…
    final List<String> news = new ArrayList<>(); // naye version ki photo
    final List<String> perms = new ArrayList<>();
    final List<Delta> deltas = new ArrayList<>();
    final List<String> shots = new ArrayList<>();
    final List<String> abis = new ArrayList<>();
    final List<String[]> history = new ArrayList<>(); // version, tareekh, kya badla; naya upar
    final List<App> older = new ArrayList<>();        // history ke barabar; jiski file ab nahi hai wo null

    final List<Patch> patches = new ArrayList<>();    // version badle bina aaye chhote sudhar; naya upar

    /** Patch: app khulte hi apne aap aata hai, version wahi rehta hai. words = Lang ke kram me (Hinglish ki jagah English). */
    static final class Patch { int n; long code; String version, day; final String[] words = new String[Lang.NAMES.length]; }

    private static String lines(JSONArray a) throws JSONException {
        StringBuilder b = new StringBuilder();
        for (int i = 0; a != null && i < a.length(); i++) b.append(i == 0 ? "- " : "\n- ").append(a.getString(i));
        return b.toString();
    }

    /** Purane version se naye tak sirf badla hua hissa. */
    static final class Delta { long from, size; String fromSha, url; }

    static boolean safe(String pkg) { return pkg != null && pkg.matches("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+") && pkg.length() < 200; }

    /** Haath me aayi file se bani jaankari; list me app ho to baaki baatein wahin se. */
    static App file(App like, String pkg, String name, String versionName, long versionCode, long size, String sha, int minSdk) {
        App a = new App();
        a.pkg = pkg; a.name = name; a.versionName = versionName == null ? "" : versionName; a.versionCode = versionCode; a.size = size; a.sha256 = sha; a.minSdk = minSdk;
        a.developer = like == null ? "JK" : like.developer; a.category = like == null ? "Apps" : like.category; a.icon = like == null ? "" : like.icon;
        a.summary = a.description = a.whatsNew = a.updated = a.apk = a.video = a.before = a.after = "";
        return a;
    }

    static App from(JSONObject o, String base) throws JSONException {
        App a = new App();
        a.pkg = o.getString("package");
        if (!safe(a.pkg)) throw new JSONException("package theek nahi"); // isi naam se file banti hai: "../" jaisa kuch na aaye
        a.name = o.getString("name");
        a.developer = o.optString("developer");
        a.category = o.optString("category", "Apps");
        a.summary = o.optString("summary");
        a.description = o.optString("description");
        a.whatsNew = o.optString("whatsNew");
        a.versionName = o.optString("versionName");
        a.versionCode = o.getLong("versionCode");
        a.minSdk = o.optInt("minSdk", 1);
        a.size = o.optLong("size");
        a.downloads = o.optLong("downloads");
        a.rating = o.optDouble("rating", 0);
        a.ratings = o.optLong("ratings");
        a.sha256 = o.getString("sha256");
        if (!a.sha256.matches("[0-9a-fA-F]{64}") || a.versionCode < 0 || a.size < 0) throw new JSONException(a.pkg + ": jaankari theek nahi");
        a.updated = o.optString("updated");
        a.apk = abs(o.getString("apk"), base);
        a.icon = abs(o.optString("icon"), base);
        JSONArray s = o.optJSONArray("screenshots");
        for (int i = 0; s != null && i < s.length(); i++) a.shots.add(abs(s.getString(i), base));
        JSONArray n = o.optJSONArray("abis");
        for (int i = 0; n != null && i < n.length(); i++) a.abis.add(n.getString(i));
        JSONArray h = o.optJSONArray("history");
        for (int i = 0; h != null && i < h.length(); i++) {
            JSONObject x = h.getJSONObject(i);
            a.history.add(new String[] {x.optString("versionName"), x.optString("updated"), x.optString("whatsNew")});
            a.older.add(x.optString("apk").isEmpty() || x.optString("sha256").isEmpty() ? null : a.at(x, base));
        }
        JSONArray q = o.optJSONArray("patches");
        for (int i = 0; q != null && i < q.length(); i++) {
            JSONObject x = q.getJSONObject(i);
            Patch y = new Patch();
            y.n = x.optInt("n");
            y.code = x.optLong("code");
            y.version = x.optString("v");
            y.day = x.optString("date");
            String en = lines(x.optJSONArray("en"));
            String[] all = {en, en, lines(x.optJSONArray("hi")), lines(x.optJSONArray("gu"))};
            for (int k = 0; k < all.length; k++) y.words[k] = all[k].isEmpty() ? en : all[k];
            a.patches.add(y);
        }
        a.video = abs(o.optString("video"), base);
        a.before = abs(o.optString("before"), base);
        a.after = abs(o.optString("after"), base);
        a.kids = o.optBoolean("kids");
        a.ram = o.optDouble("ram", 0);
        JSONArray t = o.optJSONArray("tags");
        for (int i = 0; t != null && i < t.length(); i++) a.tags.add(t.getString(i));
        JSONArray w = o.optJSONArray("news");
        for (int i = 0; w != null && i < w.length(); i++) a.news.add(abs(w.getString(i), base));
        JSONArray m = o.optJSONArray("permissions");
        for (int i = 0; m != null && i < m.length(); i++) a.perms.add(m.getString(i));
        JSONArray d = o.optJSONArray("deltas");
        for (int i = 0; d != null && i < d.length(); i++) {
            JSONObject x = d.getJSONObject(i);
            Delta y = new Delta();
            y.from = x.getLong("from");
            y.fromSha = x.getString("fromSha");
            y.size = x.optLong("size");
            y.url = abs(x.getString("url"), base);
            a.deltas.add(y);
        }
        JSONObject b = o.optJSONObject("beta");
        if (b != null) {
            a.beta = a.at(b, base);
            a.beta.trial = true;
            a.beta.whatsNew = b.optString("whatsNew");
            a.beta.updated = b.optString("updated");
            a.beta.beta = null;
        }
        return a;
    }

    /** Yahi app, kisi aur version me. */
    private App at(JSONObject x, String base) throws JSONException {
        App o = new App();
        o.pkg = pkg; o.name = name; o.developer = developer; o.category = category; o.summary = summary; o.description = description;
        o.whatsNew = x.optString("whatsNew"); o.updated = x.optString("updated"); o.icon = icon; o.video = video; o.before = before; o.after = after;
        o.downloads = downloads; o.rating = rating; o.ratings = ratings; o.kids = kids;
        o.versionName = x.optString("versionName");
        o.versionCode = x.getLong("versionCode");
        o.minSdk = x.optInt("minSdk", minSdk);
        o.size = x.optLong("size");
        o.sha256 = x.getString("sha256");
        o.apk = abs(x.getString("apk"), base);
        o.shots.addAll(shots); o.tags.addAll(tags); o.news.addAll(news); o.ram = ram;
        JSONArray n = x.optJSONArray("abis");
        for (int i = 0; n != null && i < n.length(); i++) o.abis.add(n.getString(i));
        JSONArray m = x.optJSONArray("permissions");
        if (m == null) o.perms.addAll(perms);
        for (int i = 0; m != null && i < m.length(); i++) o.perms.add(m.getString(i));
        o.history.addAll(history);
        o.older.addAll(older);
        return o;
    }

    private static String abs(String u, String base) {
        return u.isEmpty() || u.startsWith("https://") ? u : base + u;
    }

    /** Phone me installed version, ya -1. */
    long installed(Context c) {
        try {
            return Compat.versionCode(c.getPackageManager().getPackageInfo(pkg, 0));
        } catch (PackageManager.NameNotFoundException e) {
            return -1;
        }
    }

    String installedName(Context c) {
        try {
            String v = c.getPackageManager().getPackageInfo(pkg, 0).versionName;
            return v == null ? String.valueOf(installed(c)) : v;
        } catch (PackageManager.NameNotFoundException e) {
            return "";
        }
    }

    /** Aakhri baar kab install ya update hui. */
    long installedAt(Context c) {
        try {
            return c.getPackageManager().getPackageInfo(pkg, 0).lastUpdateTime;
        } catch (PackageManager.NameNotFoundException e) {
            return 0;
        }
    }

    boolean hasUpdate(Context c) {
        long v = installed(c);
        return v >= 0 && v < versionCode && !skipped(c);
    }

    /** "Ye version mat dikhao": sirf isi version ke liye; agla aate hi phir dikhega. */
    boolean skipped(Context c) { return UpdateJob.prefs(c).getLong("skip_" + pkg, -1) == versionCode; }

    /** Khud purana version lagaya: Update button dikhega, par apne aap naya nahi lagega. */
    boolean keptOld(Context c) { return UpdateJob.prefs(c).getLong("old_" + pkg, -1) == versionCode; }

    /** Phone wali file se naya version banane ka chhota rasta, ho to. */
    Delta delta(Context c) {
        long v = installed(c);
        for (Delta d : deltas) if (d.from == v && d.size < size) return d;
        return null;
    }

    boolean supported() {
        if (Build.VERSION.SDK_INT < minSdk) return false;
        if (abis.isEmpty()) return true;
        for (String s : Build.SUPPORTED_ABIS) if (abis.contains(s)) return true;
        return false;
    }

    static String stars(double r) { return String.format(java.util.Locale.US, "%.1f ★", r); }

    /** 950, 1.2K, 35K, 2.1M */
    String downloadsText() {
        if (downloads < 1000) return String.valueOf(downloads);
        double n = downloads < 1000000 ? downloads / 1000.0 : downloads / 1000000.0;
        n = Math.floor(n * 10) / 10;
        return String.format(java.util.Locale.US, n < 10 && n != Math.floor(n) ? "%.1f" : "%.0f", n >= 10 ? Math.floor(n) : n)
                + (downloads < 1000000 ? "K" : "M");
    }

    String sizeText() {
        return size < 1048576 ? Math.max(1, size / 1024) + " KB"
                : String.format(java.util.Locale.US, "%.1f MB", size / 1048576.0);
    }
}
