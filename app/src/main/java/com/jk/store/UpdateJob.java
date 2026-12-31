package com.jk.store;

import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.ComponentName;
import android.content.Context;
import android.content.SharedPreferences;
import android.net.ConnectivityManager;
import android.os.PowerManager;
import java.util.List;

/**
 * App band ho tab bhi lagbhag har ghante naye version dekhta hai (Android battery ke hisaab se der kar sakta hai).
 * Naya version -> notification. Auto update on ho to Wi-Fi milte hi download; Android 12+ me screen band hone par khud lag jaata hai.
 */
public final class UpdateJob extends JobService {
    private static final int ID = 1, NIGHT = 2, WIFI = 3;
    private static final long HOUR = 60 * 60 * 1000L;
    private volatile boolean stopped;

    static SharedPreferences prefs(Context c) { return c.getSharedPreferences("jk", MODE_PRIVATE); }
    static boolean autoOn(Context c) { return prefs(c).getBoolean("auto", true); }

    static void schedule(Context c) {
        JobScheduler js = (JobScheduler) c.getSystemService(JOB_SCHEDULER_SERVICE);
        long every = HOUR * SettingsActivity.HOURS[Math.max(0, Math.min(2, prefs(c).getInt("every", 0)))];
        for (JobInfo j : js.getAllPendingJobs()) if (j.getId() == ID && j.getIntervalMillis() == every) return;
        js.schedule(new JobInfo.Builder(ID, new ComponentName(c, UpdateJob.class))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPeriodic(every)
                .setPersisted(true) // phone restart ke baad bhi
                .build());
    }

    /** Pehle purana version lagane par naya chhup jaata tha: un apps ka Update button wapas lao, ek hi baar. */
    static void tidy(Context c) {
        if (prefs(c).getBoolean("old_fixed", false)) return;
        SharedPreferences.Editor e = prefs(c).edit().putBoolean("old_fixed", true);
        for (java.util.Map.Entry<String, ?> x : prefs(c).getAll().entrySet())
            if (x.getKey().startsWith("skip_") && x.getValue() instanceof Long) e.putLong("old_" + x.getKey().substring(5), (Long) x.getValue()).remove(x.getKey());
        e.apply();
    }

    /** Ye version bina popup nahi lagta: ab file taiyar rakh kar user se poochna hai. */
    static void askFirst(Context c, String pkg, long code, boolean told) {
        SharedPreferences.Editor e = prefs(c).edit().putLong("ask_" + pkg, code);
        if (told) e.putLong("got_" + pkg, code);
        e.apply();
    }

    /** Khud lag sakti hai? Warna sirf download, install user dabayega. */
    private static boolean self(Context c, App a) {
        return !a.keptOld(c) && prefs(c).getLong("ask_" + a.pkg, -1) != a.versionCode && Compat.canInstall(c) && Compat.quietPossible(c, a.pkg);
    }

