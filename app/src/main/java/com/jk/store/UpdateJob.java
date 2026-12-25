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
 * Naya version -> notification. Auto update on, Wi-Fi aur screen band ho -> khud update.
 */
public final class UpdateJob extends JobService {
    private static final int ID = 1, NIGHT = 2;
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
        boolean night = p.getJobId() == NIGHT;
        Diary.note("JOB", night ? "raat ke download" : "naye version ki jaanch");
        new Thread(() -> {
            boolean retry = false;
            try {
                if (night) nightly(); else check();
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
        for (App a : apps) {
            if (stopped) return;
            if (a.hasUpdate(this) && a.supported()) {
                if (!quiet && firstTime(this, a)) Notify.update(this, a);
                if (canAuto(a)) Installer.runQuiet(this, a);
            } else if (a.installed(this) < 0 && prefs(this).getLong("seen_" + a.pkg, -1) < 0) {
                if (!quiet && a.supported() && firstTime(this, a)) Notify.newApp(this, a);
            }
        }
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

    private boolean canAuto(App a) {
        ConnectivityManager net = (ConnectivityManager) getSystemService(CONNECTIVITY_SERVICE);
        PowerManager power = (PowerManager) getSystemService(POWER_SERVICE);
        int hour = java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY);
        return autoOn(this) && !prefs(this).getBoolean("noauto_" + a.pkg, false) && (prefs(this).getInt("auto_night", 0) == 0 || hour < 6) && !net.isActiveNetworkMetered() && !power.isInteractive()
                && Compat.canInstall(this) && Compat.quietPossible(this, a.pkg);
    }
}
