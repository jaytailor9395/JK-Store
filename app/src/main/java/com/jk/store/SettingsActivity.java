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
    static final String[] PARTS = {"Updates aur download", "Notifications", "Dikhawat", "Suraksha", "App log", "Madad", "Jaankari", "Festival", "App test", "Jaldi aayega", "Security aur App Health"};
    static final int[] ORDER = Fest.TESTING ? new int[] {8, 10, 0, 1, 2, 7, 3, 4, 5, 6, 9} : new int[] {10, 0, 1, 2, 7, 3, 4, 5, 6, 9}; // screen par kis kram me
    static final int[] ICONS = {R.drawable.ic_update, R.drawable.ic_bell, R.drawable.ic_paint, R.drawable.ic_shield, R.drawable.ic_log, R.drawable.ic_help, R.drawable.ic_info, R.drawable.ic_fest, R.drawable.ic_test, R.drawable.ic_soon, R.drawable.ic_pulse};
    /** Har vibhag ka rang: bahar ka card aur andar ka page dono isi se. */
    static final int[] TONE = {0, 1, 4, 5, 1, 0, 5, 3, 4, 3, 2};
    static final int[] HOURS = {1, 6, 24};
    static final float[] SIZES = {.88f, 1, 1.15f, 1.3f};
    private static final String[] KEYS = {"auto", "auto_night", "every", "wifi_only", "notify", "notify_new", "notify_update",
            "notify_done", "quiet", "theme", "lang", "color", "size", "calm", "lock", "shots", "diary", "buzz", "fest", "fest_test", "fest_date", "notify_cast",
            "font", "mood", "weather", "glass", "tilt", "tone", "sound", "together", "beta", "remind", "suggest", "voice", "finger", "easy", "saver", "guard", "guard_fix", "film", "mini", "dawn", "rest", "gamemode", "z_check", "z_story", "z_reels", "z_game", "z_mood", "z_pack", "z_top", "z_soon", "puller"};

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
            case 7: { int f = Fest.now(a); return !Fest.on(a) ? "Tahevar ki design band hai" : f < 0 ? "Tahevar aate hi app sajegi" : Lang.f("Abhi: %s", Fest.NAME[f]); }
            case 8: return "A se Z tak sab kuch, pass ya fail";
            case 10: return GuardActivity.about(a);
            case 9: return "Review, chat, leaderboard aur login";
            case 5: return "Sawal, problem, community aur share";
            default: return "About, kya naya hai, privacy aur terms";
        }
    }

    private int part() { return Math.max(0, Math.min(PARTS.length - 1, getIntent().getIntExtra("part", 0))); }

    @Override String title() { return PARTS[part()]; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) { only = b.getString("only", ""); allDays = b.getBoolean("days"); }
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putString("only", only);
        b.putBoolean("days", allDays);
    }

    private SharedPreferences p() { return prefs(); }

    @Override LinearLayout sheet() { return group == null ? body : group; }

    /** Judi hui settings ka ek samooh; har samooh ka apna rang, pehla page ke rang me. */
    private void group(String title) {
        seal();
        rowTone = (TONE[part()] + 2 * groups + groups / 3) % TINT.length; // teen ke baad baaki teen rang
        groups++;
        if (title != null) {
            TextView t = text(title, 15, R.color.accent, true);
            t.setTextColor(getColor(INK[rowTone]));
            body.addView(t, lp(MATCH, WRAP, 0, 26, 18, 24, 8));
        }
        group = column();
        body.addView(group, lp(MATCH, WRAP, 0, 16, title == null ? 8 : 0, 16, 0));
    }

    private int groups;

    private void seal() {
        if (group != null) Skin.seal(this, group);
        group = null;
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
        groups = 0;
        hero(ICONS[part()], PARTS[part()], about(this, part()), TONE[part()]);
        switch (part()) {
            case 0: updates(); break;
            case 1: notifications(); break;
            case 2: look(); break;
            case 3: group(null); lock(); break;
            case 4: diary(); break;
            case 5: help(); break;
            case 7: festival(); break;
            default: about();
        }
        seal();
    }

    private void home() { MainActivity.relook(); }

    private void updates() {
        group("Auto update");
        toggle("Auto update", "Wi-Fi milte hi download. Android 12 se khud lag bhi jaata hai.", "auto", true, null);
        choice("Auto update ka samay", "auto_night", 0, null, "Kabhi bhi", "Raat 12 se 6");
        choice("Naya version kab dekhe", "every", 0, () -> UpdateJob.schedule(getApplicationContext()), "Har 1 ghante", "Har 6 ghante", "Din me ek baar");
        toggle("Beta tester club", "Naye version sabse pehle, taiyar hone se pehle hi", "beta", false, () -> { Catalog.again(this); render(); });
        setting("Abhi naya version dekho", "Dabao aur turant pata karo", arrow(), v -> checkNow());
        group("JK Store khud");
        setting("Version", Patch.version(), arrow(), v -> info(InfoActivity.NEWS, v));
        setting("Patch", Patch.now.n > 0 ? "Laga hua hai. Chhote sudhar bina install ke aate hain." : "Abhi koi nahi. Chhote sudhar bina install ke aate hain.", arrow(), v -> checkNow());
        group("Download");
        setting("Saare download", "Roko, aage badhao, kram badlo", arrow(), v -> downloads(v));
        choice("Ek saath kitne download", "together", 1, null, "1", "2", "3");
        toggle("Game mode ki jaanch", "Khelne se pehle battery, garmi aur RAM dekhe", "gamemode", true, null);
        toggle("Data saver", "Mobile data par photo aur trailer apne aap nahi aayenge", "saver", false, null);
        toggle("Download sirf Wi-Fi par", "Mobile data par pehle poochega", "wifi_only", false, null);
        setting("Cache saaf karo", Lang.f("%s jagah gheri hai", Images.size(this)), arrow(), v -> {
            Images.clear(this);
            say("Cache saaf ho gaya");
            render();
        });
    }

    private void checkNow() {
        say("Dekh raha hoon…");
        int had = Patch.now.n;
        Catalog.refresh(this, ok -> {
            if (Patch.now.n != had) {
                Installer.toast(getApplicationContext(), Lang.f("Patch %d lag gaya", Patch.now.n));
                if (!isDestroyed()) relook();
                return;
            }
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
        toggle("JK Channel ka message", null, "notify_cast", true, null);
        toggle("Na chali apps ki yaad", "30 din se band apps, hafte me ek baar", "remind", true, null);
        toggle("Aaram ki yaad", "1 ghanta lagataar khelne par", "rest", true, null);
        toggle("Subah ek hi khabar", "Raat ke update alag-alag nahi, subah ek saath", "dawn", true, null);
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
        choice("Font", "font", 0, this::relook, "Normal", "Patla", "Kitab jaisa", "Khel jaisa", "Computer jaisa", "Haath ka likha");
        choice("Bol kar search ki bhasha", "voice", 0, null, "English", "हिन्दी", "ગુજરાતી");
        toggle("Aasan mode", "Bade akshar aur bade button, buzurgon ke liye", "easy", false, this::relook);
        group("Home par kya dikhe");
        toggle("Namaste card", "Naam, aasman aur aaj ka inaam", "mood", false, this::home);
        toggle("Upar ke gol nishan", "Apps ki nayi khabar, story jaise", "z_story", false, this::home);
        toggle("Reels", "Har app ka trailer poori screen par", "z_reels", false, this::home);
        toggle("Game Zone", "Khelne ka samay aur phone ki haalat", "z_game", false, this::home);
        toggle("Mood", "Mood se app dhoondho", "z_mood", false, this::home);
        toggle("App pack", "Kai apps ek link me dost ko", "z_pack", false, this::home);
        toggle("Meri top 5", "Status par lagane wala poster", "z_top", false, this::home);
        toggle("APK check", "File ya link asli hai? Install se pehle jaancho", "z_check", true, this::home);
        toggle("Aane wali", "Jaldi aane wali apps aur vote", "z_soon", false, this::home);
        group("Mahaul");
        toggle("Mausam", "Mahine ke hisaab se baarish, kohra aur dhoop", "weather", true, this::home);
        toggle("Sheeshe jaisa header", "Peeche ki list dhundhli dikhegi. Android 12 se.", "glass", true, this::home);
        toggle("Jhukane par 3D banner", "Phone hilao, banner ghoomega", "tilt", true, this::home);
        toggle("Trailer khud chale", "Wi-Fi par, bina awaaz. Mobile data par dabane se hi.", "film", true, null);
        toggle("Chhota player", "Trailer chalte page neeche karo to kone me chalta rahe", "mini", true, null);
        toggle("App ke rang ka page", "Icon ke rang se page rangeen", "tone", true, null);
        toggle("Awaazein", "Install, update aur badge par. Silent me chup.", "sound", true, () -> { if (p().getBoolean("sound", true)) Sound.play(this, Sound.DONE); });
        toggle("Tumhare liye", "Home par tumhari pasand ki apps", "suggest", true, this::home);
        group("Motion");
        toggle("Animation kam karo", "Purane phone me app tez lagegi", "calm", false, this::relook);
        toggle("Halka vibration", "Button dabane par", "buzz", true, null);
        choice("Neeche khinchne par kya aaye", "puller", 0, null, Puller.NAMES);
        group("Phone ki home screen");
        faces();
        if (Compat.canPin(this)) setting("JK Store widget lagao", "Aaj ki app aur updates ki ginti", arrow(), v -> { if (!Compat.pin(this)) say("Widget home screen par ungli dabakar lagao."); });
    }

    private void help() {
        group("Madad");
        page(InfoActivity.HELP, "Sawal aur unke jawab");
        page(InfoActivity.REPORT, "Phone ki jaankari ke saath message taiyar hoga");
        group("Judo aur batao");
        setting("JK Channel", "JK ke saare message ek jagah", arrow(), v -> CastView.channel(this, v));
        page(InfoActivity.COMMUNITY, "WhatsApp, Telegram, Discord aur baaki");
        rate();
        setting("JK Store share karo", "App ki file dost ko bhejo", arrow(), v -> share());
        setting("Dost se aayi app lagao", "APK ya link asli hai ya nahi, yahan jaancho", arrow(), v -> go(new Intent(a, ReceiveActivity.class), v, null, 18, col(R.color.surface), 0));
    }

    private void about() {
        group("App");
        page(InfoActivity.ABOUT, "Developer, credits aur app ki jaankari");
        page(InfoActivity.NEWS, "Har version me kya badla");
        setting("App ka tour", "Phir se dekho", arrow(), v -> { MainActivity.wantTour = true; finish(); });
        group("Niyam");
        setting("Privacy Policy", "Tumhara data kahan rehta hai", arrow(), v -> info(InfoActivity.PRIVACY, v));
        setting("Terms & Conditions", "Dobara padho", arrow(), v -> info(InfoActivity.TERMS, v));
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
        seal();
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
            c.setBackground(box(on ? R.color.accent_soft : R.color.surface, 20));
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
        seal();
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
        boolean shut = Patch.now.off.contains(key); // is hisse me gadbad mili, patch ne roka
        Switch s = sw(Patch.CAN.contains(key) ? Patch.on(this, key, normal) : p().getBoolean(key, normal));
        s.setEnabled(!shut);
        s.setOnCheckedChangeListener((v, on) -> {
            p().edit().putBoolean(key, on).apply();
            Diary.note("SETTING", key + " = " + on);
            if (after != null) v.postDelayed(after, 180); // switch poora khisak jaye
        });
        a.setting(title, shut ? "Sudhar chal raha hai, thode din band" : sub, s, null);
    }

    private void choice(String title, String key, int normal, Runnable after, String... names) {
        int now = Math.min(names.length - 1, p().getInt(key, normal));
        java.util.function.IntConsumer pick = i -> {
            p().edit().putInt(key, i).apply();
            Diary.note("SETTING", key + " = " + i);
            if (after != null) after.run();
            if (!a.isDestroyed()) a.render();
        };
        if (names.length > 3) { a.setting(title, names[now], arrow(), v -> Skin.sheet(a, title, names, now, pick)); return; }
        LinearLayout c = column(), top = row();
        c.setPadding(dp(14), dp(14), dp(14), dp(14));
        top.addView(Skin.badge(this, Skin.icon(title), getColor(TINT[rowTone]), getColor(INK[rowTone]), 42), dp(42), dp(42));
        top.addView(text(title, 16, R.color.ink, true), lp(0, WRAP, 1, 14, 0, 0, 0));
        c.addView(top);
        c.addView(Skin.options(this, names, now, pick), lp(MATCH, WRAP, 0, 0, 12, 0, 0));
        add(c, lp(MATCH, WRAP, 0, 0, 0, 0, 0));
    }

    private void themes() {
        LinearLayout r = a.row();
        int now = p().getInt("theme", 0);
        String[] names = {"Phone jaisa", "Light", "Dark", "Kaala"};
        for (int i = 0; i < 4; i++) {
            int n = i;
            LinearLayout c = column();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            c.setPadding(dp(8), dp(8), dp(8), dp(10));
            c.setBackground(box(n == now ? R.color.accent_soft : R.color.surface, 20));
            c.addView(new Skin.Mini(this, n), lp(MATCH, dp(104), 0, 0, 0, 0, 8));
            TextView t = a.text(names[i], 13, n == now ? R.color.accent : R.color.ink, true);
            t.setGravity(Gravity.CENTER);
            t.setMaxLines(2);
            c.addView(t, MATCH, WRAP);
            c.setSelected(n == now);
            c.setOnClickListener(v -> {
                if (n == now) return;
                buzz(v);
                p().edit().putInt("theme", n).apply();
                relook();
            });
            r.addView(c, a.lp(0, BaseActivity.MATCH, 1, 2, 0, 2, 0));
        }
        pad(r, 8, 10);
    }

    /** Apni banawat wali line (theme, rang, icon): kinare ke andar jagah. */
    private void pad(View v, int side, int tall) {
        v.setPadding(dp(side), dp(tall), dp(side), dp(tall));
        add(v, lp(MATCH, WRAP, 0, 0, 0, 0, 0));
    }

    // ---------------------------------------------------------------- tahevar

    private void festival() {
        int now = Fest.now(this), day = Fest.today(this);
        Fest.Day cur = Fest.at(day);
        body.addView(now >= 0 ? Festive.card(this, now, Fest.testing(this) ? "Testing" : "Abhi chal raha hai", Fest.WISH[now], Fest.line(this, now))
                : text("Abhi koi tahevar nahi. 5 din pehle design apne aap aayegi aur 5 din baad chali jayegi.", 15, R.color.muted, false),
                lp(MATCH, now >= 0 ? dp(168) : WRAP, 0, 20, 8, 20, 0));
        group(null);
        toggle("Tahevar ki design", "5 din pehle se 5 din baad tak, apne aap", "fest", true, this::relook);
        long t = Clock.now();
        setting("India ka samay (server se)", t == 0 ? "Internet aate hi milega" : Clock.text(t), text("IST", 13, R.color.muted, true), v -> render());
        if (Fest.TESTING) testing(now);
        group("Aane wale tahevar");
        int n = 0;
        for (Fest.Day d : Fest.all()) {
            if (d.to < day || !allDays && n >= 6) continue;
            n++;
            LinearLayout r = row();
            r.setPadding(dp(16), dp(10), dp(18), dp(10));
            r.addView(new Festive.Stamp(this, d.id), dp(42), dp(42));
            LinearLayout m = column();
            m.addView(text(Fest.NAME[d.id], 16, R.color.ink, true));
            m.addView(text(Lang.f("Design: %s se %s", Clock.date(d.from - Fest.AROUND, "d MMM"), Clock.date(d.to + Fest.AROUND, "d MMM")), 13, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 14, 0, 8, 0));
            r.addView(text(Clock.date(d.from, "d MMM yyyy"), 14, d == cur ? R.color.accent : R.color.ink, true));
            sheet().addView(r);
        }
        if (!allDays) setting("2031 tak ki saari tareekhein", Lang.f("%d tahevar", Fest.all().size()), arrow(), v -> { allDays = true; render(); });
        body.addView(text("Kuch tahevar chand ya panchang par hain, unme 1 din ka farak ho sakta hai.", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 24, 12, 24, 0));
    }

    private boolean allDays;

    /** Sirf jaanch ke liye: koi bhi tahevar abhi dekho. */
    private void testing(int now) {
        SharedPreferences p = p();
        int test = p.getInt("fest_test", -1), date = p.getInt("fest_date", 0);
        group("Testing");
        if (Fest.testing(this)) setting("Automatic par wapas jao", test >= 0 ? Lang.f("Abhi: %s", Fest.NAME[test]) : Lang.f("Abhi ki tareekh: %s", Clock.date(date, "d MMM yyyy")), text("↺", 22, R.color.accent, true), v -> test(-1, 0));
        int cols = Math.max(3, Math.min(6, roomDp() / 118));
        LinearLayout line = null;
        for (int i = 0; i < Fest.ID.length; i++) {
            int id = i;
            LinearLayout c = column();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            c.setPadding(dp(4), dp(10), dp(4), dp(10));
            c.setBackground(box(test == i ? R.color.accent_soft : R.color.surface, 16));
            c.addView(new Festive.Stamp(this, i), dp(50), dp(50));
            TextView n = text(Fest.NAME[i], 12, test == i ? R.color.accent : R.color.ink, true);
            n.setGravity(Gravity.CENTER);
            n.setMinLines(2);
            c.addView(n, lp(MATCH, WRAP, 0, 0, 6, 0, 0));
            c.setSelected(test == i);
            c.setOnClickListener(v -> { buzz(v); test(id, 0); });
            if (i % cols == 0) add(line = row(), lp(MATCH, WRAP, 0, 8, i == 0 ? 8 : 0, 8, 0));
            line.addView(c, lp(0, WRAP, 1, 2, 2, 2, 2));
        }
        for (int i = 0; i < sheet().getChildCount(); i++) { View v = sheet().getChildAt(i); if (v instanceof LinearLayout && !v.isClickable()) v.setPadding(dp(8), dp(3), dp(8), dp(3)); }
        while (line.getChildCount() < cols) line.addView(new View(this), lp(0, 1, 1, 2, 0, 2, 0));
        setting("Tareekh daal kar dekho", date == 0 ? "Us din app kaisi dikhegi" : Clock.date(date, "d MMM yyyy"), arrow(), v -> {
            String[] x = Clock.date(Fest.today(this) == 0 ? Clock.day(2027, 1, 14) : Fest.today(this), "yyyy-MM-dd").split("-");
            new android.app.DatePickerDialog(this, (q, y, m, d) -> test(-1, Clock.day(y, m + 1, d)), Integer.parseInt(x[0]), Integer.parseInt(x[1]) - 1, Integer.parseInt(x[2])).show();
        });
        setting("Splash dobara dekho", "Home par jaakar chalegi", arrow(), v -> { MainActivity.wantSplash = true; finish(); });
    }

    private void test(int id, int day) {
        p().edit().putInt("fest_test", id).putInt("fest_date", day).putBoolean("fest", true).apply();
        Diary.note("SETTING", "festival test = " + (id >= 0 ? Fest.ID[id] : day > 0 ? Clock.date(day, "yyyy-MM-dd") : "automatic"));
        relook();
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
                say("Icon chun liya. App se bahar jaate hi badal jayega.");
                render();
            });
            r.addView(c, lp(0, WRAP, 1, 4, 0, 4, 0));
        }
        LinearLayout c = column();
        c.addView(text("Store ka icon", 16, R.color.ink, true), lp(MATCH, WRAP, 0, 10, 0, 10, 8));
        c.addView(r, MATCH, WRAP);
        pad(c, 8, 14);
    }

    private void colors() {
        String[] names = Compat.wallpaper(this, false) != null ? new String[] {"Laal", "Neela", "Hara", "Baingani", "Narangi", "Teal", "Wallpaper"} : new String[] {"Laal", "Neela", "Hara", "Baingani", "Narangi", "Teal"};
        int now = Math.min(names.length - 1, p().getInt("color", 0));
        LinearLayout c = a.column();
        LinearLayout r = a.row();
        for (int i = 0; i < names.length; i++) {
            int n = i;
            FrameLayout hit = new FrameLayout(a);
            View dot = new View(a);
            android.graphics.drawable.GradientDrawable g = BaseActivity.circle(i == 6 ? Compat.wallpaper(this, false)[3] : a.getColor(BaseActivity.BRANDS[i]));
            if (n == now) { g.setShape(android.graphics.drawable.GradientDrawable.RECTANGLE); g.setCornerRadius(dp(15)); } // chuna hua bada aur chaukor
            dot.setBackground(g);
            hit.addView(dot, new FrameLayout.LayoutParams(a.dp(n == now ? 42 : 34), a.dp(n == now ? 42 : 34), Gravity.CENTER));
            if (n == now) {
                TextView tick = a.text("✓", 16, R.color.on_brand, true);
                tick.setGravity(Gravity.CENTER);
                hit.addView(tick, BaseActivity.MATCH, BaseActivity.MATCH);
            }
            if (i == 6 && n != now) { TextView w = a.text("W", 13, R.color.on_brand, true); w.setGravity(Gravity.CENTER); hit.addView(w, BaseActivity.MATCH, BaseActivity.MATCH); }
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
        if (fest >= 0) c.addView(text("Tahevar ke dauraan uska rang chalta hai, baad me tumhara.", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 8, 2, 8, 4));
        pad(c, 8, 12);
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
        toggle("Install se pehle fingerprint", "Fingerprint ya phone ka PIN dekar hi install", "finger", false, () -> {
            if (!p().getBoolean("finger", false) || a.getSystemService(KeyguardManager.class).isDeviceSecure()) return;
            p().edit().putBoolean("finger", false).apply();
            say("Pehle phone me PIN, pattern ya fingerprint lagao.");
            render();
        });
        group("Bachche aur chhupi apps");
        Switch k = sw(Kids.on(this));
        k.setOnClickListener(v -> {
            boolean on = k.isChecked();
            k.setChecked(!on);
            if (on) Kids.make(this, this::relook); else Kids.ask(this, () -> { Kids.off(this); Catalog.again(this); relook(); });
        });
        a.setting("Bachchon ka mode", "Sirf bachchon wali apps. Install aur Settings par PIN. Sirf JK Store ke andar.", k, null);
        ((View) k.getParent()).setOnClickListener(v -> k.performClick());
        java.util.Set<String> hide = p().getStringSet("hidden", java.util.Collections.emptySet());
        setting("Chhupi hui apps", hide.isEmpty() ? "Koi app chhupi nahi" : Lang.f("%d chhupi hui", hide.size()), arrow(), v -> {
            if (hide.isEmpty()) say("Kisi app ko dabaye rakho aur Ye app chhupao chuno.");
            else if (a.getSystemService(KeyguardManager.class).isDeviceSecure()) askPhone(this::hidden); else hidden();
        });
    }

    private void hidden() {
        java.util.Set<String> hide = new java.util.TreeSet<>(p().getStringSet("hidden", java.util.Collections.emptySet()));
        String[] pkg = hide.toArray(new String[0]), names = new String[pkg.length];
        for (int i = 0; i < pkg.length; i++) {
            names[i] = pkg[i];
            for (App x : Catalog.all()) if (x.pkg.equals(pkg[i])) names[i] = x.name;
        }
        new AlertDialog.Builder(this).setTitle(Lang.t("Dabao to wapas dikhegi")).setItems(names, (d, i) -> {
            hide.remove(pkg[i]);
            p().edit().putStringSet("hidden", new java.util.HashSet<>(hide)).apply();
            Catalog.again(this);
            say("App wapas store me aa gayi");
            render();
        }).setNegativeButton(Lang.t("Cancel"), null).show();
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
        a.startActivity(Intent.createChooser(i, Lang.t("JK Store share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                .putExtra(Intent.EXTRA_EXCLUDE_COMPONENTS, new android.content.ComponentName[] {new android.content.ComponentName(a, LinkActivity.class)}));
    }
}