    /** Wi-Fi par apne aap laani hai? Jo khud nahi lag sakti, wo ek version ke liye ek hi baar. */
    private static boolean wants(Context c, App a) {
        return autoOn(c) && !prefs(c).getBoolean("noauto_" + a.pkg, false) && a.supported() && a.hasUpdate(c)
                && (prefs(c).getInt("auto_night", 0) == 0 || java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY) < 6)
                && (self(c, a) || prefs(c).getLong("got_" + a.pkg, -1) != a.versionCode);
    }

    /** Naya version baaki ho to Wi-Fi milte hi ye kaam chale. */
    static void whenWifi(Context c, List<App> apps, long wait) {
        boolean any = false;
        for (App a : apps) any |= wants(c, a);
        if (!any) return;
        JobScheduler js = (JobScheduler) c.getSystemService(JOB_SCHEDULER_SERVICE);
        for (JobInfo j : js.getAllPendingJobs()) if (j.getId() == WIFI) return;
        js.schedule(new JobInfo.Builder(WIFI, new ComponentName(c, UpdateJob.class)).setRequiredNetworkType(JobInfo.NETWORK_TYPE_UNMETERED)
                .setMinimumLatency(wait).setBackoffCriteria(15 * 60000L, JobInfo.BACKOFF_POLICY_LINEAR).setPersisted(true).build());
    }

    /** true = abhi kuch baaki hai, thodi der me phir. */
    private boolean wifi() throws Exception {
        boolean left = false;
        for (App a : Catalog.fetch(this)) {
            if (stopped) return true;
            if (!wants(this, a)) continue;
            if (((ConnectivityManager) getSystemService(CONNECTIVITY_SERVICE)).isActiveNetworkMetered()) return true;
            if (!Installer.ready(this, a) && !Installer.runHold(this, a)) { left = true; continue; }
            if (!self(this, a)) {
                prefs(this).edit().putLong("got_" + a.pkg, a.versionCode).apply();
                Notify.ready(this, a);
            } else if (((PowerManager) getSystemService(POWER_SERVICE)).isInteractive()) left = true; // phone haath me hai: chalti app beech me band na ho
            else Installer.runQuiet(this, a);
        }
        return left;
    }

    static java.util.Set<String> night(Context c) { return new java.util.HashSet<>(prefs(c).getStringSet("night", java.util.Collections.emptySet())); }

    /** "Raat ko download": kal raat 1 baje ke baad. false = hata diya. */
    static boolean flipNight(Context c, String pkg) {
        java.util.Set<String> s = night(c);
        boolean on = s.add(pkg);
        if (!on) s.remove(pkg);
        prefs(c).edit().putStringSet("night", s).apply();
        JobScheduler js = (JobScheduler) c.getSystemService(JOB_SCHEDULER_SERVICE);
        js.cancel(NIGHT);
        if (s.isEmpty()) return on;
        java.util.Calendar t = java.util.Calendar.getInstance();
        if (t.get(java.util.Calendar.HOUR_OF_DAY) >= 1) t.add(java.util.Calendar.DATE, 1);
        t.set(java.util.Calendar.HOUR_OF_DAY, 1);
        t.set(java.util.Calendar.MINUTE, 0);
        js.schedule(new JobInfo.Builder(NIGHT, new ComponentName(c, UpdateJob.class))
                .setRequiredNetworkType(prefs(c).getBoolean("wifi_only", false) ? JobInfo.NETWORK_TYPE_UNMETERED : JobInfo.NETWORK_TYPE_ANY)
                .setMinimumLatency(Math.max(60000, t.getTimeInMillis() - System.currentTimeMillis())).setPersisted(true).build());
        return on;
    }

    private void nightly() throws Exception {
        List<App> apps = Catalog.fetch(this);
        for (App a : apps) {
            if (stopped || !night(this).contains(a.pkg)) continue;
            if (a.installed(this) < a.versionCode) {
                if (a.installed(this) >= 0 && Compat.canInstall(this) && Compat.quietPossible(this, a.pkg)) Installer.runQuiet(this, a);
                else if (Installer.runHold(this, a)) Notify.ready(this, a);
                else continue; // agli raat phir
            }
            java.util.Set<String> s = night(this);
            s.remove(a.pkg);
            prefs(this).edit().putStringSet("night", s).apply();
        }
    }

    @Override public boolean onStartJob(JobParameters p) {
        stopped = false;
        Lang.load(this);
        Diary.start(this);
        Clock.start(this);
        tidy(this);
        boolean night = p.getJobId() == NIGHT, wifi = p.getJobId() == WIFI;
        Diary.note("JOB", wifi ? "Wi-Fi par update" : night ? "raat ke download" : "naye version ki jaanch");
        new Thread(() -> {
            boolean retry = false;
            try {
                if (wifi) retry = wifi(); else if (night) nightly(); else check();
                if (night) retry = !night(this).isEmpty();
            } catch (Exception e) {
                Diary.fail("job", e);
                retry = true;
            }
            if (!stopped) jobFinished(p, retry);
        }, "update-check").start();
        return true;
    }

    @Override public boolean onStopJob(JobParameters p) {
        stopped = true;
        return true;
    }

    private void check() throws Exception {
        List<App> apps = Catalog.fetch(this);
        if (Catalog.apps.isEmpty()) Catalog.UI.post(() -> { if (Catalog.apps.isEmpty()) Catalog.apps = apps; });
        HomeWidget.refresh(this);
        boolean quiet = Notify.quiet(this); // subah wali jaanch me batayenge
        if (!quiet) Cast.deliver(this, BaseActivity.visible());
        if (!quiet) Habit.remind(this);
        if (!quiet) Guard.watch(this);
        Notify.dawn(this);
        Play.check(this);
        if (!quiet) ComingActivity.tell(this);
        for (App a : apps) {
            if (stopped) return;
            if (a.hasUpdate(this) && a.supported()) {
                if (!quiet && firstTime(this, a)) Notify.update(this, a);
            } else if (a.installed(this) < 0 && prefs(this).getLong("seen_" + a.pkg, -1) < 0) {
                if (!quiet && a.supported() && firstTime(this, a)) Notify.newApp(this, a);
            }
        }
        whenWifi(this, apps, 0);
        Catalog.UI.post(() -> Compat.faceSet(getApplicationContext()));
    }

    /** Ek version ki khabar sirf ek baar. */
    private static boolean firstTime(Context c, App a) {
        String k = "seen_" + a.pkg;
        if (prefs(c).getLong(k, -1) >= a.versionCode) return false;
        prefs(c).edit().putLong(k, a.versionCode).apply();
        return true;
    }

    /** Store khol kar jo apps dekh li, unki notification nahi chahiye. */
    static void markSeen(Context c, List<App> apps) {
        SharedPreferences.Editor e = prefs(c).edit();
        boolean first = prefs(c).getAll().keySet().stream().noneMatch(k -> k.startsWith("seen_"));
        for (App a : apps) { // phone par notification nahi, par ghanti me khabar rahe
            if (first || a.skipped(c) || !a.supported() || prefs(c).getLong("seen_" + a.pkg, -1) >= a.versionCode) continue;
            if (a.hasUpdate(c)) History.add(c, a.pkg, Lang.f("%s ka naya version", a.name), Notify.updateText(a));
            else if (a.installed(c) < 0 && !prefs(c).contains("seen_" + a.pkg))
                History.add(c, a.pkg, Lang.f("Nayi app: %s", a.name), a.summary.isEmpty() ? Lang.t("Dekhne ke liye dabao.") : a.summary);
        }
        for (App a : apps) e.putLong("seen_" + a.pkg, a.versionCode);
        e.apply();
    }
}
