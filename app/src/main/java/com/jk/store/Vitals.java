package com.jk.store;

import android.app.Activity;
import android.app.ActivityManager;
import android.app.Application;
import android.content.ComponentCallbacks2;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import java.io.IOException;
import java.lang.ref.WeakReference;
import java.net.HttpURLConnection;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * App ki nabz: chalte-chalte asli naap. Shuru hone ka samay, page khulne ka samay, atakna, crash, memory, internet.
 * App dikh rahi ho tabhi naapta hai, isliye battery par bojh nahi. Sab isi phone me.
 */
final class Vitals {
    static final String CRASH = "crash", FREEZE = "freeze", MEMORY = "memory", NET = "net", ERROR = "error", SECURITY = "security", FIX = "fix";
    private static final int FROZEN = 2500; // itne ms tak main thread chup = atki
    private static final long DAY = 86400000L;
    private static final Handler UI = new Handler(Looper.getMainLooper());
    private static final List<WeakReference<Activity>> GONE = new ArrayList<>();
    private static Context app;
    private static int shown;
    private static boolean measured;
    private static volatile long beat;
    private static Thread watch;

    static SharedPreferences p(Context c) { return c.getSharedPreferences("vitals", Context.MODE_PRIVATE); }

    /** Ek baar, app ke pehle hisse ke saath. */
    static void start(Context c) {
        if (app != null) return;
        app = c;
        ((Application) c).registerComponentCallbacks(new ComponentCallbacks2() {
            @Override public void onTrimMemory(int level) {
                if (level == TRIM_MEMORY_RUNNING_CRITICAL || level == TRIM_MEMORY_COMPLETE) event(app, MEMORY, "Phone me memory bahut kam, level " + level);
                if (level >= TRIM_MEMORY_RUNNING_LOW) Images.trim(); // turant jagah do: photo dobara phone se aa jaati hain
            }
            @Override public void onLowMemory() { event(app, MEMORY, "Phone ki memory khatm ho rahi hai"); Images.trim(); }
            @Override public void onConfigurationChanged(Configuration n) {}
        });
        ((Application) c).registerActivityLifecycleCallbacks(new Application.ActivityLifecycleCallbacks() {
            @Override public void onActivityCreated(Activity a, Bundle b) {
                long t = SystemClock.elapsedRealtime();
                a.getWindow().getDecorView().getViewTreeObserver().addOnPreDrawListener(new android.view.ViewTreeObserver.OnPreDrawListener() {
                    @Override public boolean onPreDraw() {
                        a.getWindow().getDecorView().getViewTreeObserver().removeOnPreDrawListener(this);
                        long now = SystemClock.elapsedRealtime();
                        if (!measured) {
                            measured = true;
                            long born = android.os.Process.getStartElapsedRealtime();
                            if (t - born < 5000 && a instanceof MainActivity) push("start", now - born, 10); // job se pehle hi jaagi app ki ginti nahi
                        } else push("screen", now - t, 30);
                        return true;
                    }
                });
            }
            @Override public void onActivityStarted(Activity a) { if (shown++ == 0) watch(); frames(a); }
            @Override public void onActivityStopped(Activity a) { if (--shown == 0) save(); }
            @Override public void onActivityDestroyed(Activity a) { synchronized (GONE) { GONE.add(new WeakReference<>(a)); if (GONE.size() > 40) GONE.remove(0); } }
            @Override public void onActivityResumed(Activity a) {}
            @Override public void onActivityPaused(Activity a) {}
            @Override public void onActivitySaveInstanceState(Activity a, Bundle b) {}
        });
    }

    // ---------------------------------------------------------------- atakna

    /** Har second main thread se jawab; na mile to kahan atka, wo bhi likho. App chhupte hi thread khatm. */
    private static void watch() {
        if (watch != null && watch.isAlive()) return;
        watch = new Thread(() -> {
            boolean told = false;
            beat = SystemClock.uptimeMillis();
            while (shown > 0) {
                UI.post(() -> beat = SystemClock.uptimeMillis());
                SystemClock.sleep(1000);
                long quiet = SystemClock.uptimeMillis() - beat;
                if (quiet > FROZEN && !told && !android.os.Debug.isDebuggerConnected()) {
                    told = true;
                    StackTraceElement[] s = Looper.getMainLooper().getThread().getStackTrace();
                    String at = s.length == 0 ? "" : s[0].toString();
                    for (StackTraceElement e : s) if (e.getClassName().startsWith("com.jk.store")) { at = e.toString(); break; }
                    event(app, FREEZE, "App " + quiet + " ms atki: " + at);
                } else if (quiet < 1500) told = false;
            }
        }, "vitals");
        watch.setDaemon(true);
        watch.start();
    }

    private static long drawn, slow;

    private static void frames(Activity a) {
        if (a.getWindow().getDecorView().getTag(R.id.frames) != null) return;
        a.getWindow().getDecorView().setTag(R.id.frames, true);
        a.getWindow().addOnFrameMetricsAvailableListener((w, m, lost) -> {
            if (m.getMetric(android.view.FrameMetrics.FIRST_DRAW_FRAME) == 1) return;
            drawn++;
            if (m.getMetric(android.view.FrameMetrics.TOTAL_DURATION) > 32000000L) slow++; // 2 frame se zyada der
        }, UI);
    }

