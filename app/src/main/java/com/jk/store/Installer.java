package com.jk.store;

import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageInstaller;
import android.net.Uri;
import android.widget.Toast;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArraySet;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Download (roko, aage badhao, line) -> jaanch (sha256 + package) -> install. */
final class Installer {
    static final int IDLE = -1, INSTALLING = 101, WAITING = 102, PAUSED = 103; // 0..100 = download %

    /** Ek download ka hisaab. */
    static final class Job {
        final App app;
        final boolean quiet;  // auto update
        final boolean hold;   // raat ka download: file taiyar rakho, install user karega
        volatile long done, total, speed; // byte, byte/second
        Job(App a, boolean quiet, boolean hold) { app = a; this.quiet = quiet; this.hold = hold; total = a.size; }
        int percent() { return total > 0 ? (int) Math.min(100, done * 100 / total) : 0; }
    }

    private static final Map<String, Integer> STATE = new ConcurrentHashMap<>();
    private static final Map<String, Job> JOBS = new java.util.LinkedHashMap<>(); // kram wahi jo line ka; synchronized (JOBS)
    private static final Set<String> CANCELLED = ConcurrentHashMap.newKeySet(), HELD = ConcurrentHashMap.newKeySet();
    private static final Set<Runnable> LISTENERS = new CopyOnWriteArraySet<>();
    private static final ExecutorService BG = Executors.newCachedThreadPool();
    private static int running;

    static void listen(Runnable r) { LISTENERS.add(r); }
    static void unlisten(Runnable r) { LISTENERS.remove(r); }

    static int state(String pkg) {
        Integer s = STATE.get(pkg);
        return s == null ? IDLE : s;
    }

    static void set(String pkg, int s) {
        Catalog.UI.post(() -> {
            if (s == IDLE) { STATE.remove(pkg); synchronized (JOBS) { JOBS.remove(pkg); } } else STATE.put(pkg, s);
            for (Runnable r : LISTENERS) r.run();
        });
    }

    private static void tick() { Catalog.UI.post(() -> { for (Runnable r : LISTENERS) r.run(); }); }

    static Job job(String pkg) { synchronized (JOBS) { return JOBS.get(pkg); } }
    static List<Job> jobs() { synchronized (JOBS) { return new ArrayList<>(JOBS.values()); } }

    /** Naya download, ya ruka hua aage. */
    static void start(Context context, App a) { add(context, a, false); }

    static void add(Context context, App a, boolean hold) {
        Context c = context.getApplicationContext();
        int s = state(a.pkg);
        if (s != IDLE && s != PAUSED) return;
        CANCELLED.remove(a.pkg);
        HELD.remove(a.pkg);
        STATE.put(a.pkg, WAITING);
        Job j = job(a.pkg);
        if (j == null || j.app.versionCode != a.versionCode || j.hold != hold) synchronized (JOBS) { JOBS.put(a.pkg, new Job(a, false, hold)); }
        Diary.note("DOWNLOAD", a.pkg + " " + a.versionName + (s == PAUSED ? " aage badha" : " shuru, " + a.sizeText()));
        tick();
        pump(c);
        Loads.begin(c);
    }

    /** Jagah ho to line ka agla. */
    private static void pump(Context c) {
        int room = UpdateJob.prefs(c).getInt("together", 1) + 1;
        synchronized (JOBS) {
            for (Job j : JOBS.values()) {
                if (running >= room) return;
                if (state(j.app.pkg) != WAITING || j.quiet) continue;
                running++;
                STATE.put(j.app.pkg, j.percent());
                BG.execute(() -> {
                    try { work(c, j); } finally { synchronized (JOBS) { running--; } pump(c); }
                });
            }
        }
        tick();
    }

    static void pause(App a) {
        int s = state(a.pkg);
        if (s == WAITING) set(a.pkg, PAUSED); else if (s >= 0 && s <= 100) HELD.add(a.pkg);
        Diary.note("DOWNLOAD", a.pkg + " roka");
    }

