package com.jk.store;

import android.app.Notification;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;

/** Phone ki notifications. Har app ki ek hi notification rehti hai, nayi purani ko badal deti hai. */
final class Notify {
    static String updateText(App a) { return "Version " + a.versionName + " aa gaya. Update karne ke liye dabao."; }

    static void update(Context c, App a) {
        show(c, a.pkg, a.name + " ka naya version", updateText(a), a.whatsNew);
    }

    static void newApp(Context c, App a) {
        show(c, a.pkg, "JK Store me nayi app: " + a.name, a.summary.isEmpty() ? "Dekhne ke liye dabao." : a.summary, "");
    }

    static void updated(Context c, String pkg, String name) {
        show(c, pkg, name + " update ho gayi", "Naya version lag gaya. Dekhne ke liye dabao.", "");
    }

    static void clear(Context c, String pkg) {
        c.getSystemService(NotificationManager.class).cancel(pkg, 1);
    }

    static boolean on(Context c) { return UpdateJob.prefs(c).getBoolean("notify", true); }

    private static void show(Context c, String pkg, String title, String text, String more) {
        History.add(c, pkg, title, text);
        if (!on(c)) return;
        Intent i = new Intent(c, DetailActivity.class).putExtra("pkg", pkg)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent tap = PendingIntent.getActivity(c, pkg.hashCode(), i,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        Notification n = Compat.notification(c)
                .setSmallIcon(R.drawable.ic_notify)
                .setColor(c.getColor(R.color.brand))
                .setContentTitle(title)
                .setContentText(text)
                .setStyle(new Notification.BigTextStyle().bigText(more.isEmpty() ? text : text + "\n\n" + more))
                .setContentIntent(tap)
                .setAutoCancel(true)
                .build();
        c.getSystemService(NotificationManager.class).notify(pkg, 1, n);
    }

    private Notify() {}
}
