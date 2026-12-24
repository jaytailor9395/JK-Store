package com.jk.store;

import android.app.AlertDialog;
import android.app.KeyguardManager;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Build;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;

/** Settings tab ki saari lines. */
final class SettingsPage {
    static final int[] HOURS = {1, 6, 24};
    static final float[] SIZES = {.88f, 1, 1.15f, 1.3f};
    private static final String[] KEYS = {"auto", "auto_night", "every", "wifi_only", "notify", "notify_new", "notify_update",
            "notify_done", "quiet", "theme", "lang", "color", "size", "calm", "lock"};
    private static final String[][] PRIVACY = {
        Welcome.TERMS[1], Welcome.TERMS[2],
        {"Permissions", "Installed apps dekhne ki permission sirf Install, Update ya Open button dikhane ke liye hai. Notification ki permission kabhi bhi band kar sakte ho."},
        {"Data hatana", "Phone ka data app uninstall karte hi hat jaata hai. Review app ke page se khud hata sakte ho, uninstall karne se pehle."},
    };
    /** Naya version banao to upar ek line jodo. */
    private static final String[][] NEWS = {
        {"Version 1.0", "Apps install, update aur uninstall. Search, categories aur banner. Notifications, auto update aur profile. Char bhasha, chhe rang, app lock aur dark theme."},
    };

    private final MainActivity a;

    SettingsPage(MainActivity a) { this.a = a; }

    private SharedPreferences p() { return a.prefs(); }