    static void cancel(Context c, App a) {
        int s = state(a.pkg);
        if (s == WAITING || s == PAUSED) {
            file(c, a).delete();
            set(a.pkg, IDLE);
        } else if (s <= 100) CANCELLED.add(a.pkg);
        Diary.note("DOWNLOAD", a.pkg + " cancel kiya");
    }

    /** Line me ek kadam upar (-1) ya neeche (+1). */
    static void move(String pkg, int by) {
        synchronized (JOBS) {
            List<Job> l = new ArrayList<>(JOBS.values());
            int i = 0;
            while (i < l.size() && !l.get(i).app.pkg.equals(pkg)) i++;
            int k = i + by;
            if (i >= l.size() || k < 0 || k >= l.size()) return;
            java.util.Collections.swap(l, i, k);
            JOBS.clear();
            for (Job j : l) JOBS.put(j.app.pkg, j);
        }
        tick();
    }

    /** Background auto update: isi thread par, bina toast ke. */
    static void runQuiet(Context context, App a) { here(context, a, true, false); }
    /** Raat ka download: file taiyar. true = mil gayi. */
    static boolean runHold(Context context, App a) { here(context, a, false, true); return ready(context, a); }

    private static void here(Context context, App a, boolean quiet, boolean hold) {
        if (STATE.putIfAbsent(a.pkg, 0) != null) return;
        CANCELLED.remove(a.pkg);
        HELD.remove(a.pkg);
        Job j = new Job(a, quiet, hold);
        synchronized (JOBS) { JOBS.put(a.pkg, j); }
        Diary.note("DOWNLOAD", a.pkg + " " + a.versionName + " shuru, " + a.sizeText());
        Loads.begin(context);
        work(context.getApplicationContext(), j);
    }

    private static File file(Context c, App a) { return new File(new File(c.getCacheDir(), "dl"), a.pkg + "-" + a.versionCode + ".part"); }

    static void drop(Context c, String pkg, long code) { new File(new File(c.getCacheDir(), "dl"), pkg + "-" + code + ".part").delete(); }

    /** Hafte bhar se padi aadhi files hatao. */
    static void sweep(Context c) {
        File[] all = new File(c.getCacheDir(), "dl").listFiles();
        if (all != null) for (File f : all) if (System.currentTimeMillis() - f.lastModified() > 7 * 86400000L) f.delete();
    }

    /** Jaanchi hui file ko download ki jagah rakh do: Install dabate hi wahi lagegi. */
    static void keep(Context c, App a, File f) throws IOException {
        File to = file(c, a);
        to.getParentFile().mkdirs();
        to.delete();
        if (!f.renameTo(to)) throw new IOException("file nahi rakhi gayi");
        LOCAL.add(to.getName());
    }
    static File kept(Context c, App a) { return file(c, a); }
    private static final Set<String> LOCAL = ConcurrentHashMap.newKeySet(); // dost se aayi: install cancel ho to bhi bachi rahe

    /** Lag gayi: haath me aayi file ab nahi chahiye. */
    static void clean(Context c, String pkg) {
        for (String n : LOCAL) if (n.startsWith(pkg + "-")) { LOCAL.remove(n); new File(new File(c.getCacheDir(), "dl"), n).delete(); }
    }

    /** Poori file pehle se phone me hai (raat ko aa chuki)? */
    static boolean ready(Context c, App a) { return a.size > 0 && file(c, a).length() == a.size; }

