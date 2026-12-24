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
    final List<String> shots = new ArrayList<>();
    final List<String> abis = new ArrayList<>();
    final List<String[]> history = new ArrayList<>(); // version, tareekh, kya badla; naya upar

    static App from(JSONObject o, String base) throws JSONException {
        App a = new App();
        a.pkg = o.getString("package");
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
        }
        return a;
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
        return v >= 0 && v < versionCode;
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
