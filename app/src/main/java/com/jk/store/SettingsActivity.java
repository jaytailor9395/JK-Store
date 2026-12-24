package com.jk.store;

import android.app.AlertDialog;
import android.app.KeyguardManager;
import android.content.ClipData;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/** Settings ka ek vibhag: updates, notifications, dikhawat, suraksha, log, madad ya jaankari. */
public final class SettingsActivity extends PageActivity {
    static final String[] PARTS = {"Updates aur download", "Notifications", "Dikhawat", "Suraksha", "App log", "Madad", "Jaankari"};
    static final int[] ICONS = {R.drawable.ic_update, R.drawable.ic_bell, R.drawable.ic_paint, R.drawable.ic_shield, R.drawable.ic_log, R.drawable.ic_help, R.drawable.ic_info};
    static final int[] HOURS = {1, 6, 24};
    static final float[] SIZES = {.88f, 1, 1.15f, 1.3f};
    private static final String[] KEYS = {"auto", "auto_night", "every", "wifi_only", "notify", "notify_new", "notify_update",
            "notify_done", "quiet", "theme", "lang", "color", "size", "calm", "lock", "shots", "diary", "buzz"};
    private static final String[][] PRIVACY = {
        Welcome.TERMS[1], Welcome.TERMS[2],
        {"Permissions", "Installed apps dekhne ki permission sirf Install, Update ya Open button dikhane ke liye hai. Notification ki permission kabhi bhi band kar sakte ho."},
        {"Data hatana", "Phone ka data app uninstall karte hi hat jaata hai. Review app ke page se khud hata sakte ho, uninstall karne se pehle."},
        {"Voice search", "Mic dabane par awaaz tumhare phone ki voice service (jaise Google) samajhti hai. JK Store awaaz record ya save nahi karta."},
        {"App log", "App log sirf phone me rehta hai aur tabhi kahin jaata hai jab tum use share karo. Isme tumhara naam ya review ka text nahi hota."},
    };

    private final SettingsActivity a = this;
    private LinearLayout group;
    private String only = ""; // log ka filter
    private int shown = 60;

    /** Card par ek nazar me haal. */
    static String about(BaseActivity a, int part) {
        SharedPreferences p = a.prefs();
        switch (part) {
            case 0: return p.getBoolean("auto", true) ? "Auto update on hai" : "Auto update band hai";
            case 1: return p.getBoolean("notify", true) ? "Khabar aati rahegi" : "Band hain";
            case 2: return "Theme, rang, bhasha aur akshar";
            case 3: return p.getBoolean("lock", false) ? "App lock on hai" : "App lock aur screenshot";
            case 4: return "Poore app ka log banao aur share karo";
            case 5: return "Sawal, problem, community aur share";
            default: return "About, kya naya hai, privacy aur terms";
        }
    }

    private int part() { return Math.max(0, Math.min(PARTS.length - 1, getIntent().getIntExtra("part", 0))); }