    private static void save() {
        SharedPreferences p = p(app);
        long a = p.getLong("drawn", 0) + drawn, b = p.getLong("slow", 0) + slow;
        if (a > 40000) { a /= 2; b /= 2; } // purana asar dheere-dheere kam
        p.edit().putLong("drawn", a).putLong("slow", b).apply();
        drawn = slow = 0;
    }

    /** {kul frame, dheere frame} */
    static long[] frames(Context c) { return new long[] {p(c).getLong("drawn", 0) + drawn, p(c).getLong("slow", 0) + slow}; }

    // ---------------------------------------------------------------- memory

    /** Band ho chuke page jo ab bhi memory me hain. Safai ke baad bhi bachein to leak ka shak. */
    static int leaked() {
        for (int i = 0; i < 3; i++) { Runtime.getRuntime().gc(); System.runFinalization(); SystemClock.sleep(150); }
        int n = 0;
        synchronized (GONE) {
            for (int i = GONE.size() - 1; i >= 0; i--) if (GONE.get(i).get() == null) GONE.remove(i); else n++;
        }
        return n;
    }

    static int closed() { synchronized (GONE) { return GONE.size(); } }

    // ---------------------------------------------------------------- internet

    /** Har request ka asli samay aur nateeja; UI jaisa hi code wapas. */
    static int answer(HttpURLConnection h) throws IOException {
        long t = SystemClock.elapsedRealtime();
        try {
            int code = h.getResponseCode();
            push("net", code < 400 || code == 416 ? SystemClock.elapsedRealtime() - t : -code, 50);
            return code;
        } catch (java.net.SocketTimeoutException e) {
            push("net", -1, 50);
            throw e;
        } catch (IOException e) {
            push("net", e instanceof javax.net.ssl.SSLException ? -3 : -2, 50);
            if (e instanceof javax.net.ssl.SSLException && app != null) event(app, SECURITY, "Surakshit connection nahi bana: " + h.getURL().getHost());
            throw e;
        }
    }

    // ---------------------------------------------------------------- naap aur ghatna

    /** Aakhri kuch naap; sabse naya ant me. */
    static synchronized long[] ring(Context c, String key) {
        String s = p(c).getString("r_" + key, "");
        if (s.isEmpty()) return new long[0];
        String[] x = s.split(",");
        long[] v = new long[x.length];
        for (int i = 0; i < x.length; i++) try { v[i] = Long.parseLong(x[i]); } catch (NumberFormatException e) { p(c).edit().remove("r_" + key).apply(); return new long[0]; }
        return v;
    }

    private static synchronized void push(String key, long v, int max) {
        if (app == null) return;
        long[] old = ring(app, key);
        StringBuilder b = new StringBuilder();
        for (int i = Math.max(0, old.length - max + 1); i < old.length; i++) b.append(old[i]).append(',');
        p(app).edit().putString("r_" + key, b.append(v).toString()).apply();
    }

    static final class Event { long time; String kind, text; }

    static synchronized List<Event> events(Context c) {
        List<Event> out = new ArrayList<>();
        try {
            JSONArray a = new JSONArray(p(c).getString("events", "[]"));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                Event e = new Event();
                e.time = o.getLong("t");
                e.kind = o.getString("k");
                e.text = o.getString("x");
                out.add(e);
            }
        } catch (JSONException e) {
            p(c).edit().remove("events").apply();
        }
        return out;
    }

    static synchronized void event(Context c, String kind, String text) {
        try {
            JSONArray old = new JSONArray(p(c).getString("events", "[]")), a = new JSONArray();
            a.put(new JSONObject().put("t", System.currentTimeMillis()).put("k", kind).put("x", text.length() > 240 ? text.substring(0, 240) : text));
            for (int i = 0; i < old.length() && a.length() < 80; i++) a.put(old.get(i));
            p(c).edit().putString("events", a.toString()).commit(); // crash me bhi likha jaaye
        } catch (JSONException e) {
            android.util.Log.w("JKStore", "event", e);
        }
    }

    static int count(Context c, String kind, int days) {
        long from = System.currentTimeMillis() - days * DAY;
        int n = 0;
        for (Event e : events(c)) if (e.kind.equals(kind) && e.time > from) n++;
        return n;
    }

    static String last(Context c, String kind) {
        for (Event e : events(c)) if (e.kind.equals(kind)) return e.text;
        return "";
    }

    static void crash(Context c, Throwable e) {
        Throwable r = e;
        while (r.getCause() != null && r.getCause() != r) r = r.getCause();
        String at = "";
        for (StackTraceElement s : r.getStackTrace()) if (s.getClassName().startsWith("com.jk.store")) { at = " @ " + s; break; }
        event(c, CRASH, r.getClass().getSimpleName() + at);
    }

    /** Diary ki har galti. Internet wali alag ginti me hain. */
    static void failed(Context c, String what, Throwable e) {
        if (e instanceof IOException && !what.equals("install") && !what.equals("delta") && !what.equals("log generate")) return;
        event(c, ERROR, what + ": " + e.getClass().getSimpleName());
    }

    static ActivityManager am(Context c) { return c.getSystemService(ActivityManager.class); }

    private Vitals() {}
}
