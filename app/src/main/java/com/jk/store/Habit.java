package com.jk.store;

import android.app.AppOpsManager;
import android.app.usage.UsageStats;
import android.app.usage.UsageStatsManager;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.provider.Settings;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Kaunsi app kitni chali. Permission user de tabhi; sirf JK Store ki apps dekhte hain aur sab phone me hi rehta hai. */
final class Habit {
    private static final long DAY = 86400000L;
    static final int IDLE_DAYS = 30;

    static boolean allowed(Context c) {
        AppOpsManager m = c.getSystemService(AppOpsManager.class);
        return m.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, android.os.Process.myUid(), c.getPackageName()) == AppOpsManager.MODE_ALLOWED;
    }

    static Intent screen(Context c) {
        Intent i = new Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS);
        Intent own = new Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS, Uri.parse("package:" + c.getPackageName()));
        // apna alag task: warna JK Store dobara kholne par bhi phone ki Settings hi saamne aati hai
        return (own.resolveActivity(c.getPackageManager()) != null ? own : i).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
    }

    private static Map<String, UsageStats> stats(Context c, int days) {
        if (!allowed(c)) return Collections.emptyMap();
        long now = System.currentTimeMillis();
        Map<String, UsageStats> m = c.getSystemService(UsageStatsManager.class).queryAndAggregateUsageStats(now - days * DAY, now);
        return m == null ? Collections.<String, UsageStats>emptyMap() : m;
    }

    /** Din jab se app nahi khuli; pata na ho to -1. */
    static List<App> unused(Context c) {
        List<App> out = new ArrayList<>();
        if (!allowed(c)) return out;
        Map<String, UsageStats> m = stats(c, IDLE_DAYS);
        long edge = System.currentTimeMillis() - IDLE_DAYS * DAY;
        for (App a : Catalog.apps) {
            if (a.pkg.equals(c.getPackageName()) || a.installed(c) < 0 || a.installedAt(c) > edge) continue;
            UsageStats s = m.get(a.pkg);
            if (s == null || s.getLastTimeUsed() < edge || s.getTotalTimeInForeground() == 0) out.add(a);
        }
        return out;
    }

    /** Pasand ki category ki wo apps jo phone me nahi hain. Pasand: kitni der chalayi, JK Store se kitni kholi, aur kya install hai. */
    static List<App> forYou(Context c) {
        final Map<String, Double> like = new HashMap<>();
        Map<String, UsageStats> m = stats(c, 30);
        org.json.JSONObject o = Ledger.of(c, Ledger.month(0)).optJSONObject("apps");
        for (App a : Catalog.apps) {
            if (a.pkg.equals(c.getPackageName())) continue;
            double v = a.installed(c) >= 0 ? 1 : Shelf.saved(c, a.pkg) ? .7 : 0;
            if (o != null) v += o.optInt(a.pkg) * .5;
            UsageStats s = m.get(a.pkg);
            if (s != null) v += s.getTotalTimeInForeground() / 600000.0; // 10 minute = 1
            if (v > 0) like.put(a.category, (like.containsKey(a.category) ? like.get(a.category) : 0) + v);
        }
        List<App> out = new ArrayList<>();
        for (App a : Catalog.apps) if (like.containsKey(a.category) && a.installed(c) < 0 && a.supported()) out.add(a);
        Collections.sort(out, (x, y) -> {
            int k = Double.compare(like.get(y.category), like.get(x.category));
            return k != 0 ? k : Long.compare(y.downloads, x.downloads);
        });
        return out.size() > 8 ? new ArrayList<>(out.subList(0, 8)) : out;
    }

    /** Hafte me ek baar: na chali apps. Naye mahine me ek baar: pichle mahine ki report. */
    static void remind(Context c) {
        android.content.SharedPreferences p = Ledger.p(c);
        String m = Ledger.month(1);
        if (!m.equals(p.getString("told_month", "")) && Ledger.of(c, m).length() > 0) {
            p.edit().putString("told_month", m).apply();
            Notify.plain(c, "report", Lang.t("Mahine ki report taiyar hai"), Lang.t("Pichle mahine kya install hua aur kitna data laga, dekho."), new Intent(c, ReportActivity.class));
        }
        if (!UpdateJob.prefs(c).getBoolean("remind", true) || Ledger.day() - p.getInt("told_idle", 0) < 7) return;
        List<App> l = unused(c);
        if (l.isEmpty()) return;
        p.edit().putInt("told_idle", Ledger.day()).apply();
        Notify.plain(c, "idle", Lang.f(l.size() == 1 ? "%d app 30 din se nahi khuli" : "%d apps 30 din se nahi khuli", l.size()), Lang.t("Zaroorat na ho to hata kar jagah bacha lo."), new Intent(c, ReportActivity.class).putExtra("idle", true));
    }

    private Habit() {}
}