    private static void work(Context c, Job j) {
        App a = j.app;
        File f = file(c, a);
        f.getParentFile().mkdirs();
        boolean keep = false, put = false;
        try {
            if (!fetch(c, j, f)) {
                keep = HELD.remove(a.pkg);
                set(a.pkg, keep ? PAUSED : IDLE);
                return;
            }
            Diary.note("DOWNLOAD", a.pkg + " poora, jaanch theek");
            if (j.hold) { keep = true; set(a.pkg, IDLE); return; }
            put = true;
            set(a.pkg, INSTALLING);
            PackageInfo info = c.getPackageManager().getPackageArchiveInfo(f.getPath(), 0);
            if (info == null || !a.pkg.equals(info.packageName)) throw new Wrong("package mismatch");
            install(c, a, f, j.quiet);
            keep = j.quiet; // Android mana kare to file dobara na laani pade; lagte hi hat jaati hai
        } catch (Exception e) {
            Diary.fail("install", e);
            keep = !(e instanceof Wrong) && (!put || j.quiet) && f.length() > 0; // internet gaya: jitna aaya utna bacha rahe
            if (put && j.quiet) UpdateJob.askFirst(c, a.pkg, a.versionCode, false);
            if (!j.quiet && !j.hold) toast(c, keep ? Lang.f("%s: internet ruk gaya. Aage badhao dabaoge to wahin se chalega.", a.name)
                    : Lang.f("%s: download nahi ho paya. Internet check karke dobara try karo.", a.name));
            set(a.pkg, keep && !j.quiet && !j.hold ? PAUSED : IDLE);
        } finally {
            if (!keep && !LOCAL.contains(f.getName())) f.delete();
        }
    }

    /** File hi galat hai: rakhne ka fayda nahi. */
    private static final class Wrong extends IOException { Wrong(String s) { super(s); } }

    private static boolean fetch(Context c, Job j, File f) throws Exception {
        App a = j.app;
        File here = ready(c, a) ? null : Origin.here(c, a);
        if (here != null && hash(here).equalsIgnoreCase(a.sha256)) { // wahi file phone me lagi hai: dobara download kyun
            try (InputStream in = new FileInputStream(here); OutputStream out = new FileOutputStream(f)) {
                byte[] buf = new byte[262144];
                for (int n; (n = in.read(buf)) > 0; ) { out.write(buf, 0, n); j.done += n; }
            }
        }
        App.Delta d = f.length() > 0 ? null : a.delta(c);
        if (d != null) try {
            File old = new File(c.getPackageManager().getApplicationInfo(a.pkg, 0).sourceDir);
            if (!hash(old).equalsIgnoreCase(d.fromSha)) throw new IOException("purani file alag hai");
            File p = new File(f.getPath() + ".patch");
            j.total = d.size;
            try {
                if (!download(a, d.url, p, j)) return false;
                try (InputStream in = new FileInputStream(p)) { Delta.apply(old, in, f, a.size); }
            } finally {
                p.delete();
            }
            if (!hash(f).equalsIgnoreCase(a.sha256)) throw new IOException("sha256 mismatch");
            Ledger.saved(c, a.size - d.size);
            Diary.note("DOWNLOAD", a.pkg + " chhota update, " + Shelf.size(d.size) + " / " + a.sizeText());
            return true;
        } catch (Exception e) { // chhota rasta na chale to poori file
            Diary.fail("delta", e);
            f.delete();
            j.total = a.size;
        }
        if (!ready(c, a)) {
            if (!download(a, a.apk, f, j)) return false;
        }
        if (!hash(f).equalsIgnoreCase(a.sha256)) throw new Wrong("sha256 mismatch");
        return true;
    }

