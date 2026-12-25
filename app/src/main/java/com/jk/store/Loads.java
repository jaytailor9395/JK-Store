package com.jk.store;

import android.app.Notification;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.os.IBinder;
import android.os.SystemClock;

/**
 * Upar notification me chalta download: naam, kitna hua, speed, Roko aur Hatao.
 * Yahi service app se bahar jaane par bhi download chalne deti hai; iske bina Android app ko sula deta hai.
 */
public final class Loads extends Service {
    private static final int ID = 2;
    private static final String GO = "go", HOLD = "hold", DROP = "drop";
    private static Loads me;
    private static Context app;
    private static long last;
    private static String was = "";

    /** Download shuru hote hi. Background job se Android service na chalane de to sirf notification dikhegi. */
    static void begin(Context c) {
        Catalog.UI.post(() -> {
            if (app == null) { app = c.getApplicationContext(); Installer.listen(Loads::show); }
            if (me == null && active() != null) try {
                Compat.startLoads(app, new Intent(app, Loads.class));
            } catch (RuntimeException e) {
                Diary.note("DOWNLOAD", "peeche ki service nahi chali: " + e.getClass().getSimpleName());
            }
            was = "";
            show();
        });
    }

    /** Jo chal raha hai; wo na ho to line ka pehla. */
    private static Installer.Job active() {
        Installer.Job wait = null;
        for (Installer.Job j : Installer.jobs()) {
            int s = Installer.state(j.app.pkg);
            if (s >= 0 && s <= 100) return j;
            if (s == Installer.WAITING && wait == null) wait = j;
        }
        return wait;
    }

    private static Installer.Job paused() {
        for (Installer.Job j : Installer.jobs()) if (Installer.state(j.app.pkg) == Installer.PAUSED) return j;
        return null;
    }

    private static void show() {
        if (app == null) return;
        Installer.Job j = active();
        NotificationManager m = app.getSystemService(NotificationManager.class);
        if (j != null) {
            String key = j.app.pkg + Installer.state(j.app.pkg) / 101;
            long now = SystemClock.elapsedRealtime();
            if (key.equals(was) && now - last < 900) return; // Android bahut jaldi-jaldi badalne par notification rok deta hai
            was = key;
            last = now;
            m.notify(ID, note(app, j, false));
            return;
        }
        if (was.isEmpty() && me == null) return;
        if (me != null) { me.stopForeground(true); me.stopSelf(); me = null; }
        Installer.Job p = paused();
        if (p != null) { if (!was.equals("ruka")) m.notify(ID, note(app, p, true)); was = "ruka"; }
        else { m.cancel(ID); was = ""; }
    }

    private static Notification note(Context c, Installer.Job j, boolean held) {
        int more = -1;
        for (Installer.Job x : Installer.jobs()) { int s = Installer.state(x.app.pkg); if (s >= 0 && s <= 100 || s == Installer.WAITING) more++; }
        int pct = j.percent();
        String size = pct + "%  ·  " + Shelf.size(j.done) + " / " + Shelf.size(j.total);
        if (held) size += "  ·  " + Lang.t("Ruka hua"); else if (j.speed > 0) size += "  ·  " + Shelf.size(j.speed) + "/s";
        Notification.Builder b = Compat.loading(c).setSmallIcon(R.drawable.ic_notify).setColor(c.getColor(R.color.brand))
                .setContentTitle(Lang.f(held ? "%s ka download ruka hai" : "%s download ho rahi hai", j.app.name)).setContentText(size)
                .setProgress(100, pct, false).setOnlyAlertOnce(true).setOngoing(!held).setShowWhen(false).setCategory(Notification.CATEGORY_PROGRESS)
                .setContentIntent(PendingIntent.getActivity(c, 77, new Intent(c, DownloadsActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        if (more > 0 && !held) b.setSubText(Lang.f("aur %d line me", more));
        b.addAction(act(c, held ? GO : HOLD, held ? "Aage badhao" : "Roko", j.app.pkg)).addAction(act(c, DROP, "Hatao", j.app.pkg));
        return b.build();
    }

    private static Notification.Action act(Context c, String what, String name, String pkg) {
        Intent i = new Intent(c, Loads.class).setAction(what).putExtra("pkg", pkg);
        return new Notification.Action.Builder(null, Lang.t(name), Compat.loadsIntent(c, (what + pkg).hashCode(), i)).build();
    }

    @Override public int onStartCommand(Intent i, int flags, int id) {
        Lang.load(this);
        if (app == null) { app = getApplicationContext(); Installer.listen(Loads::show); }
        Installer.Job j = i == null || i.getStringExtra("pkg") == null ? active() : Installer.job(i.getStringExtra("pkg"));
        // Android ka niyam: service shuru hote hi notification dikhani hi hai, chahe kaam turant khatm ho
        try {
            Compat.foreground(this, ID, j != null ? note(this, j, false) : Compat.loading(this).setSmallIcon(R.drawable.ic_notify).setContentTitle("JK Store").build());
            me = this;
        } catch (RuntimeException e) {
            Diary.fail("loads", e);
        }
        String what = i == null ? null : i.getAction();
        if (j != null && GO.equals(what)) Installer.start(this, j.app);
        else if (j != null && HOLD.equals(what)) Installer.pause(j.app);
        else if (j != null && DROP.equals(what)) Installer.cancel(this, j.app);
        if (active() == null) {
            stopForeground(true);
            stopSelf();
            me = null;
            was = "x";
        }
        Catalog.UI.post(Loads::show);
        return START_NOT_STICKY;
    }

    /** Android 15: din me 6 ghante ke baad service band karni padti hai. Jitna aaya wo bacha rehta hai. */
    public void onTimeout(int id, int type) {
        for (Installer.Job j : Installer.jobs()) Installer.pause(j.app);
        stopForeground(true);
        stopSelf();
        me = null;
    }

    @Override public void onDestroy() { if (me == this) me = null; super.onDestroy(); }
    @Override public IBinder onBind(Intent i) { return null; }
}