    void show() {
        a.heading("Updates");
        toggle("Auto update", "Sirf Wi-Fi par. Android 12 se naye phone me.", "auto", true, null);
        choice("Auto update ka samay", "auto_night", 0, null, "Kabhi bhi", "Raat 12 se 6");
        choice("Naya version kab dekhe", "every", 0, () -> UpdateJob.schedule(a.getApplicationContext()), "Har 1 ghante", "Har 6 ghante", "Din me ek baar");
        toggle("Download sirf Wi-Fi par", "Mobile data par pehle poochega", "wifi_only", false, null);
        a.setting("Abhi naya version dekho", "Dabao aur turant pata karo", arrow(), v -> a.checkNow());
        a.setting("Cache saaf karo", Lang.f("%s jagah gheri hai", Images.size(a)), arrow(), v -> {
            Images.clear(a);
            say("Cache saaf ho gaya");
            a.render();
        });

        a.heading("Notifications");
        toggle("Notifications", "Naye version aur nayi app ki khabar", "notify", true, () -> { Compat.askNotifications(a); a.render(); });
        if (p().getBoolean("notify", true)) {
            toggle("Nayi app aane par", null, "notify_new", true, null);
            toggle("Naya version aane par", null, "notify_update", true, null);
            toggle("Update ho jaane par", null, "notify_done", true, null);
            toggle("Shaant samay", "Raat 10 se subah 7 tak notification nahi", "quiet", false, null);
        }

        a.heading("Dikhawat");
        themes();
        colors();
        choice("Bhasha", "lang", 0, a::recreate, Lang.NAMES);
        choice("Akshar ka size", "size", 1, a::recreate, "Chhota", "Normal", "Bada", "Bahut bada");
        toggle("Animation kam karo", "Purane phone me app tez lagegi", "calm", false, a::recreate);

        a.heading("Suraksha");
        lock();

        a.heading("Madad aur jaankari");
        a.setting("JK Store share karo", "App ki file dost ko bhejo", arrow(), v -> share());
        if (!Catalog.email.isEmpty() || !Catalog.whatsapp.isEmpty()) {
            a.setting("Sampark karo", Catalog.whatsapp.isEmpty() ? Catalog.email : "WhatsApp", arrow(), v -> message(""));
            a.setting("Problem batao", "Phone ki jaankari ke saath message taiyar hoga", arrow(), v -> message(
                    Lang.t("Problem yahan likho:") + "\n\n\nJK Store " + BuildConfig.VERSION_NAME + ", Android " + Build.VERSION.RELEASE
                    + ", " + Build.MANUFACTURER + " " + Build.MODEL));
        }
        a.setting("Kya naya hai", "Har version me kya badla", arrow(), v -> read("Kya naya hai", NEWS));
        a.setting("Privacy policy", "Tumhara data kahan rehta hai", arrow(), v -> read("Privacy policy", PRIVACY));
        a.setting("Terms & Conditions", "Dobara padho", arrow(), v -> read("Terms & Conditions", Welcome.TERMS));
        a.setting("App ka tour", "Phir se dekho", arrow(), v -> a.replayTour());
        a.setting("Sab reset karo", "Settings pehle jaisi ho jayengi", arrow(), v -> new AlertDialog.Builder(a)
                .setTitle(Lang.t("Sab reset karo"))
                .setMessage(Lang.t("Saari settings pehle jaisi karein? Tumhari apps, naam aur reviews waise hi rahenge."))
                .setNegativeButton(Lang.t("Cancel"), null)
                .setPositiveButton(Lang.t("Reset karo"), (d, w) -> {
                    SharedPreferences.Editor e = p().edit();
                    for (String k : KEYS) e.remove(k);
                    e.apply();
                    UpdateJob.schedule(a.getApplicationContext());
                    a.recreate();
                }).show());
        a.add(new MadeInIndia.Strip(a), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 32, 0, 0));
    }

    private void say(String s) { Installer.toast(a.getApplicationContext(), Lang.t(s)); }

    private TextView arrow() { return a.text("›", 24, R.color.muted, false); }

    private Switch sw(boolean on) {
        Switch s = new Switch(a);
        s.setChecked(on);
        a.tint(s);
        return s;
    }

    private void toggle(String title, String sub, String key, boolean normal, Runnable after) {
        Switch s = sw(p().getBoolean(key, normal));
        s.setOnCheckedChangeListener((v, on) -> {
            p().edit().putBoolean(key, on).apply();
            if (after != null) v.postDelayed(after, 180); // switch poora khisak jaye
        });
        a.setting(title, sub, s, null);
    }

    private void choice(String title, String key, int normal, Runnable after, String... names) {
        int now = Math.min(names.length - 1, p().getInt(key, normal));
        String[] shown = new String[names.length];
        for (int i = 0; i < names.length; i++) shown[i] = Lang.t(names[i]);
        a.setting(title, names[now], arrow(), v -> new AlertDialog.Builder(a).setTitle(Lang.t(title))
                .setSingleChoiceItems(shown, now, (d, i) -> {
                    d.dismiss();
                    if (i == now) return;
                    p().edit().putInt(key, i).apply();
                    if (after != null) after.run();
                    if (!a.isDestroyed()) a.render();
                }).show());
    }

    private void themes() {
        LinearLayout r = a.row();
        int now = p().getInt("theme", 0);
        String[] names = {"Phone jaisa", "Light", "Dark"};
        for (int i = 0; i < 3; i++) {
            int n = i;
            TextView t = a.text(names[i], 14, n == now ? R.color.accent : R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            t.setBackground(a.box(n == now ? R.color.accent_soft : R.color.surface, 12));
            t.setSelected(n == now);
            t.setOnClickListener(v -> {
                if (n == now) return;
                p().edit().putInt("theme", n).apply();
                a.recreate();
            });
            r.addView(t, a.lp(0, a.dp(48), 1, 4, 0, 4, 0));
        }
        a.add(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 16, 0, 16, 8));
    }

    private void colors() {
        String[] names = {"Laal", "Neela", "Hara", "Baingani", "Narangi", "Teal"};
        int now = Math.min(names.length - 1, p().getInt("color", 0));
        LinearLayout c = a.column();
        c.addView(a.text("App ka rang", 16, R.color.ink, true));
        LinearLayout r = a.row();
        for (int i = 0; i < names.length; i++) {
            int n = i;
            FrameLayout hit = new FrameLayout(a);
            View dot = new View(a);
            dot.setBackground(BaseActivity.circle(a.getColor(BaseActivity.BRANDS[i])));
            hit.addView(dot, new FrameLayout.LayoutParams(a.dp(30), a.dp(30), Gravity.CENTER));
            if (n == now) {
                TextView tick = a.text("✓", 16, R.color.on_brand, true);
                tick.setGravity(Gravity.CENTER);
                hit.addView(tick, BaseActivity.MATCH, BaseActivity.MATCH);
            }
            hit.setContentDescription(Lang.t(names[i]));
            hit.setSelected(n == now);
            hit.setOnClickListener(v -> {
                if (n == now) return;
                p().edit().putInt("color", n).apply();
                a.recreate();
            });
            r.addView(hit, new LinearLayout.LayoutParams(0, a.dp(48), 1));
        }
        c.addView(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, -8, 0, 0, 0));
        a.add(c, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 20, 12, 20, 0));
    }

    private void lock() {
        Switch s = sw(p().getBoolean("lock", false));
        s.setOnCheckedChangeListener((v, on) -> {
            KeyguardManager k = a.getSystemService(KeyguardManager.class);
            if (on && !k.isDeviceSecure()) {
                s.setChecked(false);
                say("Pehle phone me PIN, pattern ya fingerprint lagao.");
                return;
            }
            p().edit().putBoolean("lock", on).apply();
            a.unlocked();
        });
        a.setting("App lock", "Fingerprint ya phone ke PIN se khulegi", s, null);
    }

    private void share() {
        Uri u = ApkProvider.uri(a);
        Intent i = new Intent(Intent.ACTION_SEND).setType(ApkProvider.TYPE).putExtra(Intent.EXTRA_STREAM, u)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        i.setClipData(ClipData.newRawUri("JK Store", u));
        a.startActivity(Intent.createChooser(i, Lang.t("JK Store share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
    }

    private void message(String body) {
        Intent i = Catalog.whatsapp.isEmpty()
                ? new Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:" + Uri.encode(Catalog.email, "@") + "?subject=" + Uri.encode("JK Store") + "&body=" + Uri.encode(body)))
                : new Intent(Intent.ACTION_VIEW, Uri.parse("https://wa.me/" + Catalog.whatsapp + "?text=" + Uri.encode(body)));
        try {
            a.startActivity(i);
        } catch (ActivityNotFoundException e) {
            say("Iske liye koi app nahi mili.");
        }
    }

    private void read(String title, String[][] parts) {
        LinearLayout c = a.column();
        c.setPadding(a.dp(24), a.dp(4), a.dp(24), a.dp(8));
        for (String[] x : parts) {
            c.addView(a.text(x[0], 16, R.color.ink, true), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 14, 0, 2));
            c.addView(a.text(x[1], 14, R.color.muted, false));
        }
        ScrollView sc = new ScrollView(a);
        sc.addView(c);
        new AlertDialog.Builder(a).setTitle(Lang.t(title)).setView(sc).setPositiveButton(Lang.t("Theek hai"), null).show();
    }
}
