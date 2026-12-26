package com.jk.store;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.app.usage.UsageEvents;
import android.app.usage.UsageStatsManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.SystemClock;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Khel ka hisaab: kitni der khela, phone taiyar hai ya nahi, aur lambe khel me aaram ki yaad. Sab phone me hi. */
public final class Play extends BroadcastReceiver {
    static final int DAYS = 7;
    private static final long MIN = 60000L;

    static List<App> games(Context c, boolean installed) {
        List<App> out = new ArrayList<>();
        for (App a : Catalog.apps) if (Shelf.game(a) && (!installed || a.installed(c) >= 0)) out.add(a);
        return out;
    }

    /** Ek game ka hisaab: har din ka samay (aaj sabse aakhri), kitni baar, aur aakhri baar kab. */
    static final class Time { final long[] day = new long[DAYS]; int times; long last; long sum() { long n = 0; for (long x : day) n += x; return n; } }

    static Map<String, Time> week(Context c) {
        Map<String, Time> out = new HashMap<>();
        for (App a : games(c, true)) out.put(a.pkg, new Time());
        if (out.isEmpty() || !Habit.allowed(c)) return out;
        Calendar k = Calendar.getInstance();
        k.set(Calendar.HOUR_OF_DAY, 0);
        k.set(Calendar.MINUTE, 0);
        k.set(Calendar.SECOND, 0);
        k.set(Calendar.MILLISECOND, 0);
        long now = System.currentTimeMillis(), today = k.getTimeInMillis(), from = today - (DAYS - 1) * 86400000L;
        Map<String, Long> open = new HashMap<>();
        UsageEvents e = c.getSystemService(UsageStatsManager.class).queryEvents(from, now);
        UsageEvents.Event x = new UsageEvents.Event();
        while (e != null && e.hasNextEvent()) {
            e.getNextEvent(x);
            Time t = out.get(x.getPackageName());
            if (t == null) continue;
            if (x.getEventType() == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                if (x.getTimeStamp() - t.last > MIN) t.times++; // ek hi khel me screen badalna alag baar nahi
                open.put(x.getPackageName(), x.getTimeStamp());
                t.last = x.getTimeStamp();
            } else if (x.getEventType() == UsageEvents.Event.MOVE_TO_BACKGROUND) {
                Long s = open.remove(x.getPackageName());
                if (s != null) t.day[slot(s, today)] += Math.max(0, x.getTimeStamp() - s);
                t.last = x.getTimeStamp();
            }
        }
        for (Map.Entry<String, Long> o : open.entrySet()) { Time t = out.get(o.getKey()); t.day[slot(o.getValue(), today)] += now - o.getValue(); t.last = now; }
        return out;
    }

    private static int slot(long at, long today) { return at >= today ? DAYS - 1 : Math.max(0, DAYS - 2 - (int) ((today - 1 - at) / 86400000L)); }

    /** "1 ghanta 20 min" */
    static String span(long ms) {
        long m = ms / MIN;
        return m < 60 ? Lang.f("%d min", m) : m % 60 == 0 ? Lang.f("%d ghante", m / 60) : Lang.f("%d ghante %d min", m / 60, m % 60);
    }

    /** Pichli baar kheli pehle; samay pata na ho to jo JK Store se kholi. */
    static List<App> recent(Context c, Map<String, Time> w) {
        List<App> l = games(c, true);
        org.json.JSONObject o = Ledger.of(c, Ledger.month(0)).optJSONObject("apps");
        Collections.sort(l, (a, b) -> {
            int k = Long.compare(w.get(b.pkg).last, w.get(a.pkg).last);
            return k != 0 || o == null ? k : o.optInt(b.pkg) - o.optInt(a.pkg);
        });
        return l;
    }

    // ---------------------------------------------------------------- phone ki haalat

    static final class Health {
        int battery, heat; // %, digree
        boolean charging;
        long ram, ramAll, room;
        final List<String> bad = new ArrayList<>();
    }