    /** false = roka ya cancel. Pehle se aayi file wahin se aage chalti hai. */
    private static boolean download(App a, String url, File f, Job j) throws IOException, InterruptedException {
        long done = f.length();
        HttpURLConnection h;
        try {
            h = Catalog.open(url, done);
        } catch (IOException e) {
            if (done == 0 || !"HTTP 416".equals(e.getMessage())) throw e;
            f.delete(); // aadhi file server se mel nahi khaati: shuru se
            h = Catalog.open(url, done = 0);
        }
        if (h.getResponseCode() != 206) done = 0;
        long mark = System.nanoTime(), from = done;
        int last = -1;
        try (InputStream in = h.getInputStream(); OutputStream out = new FileOutputStream(f, done > 0)) {
            byte[] buf = new byte[BuildConfig.DEBUG ? 256 : 65536]; // test build me dheere, taaki animation dikhe
            for (int n; (n = in.read(buf)) > 0; ) {
                if (CANCELLED.remove(a.pkg)) { HELD.remove(a.pkg); return false; }
                if (HELD.contains(a.pkg)) return false;
                if (BuildConfig.DEBUG) Thread.sleep(SLOW);
                out.write(buf, 0, n);
                j.done = done += n;
                long now = System.nanoTime(), took = now - mark;
                if (took > 700000000L) {
                    long v = (done - from) * 1000000000L / took;
                    j.speed = j.speed == 0 ? v : (j.speed * 2 + v) / 3;
                    mark = now;
                    from = done;
                    last = -1;
                }
                int pct = j.percent();
                if (pct != last) set(a.pkg, last = pct);
            }
        } finally {
            h.disconnect();
        }
        if (j.total > 0 && done < j.total && !BuildConfig.DEBUG) throw new IOException("adhoora: " + done);
        return true;
    }

    static int SLOW = 80;

    static String hash(File f) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        try (InputStream in = new FileInputStream(f)) {
            byte[] buf = new byte[65536];
            for (int n; (n = in.read(buf)) > 0; ) md.update(buf, 0, n);
        }
        StringBuilder hex = new StringBuilder();
        for (byte b : md.digest()) hex.append(String.format("%02x", b));
        return hex.toString();
    }

    private static void install(Context c, App a, File f, boolean quiet) throws IOException {
        PackageInstaller pi = c.getPackageManager().getPackageInstaller();
        PackageInstaller.SessionParams p =
                new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL);
        p.setAppPackageName(a.pkg);
        p.setSize(f.length());
        Compat.quietUpdate(p);
        int id = pi.createSession(p);
        PackageInstaller.Session s = pi.openSession(id);
        try {
            try (InputStream in = new FileInputStream(f); OutputStream out = s.openWrite("app.apk", 0, f.length())) {
                byte[] buf = new byte[65536];
                for (int n; (n = in.read(buf)) > 0; ) out.write(buf, 0, n);
                s.fsync(out);
            }
            Intent i = new Intent(c, InstallReceiver.class).putExtra("pkg", a.pkg).putExtra("name", a.name).putExtra("quiet", quiet).putExtra("size", a.size).putExtra("code", a.versionCode)
                    .putExtra("from", a.installed(c) < 0 ? "" : a.installedName(c)).putExtra("to", a.versionName);
            s.commit(PendingIntent.getBroadcast(c, id, i,
                    PendingIntent.FLAG_UPDATE_CURRENT | Compat.MUTABLE).getIntentSender());
        } catch (IOException | RuntimeException e) {
            s.abandon();
            throw e;
        } finally {
            s.close();
        }
    }

    /** Phone me lagi file ka fingerprint list se milao: 1 wahi hai, 0 purana version, -1 alag. */
    static void check(Context context, App a, java.util.function.IntConsumer done) {
        Context c = context.getApplicationContext();
        BG.execute(() -> {
            int r = a.installed(c) < a.versionCode ? 0 : -1;
            if (r != 0) try {
                if (hash(new File(c.getPackageManager().getApplicationInfo(a.pkg, 0).sourceDir)).equalsIgnoreCase(a.sha256)) r = 1;
            } catch (Exception e) {
                Diary.fail("verify", e);
            }
            int end = r;
            Catalog.UI.post(() -> done.accept(end));
        });
    }

    static void open(Context c, App a) {
        Intent i = c.getPackageManager().getLaunchIntentForPackage(a.pkg);
        if (i != null) { Ledger.opened(c, a); c.startActivity(i); } else toast(c, Lang.t("Ye app seedhe open nahi hoti."));
    }

    static void uninstall(Context c, App a) {
        c.startActivity(new Intent(Intent.ACTION_DELETE, Uri.parse("package:" + a.pkg)));
    }

    static void toast(Context c, String m) {
        Catalog.UI.post(() -> Toast.makeText(c, m, Toast.LENGTH_LONG).show());
    }

    private Installer() {}
}
