package com.jk.store;

import android.annotation.SuppressLint;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.SystemClock;
import android.provider.Settings;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import java.util.TimeZone;

/**
 * Asli samay server se (har HTTPS jawab ke saath aata hai), phone ki ghadi se nahi. Beech ka samay phone ke us counter se
 * ginte hain jo tareekh badalne par nahi badalta. Tahevar aur broadcast isi se chalte hain, India time me.
 */
final class Clock {
    private static final long IST = 19800000L, DAY = 86400000L;
    @SuppressLint("StaticFieldLeak") private static volatile Context app; // application context
    private static long server, up, saved;
    private static int boot = -2;

    static synchronized void start(Context c) {
        if (app != null) return;
        app = c.getApplicationContext();
        SharedPreferences p = p();
        server = p.getLong("server", 0);
        up = p.getLong("up", 0);
        boot = p.getInt("boot", -2);
        saved = server;
    }

    private static SharedPreferences p() { return app.getSharedPreferences("clock", Context.MODE_PRIVATE); }
    private static int bootNow() { return Settings.Global.getInt(app.getContentResolver(), "boot_count", -1); }

    /** Server ne abhi ka samay bataya. */
    static synchronized void heard(long ms) {
        if (app == null || ms < 1760000000000L) return;
        server = ms;
        up = SystemClock.elapsedRealtime();
        int b = bootNow();
        if (b == boot && Math.abs(ms - saved) < 60000) return;
        boot = b;
        saved = ms;
        p().edit().putLong("server", ms).putLong("up", up).putInt("boot", b).apply();
    }

    /** Abhi ka samay; 0 = server se kabhi baat nahi hui. Phone band hokar bina net chalu hua ho to aakhri pata samay. */
    static synchronized long now() {
        if (app == null || server == 0) return 0;
        long gone = SystemClock.elapsedRealtime() - up;
        return boot == bootNow() && gone >= 0 ? server + gone : server;
    }

    /** India ki tareekh, 1970 se din. 0 = pata nahi. */
    static int today() { long n = now(); return n == 0 ? 0 : (int) ((n + IST) / DAY); }

    static int day(int y, int m, int d) {
        java.util.Calendar c = java.util.Calendar.getInstance(TimeZone.getTimeZone("UTC"), Locale.US);
        c.clear();
        c.set(y, m - 1, d);
        return (int) (c.getTimeInMillis() / DAY);
    }

    /** "2026-12-25" */
    static int day(String s) {
        String[] x = s.trim().split("-");
        return day(Integer.parseInt(x[0]), Integer.parseInt(x[1]), Integer.parseInt(x[2]));
    }

    /** "2026-12-25 21:30" India time. */
    static long moment(String s) {
        String[] x = s.trim().split("[ T]+");
        String[] t = x.length > 1 ? x[1].split(":") : new String[] {"0", "0"};
        return day(x[0]) * DAY - IST + (Integer.parseInt(t[0]) * 60 + Integer.parseInt(t[1])) * 60000L;
    }

    static String date(int day, String pattern) {
        SimpleDateFormat f = new SimpleDateFormat(pattern, Locale.US);
        f.setTimeZone(TimeZone.getTimeZone("UTC"));
        return f.format(new Date(day * DAY));
    }

    static String text(long ms) {
        SimpleDateFormat f = new SimpleDateFormat("d MMM yyyy, h:mm a", Locale.US);
        f.setTimeZone(TimeZone.getTimeZone("Asia/Kolkata"));
        return f.format(new Date(ms));
    }

    private Clock() {}
}