    static Health health(Context c) {
        Health h = new Health();
        Intent b = c.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
        if (b != null) {
            h.battery = 100 * b.getIntExtra(BatteryManager.EXTRA_LEVEL, 0) / Math.max(1, b.getIntExtra(BatteryManager.EXTRA_SCALE, 100));
            h.heat = b.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0) / 10;
            h.charging = b.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) != 0;
        }
        android.app.ActivityManager.MemoryInfo m = new android.app.ActivityManager.MemoryInfo();
        c.getSystemService(android.app.ActivityManager.class).getMemoryInfo(m);
        h.ram = m.availMem;
        h.ramAll = m.totalMem;
        h.room = c.getFilesDir().getUsableSpace();
        if (b != null && h.battery < 20 && !h.charging) h.bad.add("Battery kam hai. Charger laga lo.");
        if (h.heat >= 42) h.bad.add("Phone garam hai. Thodi der rukna behtar hai.");
        if (m.lowMemory || h.ram < h.ramAll / 8) h.bad.add("RAM kam bachi hai. Baaki apps band kar do.");
        if (h.room < 500L << 20) h.bad.add("Phone me jagah kam hai.");
        return h;
    }

    /** Game kholo; phone taiyar na ho to pehle batao. */
    static void start(BaseActivity a, App g) {
        Health h = health(a);
        Runnable go = () -> { Diary.note("PLAY", g.pkg); watch(a.getApplicationContext()); Installer.open(a, g); };
        if (h.bad.isEmpty() || a.cover != null || !a.prefs().getBoolean("gamemode", true)) { go.run(); return; }
        Cover.sheet(a, c -> {
            c.panel.addView(a.text("Khelne se pehle", 21, R.color.ink, true), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 4, 24, 10));
            for (String s : h.bad) c.panel.addView(a.text("•  " + Lang.t(s), 16, R.color.ink, false), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 0, 24, 8));
            android.widget.TextView b = a.button("Phir bhi khelo", true);
            b.setOnClickListener(v -> { a.buzz(v); c.close(); go.run(); });
            c.panel.addView(b, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 10, 24, 0));
        });
    }

    // ---------------------------------------------------------------- aaram ki yaad

    private static long limit(Context c) { return UpdateJob.prefs(c).getInt("rest_min", 60) * MIN; }

    /** Limit poori hone par ek jaanch; ghadi ki exact permission nahi chahiye, thodi der ho to chalega. */
    static void watch(Context c) { later(c, limit(c) + MIN / 2); }

    private static void later(Context c, long in) {
        if (!UpdateJob.prefs(c).getBoolean("rest", true) || !Habit.allowed(c)) return;
        PendingIntent p = PendingIntent.getBroadcast(c, 5, new Intent(c, Play.class), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        c.getSystemService(AlarmManager.class).setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, SystemClock.elapsedRealtime() + Math.max(MIN / 2, in), p);
    }

    /** Abhi khel raha ho aur limit poori ho gayi ho to yaad dilao. 5 minute ka break ginti nayi kar deta hai. */
    static void check(Context c) {
        if (!UpdateJob.prefs(c).getBoolean("rest", true) || !Habit.allowed(c)) return;
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(c);
        java.util.Set<String> mine = new java.util.HashSet<>();
        for (App a : games(c, true)) mine.add(a.pkg);
        if (mine.isEmpty()) return;
        long now = System.currentTimeMillis(), begin = 0, left = 0;
        String at = null;
        UsageEvents e = c.getSystemService(UsageStatsManager.class).queryEvents(now - 6 * 60 * MIN, now);
        UsageEvents.Event x = new UsageEvents.Event();
        while (e != null && e.hasNextEvent()) {
            e.getNextEvent(x);
            if (!mine.contains(x.getPackageName())) continue;
            if (x.getEventType() == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                if (begin == 0 || at == null && x.getTimeStamp() - left > 5 * MIN) begin = x.getTimeStamp();
                at = x.getPackageName();
            } else if (x.getEventType() == UsageEvents.Event.MOVE_TO_BACKGROUND && x.getPackageName().equals(at)) {
                at = null;
                left = x.getTimeStamp();
            }
        }
        if (at == null || !c.getSystemService(android.os.PowerManager.class).isInteractive()) return;
        long run = now - begin, told = UpdateJob.prefs(c).getLong("rest_told", 0);
        if (run < limit(c)) { later(c, limit(c) - run); return; }
        if (now - told >= limit(c) - MIN) {
            UpdateJob.prefs(c).edit().putLong("rest_told", now).apply();
            Notify.rest(c, run);
        }
        later(c, limit(c));
    }

    @Override public void onReceive(Context c, Intent i) {
        Context app = c.getApplicationContext();
        Lang.load(app);
        PendingResult r = goAsync();
        new Thread(() -> {
            try { check(app); } catch (RuntimeException e) { Diary.fail("rest", e); } finally { r.finish(); }
        }).start();
    }
}