    @Override String title() { return PARTS[part()]; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) only = b.getString("only", "");
        View i = bubble(ICONS[part()], part(), 40);
        head.addView(i, 1, lp(dp(40), dp(40), 0, 4, 0, 4, 0));
        morphIcon(i);
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putString("only", only);
    }

    private SharedPreferences p() { return prefs(); }

    @Override LinearLayout sheet() { return group == null ? body : group; }

    /** Judi hui settings ka ek gol card. */
    private void group(String title) {
        if (title != null) body.addView(text(title, 14, R.color.accent, true), lp(MATCH, WRAP, 0, 24, 16, 24, 8));
        group = column();
        group.setBackground(box(R.color.surface, 20));
        body.addView(group, lp(MATCH, WRAP, 0, 20, title == null ? 10 : 0, 20, 0));
    }

    private void add(View v, LinearLayout.LayoutParams p) { sheet().addView(v, p); }

    /** Rang, bhasha, akshar: ye page aur peeche ka home dono naye roop me. */
    private void relook() {
        MainActivity.relook();
        recreate();
    }

    @Override void render() {
        body.removeAllViews();
        group = null;
        switch (part()) {
            case 0: updates(); break;
            case 1: notifications(); break;
            case 2: look(); break;
            case 3: group(null); lock(); break;
            case 4: diary(); break;
            case 5: help(); break;
            default: about();
        }
        group = null;
    }

    private void updates() {
        group("Auto update");
        toggle("Auto update", "Sirf Wi-Fi par. Android 12 se naye phone me.", "auto", true, null);
        choice("Auto update ka samay", "auto_night", 0, null, "Kabhi bhi", "Raat 12 se 6");
        choice("Naya version kab dekhe", "every", 0, () -> UpdateJob.schedule(getApplicationContext()), "Har 1 ghante", "Har 6 ghante", "Din me ek baar");
        setting("Abhi naya version dekho", "Dabao aur turant pata karo", arrow(), v -> checkNow());
        group("Download");
        toggle("Download sirf Wi-Fi par", "Mobile data par pehle poochega", "wifi_only", false, null);
        setting("Cache saaf karo", Lang.f("%s jagah gheri hai", Images.size(this)), arrow(), v -> {
            Images.clear(this);
            say("Cache saaf ho gaya");
            render();
        });
    }

    private void checkNow() {
        say("Dekh raha hoon…");
        Catalog.refresh(this, ok -> {
            int n = 0;
            for (App x : Catalog.apps) if (x.hasUpdate(this)) n++;
            Installer.toast(getApplicationContext(), !ok ? Lang.t("Nahi ho paya. Internet check karke dobara try karo.")
                    : n == 0 ? Lang.t("Sab kuch naya hai") : Lang.f("%d update mili. My apps me dekho.", n));
        });
    }

    private void notifications() {
        group(null);
        toggle("Notifications", "Naye version aur nayi app ki khabar", "notify", true, () -> { Compat.askNotifications(this); render(); });
        if (!p().getBoolean("notify", true)) return;
        group("Kis baat ki khabar");
        toggle("Nayi app aane par", null, "notify_new", true, null);
        toggle("Naya version aane par", null, "notify_update", true, null);
        toggle("Update ho jaane par", null, "notify_done", true, null);
        group("Aaram ka samay");
        toggle("Shaant samay", "Raat 10 se subah 7 tak notification nahi", "quiet", false, null);
    }

    private void look() {
        group("Theme");
        themes();
        group("App ka rang");
        colors();
        group("Padhna");
        choice("Bhasha", "lang", 0, this::relook, Lang.NAMES);
        choice("Akshar ka size", "size", 1, this::relook, "Chhota", "Normal", "Bada", "Bahut bada");
        group("Motion");
        toggle("Animation kam karo", "Purane phone me app tez lagegi", "calm", false, this::relook);
        toggle("Halka vibration", "Button dabane par", "buzz", true, null);
        group("Phone ki home screen");
        faces();
        if (Compat.canPin(this)) setting("JK Store widget lagao", "Aaj ki app aur updates ki ginti", arrow(), v -> { if (!Compat.pin(this)) say("Widget home screen par ungli dabakar lagao."); });
    }

    private void help() {
        group("Madad");
        page(InfoActivity.HELP, "Sawal aur unke jawab");
        page(InfoActivity.REPORT, "Phone ki jaankari ke saath message taiyar hoga");
        group("Judo aur batao");
        page(InfoActivity.COMMUNITY, "WhatsApp, Telegram, Discord aur baaki");
        rate();
        setting("JK Store share karo", "App ki file dost ko bhejo", arrow(), v -> share());
    }

    private void about() {
        group("App");
        page(InfoActivity.ABOUT, "Developer, credits aur app ki jaankari");
        page(InfoActivity.NEWS, "Har version me kya badla");
        setting("App ka tour", "Phir se dekho", arrow(), v -> { MainActivity.wantTour = true; finish(); });
        group("Niyam");
        setting("Privacy policy", "Tumhara data kahan rehta hai", arrow(), v -> read("Privacy policy", PRIVACY));
        setting("Terms & Conditions", "Dobara padho", arrow(), v -> read("Terms & Conditions", Welcome.TERMS));
        group("Reset");
        setting("Sab reset karo", "Settings pehle jaisi ho jayengi", arrow(), v -> new AlertDialog.Builder(this)
                .setTitle(Lang.t("Sab reset karo"))
                .setMessage(Lang.t("Saari settings pehle jaisi karein? Tumhari apps, naam aur reviews waise hi rahenge."))
                .setNegativeButton(Lang.t("Cancel"), null)
                .setPositiveButton(Lang.t("Reset karo"), (d, w) -> {
                    SharedPreferences.Editor e = p().edit();
                    for (String k : KEYS) e.remove(k);
                    e.apply();
                    UpdateJob.schedule(getApplicationContext());
                    relook();
                }).show());
    }

    // ---------------------------------------------------------------- app log

    private void diary() {
        group(null);
        toggle("Log rakho", "Download, install, update aur galti likhta hai. Sirf phone me.", "diary", true, null);
        TextView make = button("Poora log banao", true);
        body.addView(make, lp(MATCH, WRAP, 0, 20, 14, 20, 0));
        LinearLayout ready = column();
        body.addView(ready, MATCH, WRAP);
        make.setOnClickListener(v -> {
            make.setText(Lang.t("Log ban raha hai…"));
            make.setEnabled(false);
            Diary.generate(getApplicationContext(), (f, n) -> {
                if (isDestroyed()) return;
                make.setText(Lang.t("Poora log banao"));
                make.setEnabled(true);
                ready(ready, f, n);
            });
        });

        List<String> all = Diary.lines(), show = new ArrayList<>();
        for (String l : all) if (only.isEmpty() || kind(l).equals(only)) show.add(l);
        LinearLayout chips = row();
        String[][] kinds = {{"", "Sab"}, {"get", "Download aur install"}, {"bad", "Galti"}};
        for (String[] k : kinds) {
            boolean on = k[0].equals(only);
            TextView c = text(k[1], 14, on ? R.color.accent : R.color.muted, true);
            c.setGravity(Gravity.CENTER);
            c.setPadding(dp(14), 0, dp(14), 0);
            c.setBackground(box(on ? R.color.accent_soft : R.color.surface, 10));
            c.setOnClickListener(v -> { only = k[0]; shown = 60; render(); });
            chips.addView(c, lp(WRAP, dp(40), 0, 0, 0, 8, 0));
        }
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        hs.setClipToPadding(false);
        hs.setPadding(dp(20), 0, dp(12), 0);
        hs.addView(chips);
        body.addView(hs, lp(MATCH, WRAP, 0, 0, 20, 0, 10));
        if (show.isEmpty()) {
            body.addView(text("Yahan abhi kuch nahi.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 12, 20, 0));
            return;
        }
        group(null);
        for (String l : show.subList(0, Math.min(shown, show.size()))) logLine(l);
        group = null;
        if (show.size() > shown) {
            TextView more = button("Aur dikhao", false);
            more.setOnClickListener(v -> { shown += 100; render(); });
            body.addView(more, lp(MATCH, WRAP, 0, 20, 12, 20, 0));
        }
        TextView wipe = button("Log saaf karo", false);
        wipe.setOnClickListener(v -> { Diary.clear(); say("Log saaf ho gaya"); render(); });
        body.addView(wipe, lp(MATCH, WRAP, 0, 20, 12, 20, 0));
    }

    private static String tag(String l) { return l.length() > 23 ? l.substring(21).split("  ", 2)[0] : ""; }

    private static String kind(String l) {
        String t = tag(l);
        return t.equals(Diary.BAD) || t.equals("CRASH") ? "bad" : t.equals("DOWNLOAD") || t.equals("INSTALL") || t.equals("UPDATE") ? "get" : "other";
    }

    private void logLine(String l) {
        String t = tag(l);
        int at = l.indexOf("  ", 21);
        LinearLayout r = row();
        r.setGravity(Gravity.TOP);
        r.setPadding(dp(16), dp(9), dp(16), dp(9));
        View dot = new View(this);
        String k = kind(l);
        dot.setBackground(circle(col(k.equals("bad") ? R.color.accent_4 : k.equals("get") ? R.color.accent_2 : R.color.muted)));
        r.addView(dot, lp(dp(8), dp(8), 0, 0, 6, 12, 0));
        LinearLayout m = column();
        TextView what = text(at < 0 ? l : l.substring(at + 2), 14, R.color.ink, false);
        what.setMaxLines(6);
        m.addView(what);
        m.addView(text(l.length() > 19 && at > 0 ? l.substring(0, 19) + "  ·  " + t : "", 12, R.color.muted, false));
        r.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
        sheet().addView(r);
    }

    private void ready(LinearLayout box, java.io.File f, int lines) {
        box.removeAllViews();
        LinearLayout c = column();
        c.setBackground(box(R.color.accent_soft, 20));
        c.setPadding(dp(18), dp(16), dp(18), dp(16));
        c.addView(text("Log taiyar hai", 17, R.color.ink, true));
        c.addView(text(Lang.f("%d line, %d KB", lines, Math.max(1, f.length() / 1024)), 14, R.color.muted, false));
        LinearLayout r = row();
        TextView a = button("Share karo", true), b = button("Phone me save", false);
        b.setBackground(box(R.color.bg, 14));
        a.setOnClickListener(v -> {
            Uri u = ApkProvider.log(this);
            Intent i = new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            i.setClipData(ClipData.newRawUri("JK Store log", u));
            startActivity(Intent.createChooser(i, Lang.t("Share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
        });
        b.setOnClickListener(v -> {
            try {
                startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                        .setType("text/plain").putExtra(Intent.EXTRA_TITLE, Diary.FILE), 78);
            } catch (android.content.ActivityNotFoundException e) {
                say("Iske liye koi app nahi mili.");
            }
        });
        r.addView(a, lp(0, WRAP, 1, 0, 0, 5, 0));
        r.addView(b, lp(0, WRAP, 1, 5, 0, 0, 0));
        c.addView(r, lp(MATCH, WRAP, 0, 0, 14, 0, 0));
        box.addView(c, lp(MATCH, WRAP, 0, 20, 12, 20, 0));
        if (Compat.animationsOn()) { // card upar se khulta hua
            c.setPivotY(0);
            c.setScaleY(.6f);
            c.setAlpha(0);
            c.animate().scaleY(1).alpha(1).setDuration(320).setInterpolator(new android.view.animation.OvershootInterpolator(1.2f)).start();
        }
    }

    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        if (request != 78 || result != RESULT_OK || data == null || data.getData() == null) return;
        try (java.io.InputStream in = new java.io.FileInputStream(Diary.made(this));
             java.io.OutputStream out = getContentResolver().openOutputStream(data.getData())) {
            out.write(Catalog.read(in));
            say("Log phone me save ho gaya");
        } catch (java.io.IOException e) {
            Diary.fail("log save", e);
            say("Nahi ho paya. Internet check karke dobara try karo.");
        }
    }

    private void say(String s) { Installer.toast(getApplicationContext(), Lang.t(s)); }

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
            Diary.note("SETTING", key + " = " + on);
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
                    Diary.note("SETTING", key + " = " + i);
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
            t.setBackground(a.box(n == now ? R.color.accent_soft : R.color.bg, 12));
            t.setSelected(n == now);
            t.setOnClickListener(v -> {
                if (n == now) return;
                p().edit().putInt("theme", n).apply();
                relook();
            });
            r.addView(t, a.lp(0, a.dp(48), 1, 4, 0, 4, 0));
        }
        a.add(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 10, 12, 10, 12));
    }

    /** Store ke icon ke teen roop. */
    private void faces() {
        LinearLayout r = row();
        String[] names = {"Laal", "Kaala", "Tiranga"};
        int[] art = {R.mipmap.ic_launcher, R.mipmap.ic_black, R.mipmap.ic_flag};
        int now = Compat.face(this);
        for (int i = 0; i < 3; i++) {
            int n = i;
            LinearLayout c = column();
            c.setGravity(Gravity.CENTER);
            c.setPadding(0, dp(12), 0, dp(10));
            c.setBackground(box(n == now ? R.color.accent_soft : R.color.surface, 16));
            android.widget.ImageView v = new android.widget.ImageView(this);
            v.setImageResource(art[i]);
            c.addView(v, dp(56), dp(56));
            TextView t = text(names[i], 14, n == now ? R.color.accent : R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            c.addView(t, lp(MATCH, WRAP, 0, 0, 6, 0, 0));
            c.setSelected(n == now);
            c.setOnClickListener(x -> {
                if (n == now) return;
                buzz(x);
                Compat.face(this, n);
                Diary.note("SETTING", "icon = " + n);
                say("Icon badal gaya. Dikhne me thoda samay lag sakta hai.");
                render();
            });
            r.addView(c, lp(0, WRAP, 1, 4, 0, 4, 0));
        }
        TextView t = text("Store ka icon", 16, R.color.ink, true);
        add(t, lp(MATCH, WRAP, 0, 18, 14, 18, 8));
        add(r, lp(MATCH, WRAP, 0, 8, 0, 8, 8));
    }

    private void colors() {
        String[] names = {"Laal", "Neela", "Hara", "Baingani", "Narangi", "Teal"};
        int now = Math.min(names.length - 1, p().getInt("color", 0));
        LinearLayout c = a.column();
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
                relook();
            });
            r.addView(hit, new LinearLayout.LayoutParams(0, a.dp(48), 1));
        }
        c.addView(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 0, 0, 0));
        a.add(c, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 10, 8, 10, 8));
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
        toggle("Screenshot allow karo", "Band karoge to screenshot aur screen recording nahi hogi", "shots", true, a::unlocked);
    }

    private void page(String name, String sub) { a.setting(name, sub, arrow(), v -> info(name, v)); }

    /** Reviews chalu hon aur JK Store khud list me ho tabhi; warna "Coming soon". */
    private void rate() {
        App me = Catalog.find(a.getPackageName());
        boolean ready = Reviews.on() && me != null;
        TextView soon = a.text("Coming soon", 13, R.color.muted, true);
        a.setting("Rate us", "JK Store kaisa laga? Star do", ready ? arrow() : soon, v -> {
            if (ready) go(new Intent(a, DetailActivity.class).putExtra("pkg", me.pkg).putExtra("rate", true), v, null, 18, col(R.color.surface), 0);
            else say("Rating jaldi chalu hogi");
        });
    }

    private void share() {
        Uri u = ApkProvider.uri(a);
        Intent i = new Intent(Intent.ACTION_SEND).setType(ApkProvider.TYPE).putExtra(Intent.EXTRA_STREAM, u)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        i.setClipData(ClipData.newRawUri("JK Store", u));
        a.startActivity(Intent.createChooser(i, Lang.t("JK Store share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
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
