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
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArraySet;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Download -> jaanch (sha256 + package) -> install. */
final class Installer {
    static final int IDLE = -1, INSTALLING = 101; // 0..100 = download %

    private static final Map<String, Integer> STATE = new ConcurrentHashMap<>();
    private static final Set<String> CANCELLED = ConcurrentHashMap.newKeySet();
    private static final Set<Runnable> LISTENERS = new CopyOnWriteArraySet<>();
    private static final ExecutorService BG = Executors.newFixedThreadPool(2);

    static void listen(Runnable r) { LISTENERS.add(r); }
    static void unlisten(Runnable r) { LISTENERS.remove(r); }

    static int state(String pkg) {
        Integer s = STATE.get(pkg);
        return s == null ? IDLE : s;
    }

    static void set(String pkg, int s) {
        Catalog.UI.post(() -> {
            if (s == IDLE) STATE.remove(pkg); else STATE.put(pkg, s);
            for (Runnable r : LISTENERS) r.run();
        });
    }

    static void cancel(App a) { CANCELLED.add(a.pkg); }

    static void start(Context context, App a) {
        Context c = context.getApplicationContext();
        if (claim(a)) BG.execute(() -> work(c, a, false));
    }

    /** Background auto update: isi thread par, bina toast ke. */
    static void runQuiet(Context context, App a) {
        if (claim(a)) work(context.getApplicationContext(), a, true);
    }

    private static boolean claim(App a) {
        if (STATE.putIfAbsent(a.pkg, 0) != null) return false;
        CANCELLED.remove(a.pkg);
        set(a.pkg, 0);
        Diary.note("DOWNLOAD", a.pkg + " " + a.versionName + " shuru, " + a.sizeText());
        return true;
    }

    private static void work(Context c, App a, boolean quiet) {
        File f = new File(c.getCacheDir(), a.pkg + ".apk");
        try {
            if (!download(a, f)) { Diary.note("DOWNLOAD", a.pkg + " cancel kiya"); set(a.pkg, IDLE); return; }
            Diary.note("DOWNLOAD", a.pkg + " poora, jaanch theek");
            set(a.pkg, INSTALLING);
            PackageInfo info = c.getPackageManager().getPackageArchiveInfo(f.getPath(), 0);
            if (info == null || !a.pkg.equals(info.packageName)) throw new IOException("package mismatch");
            install(c, a, f, quiet);
        } catch (Exception e) {
            Diary.fail("install", e);
            if (!quiet) toast(c, Lang.f("%s: download nahi ho paya. Internet check karke dobara try karo.", a.name));
            set(a.pkg, IDLE);
        } finally {
            f.delete();
        }
    }

    private static boolean download(App a, File f) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        HttpURLConnection h = Catalog.open(a.apk);
        try (InputStream in = h.getInputStream(); OutputStream out = new FileOutputStream(f)) {
            byte[] buf = new byte[BuildConfig.DEBUG ? 256 : 65536]; // test build me dheere, taaki animation dikhe
            long done = 0;
            int last = 0;
            for (int n; (n = in.read(buf)) > 0; ) {
                if (CANCELLED.remove(a.pkg)) return false;
                if (BuildConfig.DEBUG) Thread.sleep(80);
                out.write(buf, 0, n);
                md.update(buf, 0, n);
                done += n;
                int pct = a.size > 0 ? (int) Math.min(100, done * 100 / a.size) : 0;
                if (pct != last) set(a.pkg, last = pct);
            }
        } finally {
            h.disconnect();
        }
        StringBuilder hex = new StringBuilder();
        for (byte b : md.digest()) hex.append(String.format("%02x", b));
        if (!hex.toString().equalsIgnoreCase(a.sha256)) throw new IOException("sha256 mismatch");
        return true;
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
            Intent i = new Intent(c, InstallReceiver.class).putExtra("pkg", a.pkg).putExtra("name", a.name).putExtra("quiet", quiet)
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
            if (r != 0) try (InputStream in = new FileInputStream(c.getPackageManager().getApplicationInfo(a.pkg, 0).sourceDir)) {
                MessageDigest md = MessageDigest.getInstance("SHA-256");
                byte[] buf = new byte[65536];
                for (int n; (n = in.read(buf)) > 0; ) md.update(buf, 0, n);
                StringBuilder hex = new StringBuilder();
                for (byte b : md.digest()) hex.append(String.format("%02x", b));
                if (hex.toString().equalsIgnoreCase(a.sha256)) r = 1;
            } catch (Exception e) {
                Diary.fail("verify", e);
            }
            int end = r;
            Catalog.UI.post(() -> done.accept(end));
        });
    }

    static void open(Context c, App a) {
        Intent i = c.getPackageManager().getLaunchIntentForPackage(a.pkg);
        if (i != null) c.startActivity(i); else toast(c, Lang.t("Ye app seedhe open nahi hoti."));
    }

    static void uninstall(Context c, App a) {
        c.startActivity(new Intent(Intent.ACTION_DELETE, Uri.parse("package:" + a.pkg)));
    }

    static void toast(Context c, String m) {
        Catalog.UI.post(() -> Toast.makeText(c, m, Toast.LENGTH_LONG).show());
    }

    private Installer() {}
}
