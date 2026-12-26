package com.jk.store;

import android.app.Notification;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;

/** Phone ki notifications. Har app ki ek hi notification rehti hai, nayi purani ko badal deti hai. */
final class Notify {
    static String updateText(App a) { return Lang.f("Version %s aa gaya. Update karne ke liye dabao.", a.versionName); }

    static void update(Context c, App a) {
        show(c, "notify_update", a.pkg, Lang.f("%s ka naya version", a.name), updateText(a), a.whatsNew);
    }

    static void newApp(Context c, App a) {
        show(c, "notify_new", a.pkg, Lang.f("Nayi app: %s", a.name), a.summary.isEmpty() ? Lang.t("Dekhne ke liye dabao.") : a.summary, "");
    }

    /** Raat ke update ki khabar alag-alag nahi: subah ek hi. */
    static void updated(Context c, String pkg, String name) {
        int h = java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY);
        if (UpdateJob.prefs(c).getBoolean("dawn", true) && (h >= 23 || h < 7)) {
            java.util.Set<String> s = new java.util.TreeSet<>(UpdateJob.prefs(c).getStringSet("dawn_list", java.util.Collections.<String>emptySet()));
            s.add(name);
            UpdateJob.prefs(c).edit().putStringSet("dawn_list", s).apply();
            History.add(c, pkg, Lang.f("%s update ho gayi", name), Lang.t("Naya version lag gaya. Dekhne ke liye dabao."));
            return;
        }
        show(c, "notify_done", pkg, Lang.f("%s update ho gayi", name), Lang.t("Naya version lag gaya. Dekhne ke liye dabao."), "");
    }

    /** Subah 7 ke baad: raat bhar me jo naya hua, ek line me. */
    static void dawn(Context c) {
        java.util.Set<String> s = UpdateJob.prefs(c).getStringSet("dawn_list", java.util.Collections.<String>emptySet());
        int h = java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY);
        if (s.isEmpty() || h < 7 || h >= 23) return;
        UpdateJob.prefs(c).edit().remove("dawn_list").apply();
        post(c, "notify_done", "dawn", Lang.f(s.size() == 1 ? "%d app raat me nayi ho gayi" : "%d apps raat me nayi ho gayi", s.size()), android.text.TextUtils.join(", ", s), "", new Intent(c, MainActivity.class));
    }

    static void rest(Context c, long run) {
        post(c, "rest", "rest", Lang.f("%s se khel rahe ho", Play.span(run)), Lang.t("Thoda aaram karo, paani piyo, phir khelna."), "", new Intent(c, GameZoneActivity.class));
    }

    /** Raat ko download ho chuki, ab ek tap. */
    static void ready(Context c, App a) {
        show(c, "notify_done", a.pkg, Lang.f("%s download ho gayi", a.name), Lang.t("Install karne ke liye dabao. Data nahi lagega."), "");
    }

    /** Purana version aa gaya, par page band ho chuka tha. */
    static void kept(Context c, App a, App old) {
        show(c, "notify_done", a.pkg, Lang.f("%s download ho gayi", a.name + " " + old.versionName), Lang.t("Version history kholo aur 'Ye version lagao' dabao. Data nahi lagega."), "");
    }

    /** App band hai to Android ka install popup khul nahi sakta: dabane par store khulta hai aur wahi popup ek baar dikhata hai. */
    static void confirm(Context c, String pkg, String name) {
        post(c, "notify_done", pkg, Lang.f("%s download ho gayi", name), Lang.t("Install karne ke liye dabao. Data nahi lagega."), "", new Intent(c, DetailActivity.class).putExtra("pkg", pkg));
    }

    static void plain(Context c, String id, String title, String text, Intent i) { post(c, "notify_done", id, title, text, "", i); }

    static void cast(Context c, Cast x) {
        String title = x.title.isEmpty() ? "JK Channel" : x.title;
        post(c, "notify_cast", "cast", title, x.text, "", new Intent(c, ChannelActivity.class));
    }

    /** Raat 10 se subah 7, agar Settings me "Shaant samay" on ho. */
    static boolean quiet(Context c) {
        int h = java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY);
        return UpdateJob.prefs(c).getBoolean("quiet", false) && (h >= 22 || h < 7);
    }

    static void clear(Context c, String pkg) {
        c.getSystemService(NotificationManager.class).cancel(pkg, 1);
    }

    private static void show(Context c, String kind, String pkg, String title, String text, String more) {
        post(c, kind, pkg, title, text, more, new Intent(c, DetailActivity.class).putExtra("pkg", pkg));
    }

    private static void post(Context c, String kind, String pkg, String title, String text, String more, Intent i) {
        History.add(c, pkg, title, text);
        Diary.note("NOTIFY", title);
        if (!UpdateJob.prefs(c).getBoolean("notify", true) || !UpdateJob.prefs(c).getBoolean(kind, true) || quiet(c)) return;
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent tap = PendingIntent.getActivity(c, pkg.hashCode(), i,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        Notification n = Compat.notification(c)
                .setSmallIcon(R.drawable.ic_notify)
                .setColor(c.getColor(R.color.brand))
                .setContentTitle(title)
                .setContentText(text)
                .setStyle(new Notification.BigTextStyle().bigText(more.isEmpty() ? text : text + "\n\n" + more))
                .setGroup(pkg) // har khabar alag dikhe, dabane par seedha apne page par
                .setContentIntent(tap)
                .setAutoCancel(true)
                .build();
        c.getSystemService(NotificationManager.class).notify(pkg, 1, n);
    }

    private Notify() {}
}
