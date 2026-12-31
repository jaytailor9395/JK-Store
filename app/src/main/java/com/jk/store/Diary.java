package com.jk.store;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.ConnectivityManager;
import android.os.Build;
import android.util.DisplayMetrics;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** App log: kya kab hua. Sirf phone me rehta hai; naam aur review ka text isme kabhi nahi likhte. */
final class Diary {
    static final String FILE = "JK-Store-log.txt", BAD = "ERROR";
    private static final long MAX = 300 * 1024;
    private static final ExecutorService BG = Executors.newSingleThreadExecutor();
    private static volatile Context app;

    /** Ek baar; crash ko bhi log me likhta hai. */
    static synchronized void start(Context c) {
        if (app != null) return;
        app = c.getApplicationContext();
        Thread.UncaughtExceptionHandler old = Thread.getDefaultUncaughtExceptionHandler();
        Thread.setDefaultUncaughtExceptionHandler((t, e) -> {
            write(line("CRASH", trace(e)));
            Vitals.crash(app, e);
            Patch.crashed(app);
            if (old != null) old.uncaughtException(t, e);
        });
        Vitals.start(app);
        note("APP", "JK Store " + Patch.version() + " shuru");
    }

    static void note(String tag, String msg) {
        if (app == null || !on(app)) return;
        String l = line(tag, msg);
        BG.execute(() -> write(l));
    }

    static void fail(String what, Throwable e) {
        android.util.Log.w("JKStore", what, e);
        note(BAD, what + ": " + e);
        if (app != null) Vitals.failed(app, what, e);
    }

    /** Share hone wale log me kabhi nahi: naam, PIN ka hash, list aur chhupi apps. */
    static final java.util.Set<String> PRIVATE = new java.util.HashSet<>(java.util.Arrays.asList("name", "face", "pin", "pin_wrong", "pin_until", "lists", "hidden"));

    static boolean on(Context c) { return UpdateJob.prefs(c).getBoolean("diary", true); }

    private static String line(String tag, String msg) {
        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date()) + "  " + tag + "  " + msg.trim().replace("\n", "\n    ") + "\n";
    }

    private static String trace(Throwable e) {
        StringWriter w = new StringWriter();
        e.printStackTrace(new PrintWriter(w));
        return w.toString();
    }

    private static File file() { return new File(app.getFilesDir(), "log.txt"); }

    private static synchronized void write(String l) {
        try {
            File f = file();
            if (f.length() > MAX) { // purana aadha hata do
                byte[] b;
                try (FileInputStream in = new FileInputStream(f)) { b = Catalog.read(in); }
                int cut = b.length / 2;
                while (cut < b.length && b[cut] != '\n') cut++;
                try (FileOutputStream out = new FileOutputStream(f)) { out.write(b, cut, b.length - cut); }
            }
            try (FileWriter w = new FileWriter(f, true)) { w.write(l); }
        } catch (IOException e) {
            android.util.Log.w("JKStore", "diary", e);
        }
    }

    static synchronized void clear() { file().delete(); }

    /** Nayi line sabse upar. */
    static synchronized List<String> lines() {
        List<String> out = new ArrayList<>();
        try (BufferedReader r = new BufferedReader(new InputStreamReader(new FileInputStream(file()), "UTF-8"))) {
            for (String l; (l = r.readLine()) != null; ) {
                if (l.startsWith("    ") && !out.isEmpty()) out.set(out.size() - 1, out.get(out.size() - 1) + "\n" + l.trim());
                else out.add(l);
            }
        } catch (IOException e) {
            // abhi log khali hai
        }
        Collections.reverse(out);
        return out;
    }

    interface Ready { void done(File f, int lines); }

    static File made(Context c) { return new File(c.getCacheDir(), FILE); }

    /** Phone, settings, JK apps, app log aur system log: sab ek file me. */
    static void generate(Context c, Ready cb) {
        BG.execute(() -> {
            File f = made(c);
            int n = 0;
            try (PrintWriter w = new PrintWriter(f, "UTF-8")) {
                DisplayMetrics m = c.getResources().getDisplayMetrics();
                ConnectivityManager net = c.getSystemService(ConnectivityManager.class);
                w.println("JK STORE LOG\n" + new Date() + "\n");
                w.println("== PHONE ==");
                w.println("JK Store " + Patch.version() + " (" + BuildConfig.VERSION_CODE + ")");
                w.println("Android " + Build.VERSION.RELEASE + " (API " + Build.VERSION.SDK_INT + "), " + Build.MANUFACTURER + " " + Build.MODEL);
                w.println("Screen " + m.widthPixels + "x" + m.heightPixels + ", density " + m.density + ", CPU " + android.text.TextUtils.join(", ", Build.SUPPORTED_ABIS));
                w.println("Khali jagah " + c.getFilesDir().getUsableSpace() / 1048576 + " MB");
                w.println("Internet " + (net.getActiveNetworkInfo() == null ? "band" : net.isActiveNetworkMetered() ? "mobile data" : "Wi-Fi"));
                w.println("Install permission " + Compat.canInstall(c) + "\n");
                w.println("== SETTINGS ==");
                SharedPreferences p = UpdateJob.prefs(c);
                for (Map.Entry<String, ?> e : new TreeMap<>(p.getAll()).entrySet())
                    if (!PRIVATE.contains(e.getKey())) w.println(e.getKey() + " = " + e.getValue());
                w.println("\n== JK APPS ==");
                for (App a : Catalog.apps)
                    w.println(a.pkg + "  store " + a.versionName + " (" + a.versionCode + ")  phone "
                            + (a.installed(c) < 0 ? "nahi hai" : a.installedName(c) + " (" + a.installed(c) + ")"));
                w.println("\n== APP LOG (naya upar) ==");
                for (String l : lines()) { w.println(l); n++; }
                w.println("\n== SYSTEM LOG ==");
                Process x = Runtime.getRuntime().exec(new String[] {"logcat", "-d", "-t", "400"}); // Android sirf apni app ki lines deta hai
                try (BufferedReader r = new BufferedReader(new InputStreamReader(x.getInputStream()))) {
                    for (String l; (l = r.readLine()) != null; ) { w.println(l); n++; }
                }
            } catch (IOException e) {
                fail("log generate", e);
            }
            int total = n;
            Catalog.UI.post(() -> cb.done(f, total));
        });
    }

    private Diary() {}
}
