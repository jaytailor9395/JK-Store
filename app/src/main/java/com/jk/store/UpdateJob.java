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
    private static final int ID = 1;
    private static final long HOUR = 60 * 60 * 1000L;
    private volatile boolean stopped;

    static SharedPreferences prefs(Context c) { return c.getSharedPreferences("jk", MODE_PRIVATE); }
    static boolean autoOn(Context c) { return prefs(c).getBoolean("auto", true); }

    static void schedule(Context c) {
        JobScheduler js = (JobScheduler) c.getSystemService(JOB_SCHEDULER_SERVICE);
        for (JobInfo j : js.getAllPendingJobs()) if (j.getId() == ID) return;
        js.schedule(new JobInfo.Builder(ID, new ComponentName(c, UpdateJob.class))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPeriodic(HOUR)
                .setPersisted(true) // phone restart ke baad bhi
                .build());
    }

    @Override public boolean onStartJob(JobParameters p) {
        stopped = false;
        new Thread(() -> {
            boolean retry = false;
            try {
                check();
            } catch (Exception e) {
                android.util.Log.w("JKStore", "job", e);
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
        for (App a : apps) {
            if (stopped) return;
            if (a.hasUpdate(this) && a.supported()) {
                if (firstTime(this, a)) Notify.update(this, a);
                if (canAuto(a)) Installer.runQuiet(this, a);
            } else if (a.installed(this) < 0 && prefs(this).getLong("seen_" + a.pkg, -1) < 0) {
                if (firstTime(this, a) && a.supported()) Notify.newApp(this, a);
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
        for (App a : apps) e.putLong("seen_" + a.pkg, a.versionCode);
        e.apply();
    }

    private boolean canAuto(App a) {
        ConnectivityManager net = (ConnectivityManager) getSystemService(CONNECTIVITY_SERVICE);
        PowerManager power = (PowerManager) getSystemService(POWER_SERVICE);
        return autoOn(this) && !net.isActiveNetworkMetered() && !power.isInteractive()
                && Compat.canInstall(this) && Compat.quietPossible(this, a.pkg);
    }
}
