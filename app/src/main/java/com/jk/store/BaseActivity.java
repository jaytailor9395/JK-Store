package com.jk.store;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.content.SharedPreferences;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.content.res.ColorStateList;
import android.content.res.Configuration;
import android.graphics.Outline;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewOutlineProvider;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.Switch;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;
import java.util.function.Function;

/** Dono screens ke common views aur Install button ka logic. */
abstract class BaseActivity extends Activity {
    static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT, WRAP = ViewGroup.LayoutParams.WRAP_CONTENT;
    static final String[] FONTS = {"sans-serif", "sans-serif-condensed", "serif", "casual", "monospace", "cursive"};
    static Typeface BOLD = Typeface.create("sans-serif-medium", Typeface.NORMAL), PLAIN = Typeface.DEFAULT;
    private static int face;

    /** Settings me chuna hua font, poori app me. */
    private static void font(int n) {
        if (n == face) return;
        face = n = Math.max(0, Math.min(FONTS.length - 1, n));
        PLAIN = n == 0 ? Typeface.DEFAULT : Typeface.create(FONTS[n], Typeface.NORMAL);
        BOLD = n == 0 ? Typeface.create("sans-serif-medium", Typeface.NORMAL) : Typeface.create(FONTS[n], Typeface.BOLD);
    }

    private final List<Runnable> buttons = new ArrayList<>();
    private final Runnable onState = () -> {
        for (Runnable r : new ArrayList<>(buttons)) r.run();
        stateChanged();
    };

    void stateChanged() {}
    Cover cover; // khula hua menu ya sheet
    final java.util.Map<String, View> rows = new java.util.HashMap<>();
    private View testBar;

    /** Splash, tour, menu ya sheet upar ho to patti unke button na dhake. */
    boolean covered() { return cover != null; }

    /** App test chal raha ho to har screen par Pass / Fail ki patti. */
    void testBar() {
        ViewGroup root = (ViewGroup) getWindow().getDecorView();
        if (testBar != null) root.removeView(testBar);
        testBar = null;
        Tests.Test t = Tests.active == null ? null : Tests.find(Tests.active);
        if (t == null || covered()) return;
        LinearLayout c = column();
        c.setBackground(box(R.color.ink, 22));
        c.setElevation(dp(10));
        c.setPadding(dp(16), dp(10), dp(12), dp(12));
        TextView n = text(t.name, 15, R.color.bg, true), h = text(t.how, 12, R.color.bg, false);
        c.addView(oneLine(n));
        h.setMaxLines(2);
        c.addView(h, lp(MATCH, WRAP, 0, 0, 0, 0, 8));
        LinearLayout r = row();
        r.addView(verdict(t, "✓ Pass", R.color.brand_2, Tests.PASS), lp(0, dp(42), 1, 0, 0, 4, 0));
        r.addView(verdict(t, "✕ Fail", R.color.brand, Tests.FAIL), lp(0, dp(42), 1, 4, 0, 4, 0));
        TextView back = text("Wapas", 14, R.color.bg, true);
        back.setGravity(Gravity.CENTER);
        back.setOnClickListener(v -> endTest());
        r.addView(back, lp(0, dp(42), 1, 4, 0, 0, 0));
        c.addView(r);
        android.widget.FrameLayout.LayoutParams p = new android.widget.FrameLayout.LayoutParams(Math.min(root.getResources().getDisplayMetrics().widthPixels - dp(24), dp(460)), WRAP, Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
        p.bottomMargin = Math.max(edge[3], dp(24)) + dp(this instanceof MainActivity ? 72 : 12);
        root.addView(testBar = c, p);
    }

    private View verdict(Tests.Test t, String s, int tone, int state) {
        TextView b = text(s, 15, R.color.on_brand, true);
        b.setGravity(Gravity.CENTER);
        GradientDrawable g = new GradientDrawable();
        g.setColor(getColor(tone));
        g.setCornerRadius(dp(12));
        b.setBackground(g);
        b.setOnClickListener(v -> { buzz(v); Tests.mark(this, t.id, state, ""); endTest(); });
        return b;
    }

    /** Test ki list par wapas, usi jagah. */
    private void endTest() {
        if (cover != null) cover.close();
        if (this instanceof TestActivity) {
            Tests.active = null;
            testBar();
            render();
            return;
        }
        startActivity(new Intent(this, TestActivity.class).addFlags(Intent.FLAG_ACTIVITY_REORDER_TO_FRONT));
        overridePendingTransition(0, 0);
        if (!(this instanceof MainActivity)) close();
    }

    private App waiting; // "Allow" screen se wapas aane par yahi install hogi

    private static int visible;
    static boolean visible() { return visible > 0; }

    static BaseActivity top; // jo page abhi saamne hai; hatte hi khaali

    @Override protected void onPause() { super.onPause(); if (top == this) { top = null; InstallReceiver.covered(); } }

    private void afterShown(Runnable r) { getWindow().getDecorView().postDelayed(() -> { if (top == this) r.run(); }, 500); }

    @Override protected void onStart() {
        super.onStart();
        if (visible == 0 && leftAt > 0 && android.os.SystemClock.elapsedRealtime() - leftAt > 60000) open = false; // 1 minute bahar rahe
        visible++;
        Installer.listen(onState);
        guard();
    }
    @Override protected void onStop() { super.onStop(); if (--visible == 0) { Compat.faceLater(this, out); leftAt = android.os.SystemClock.elapsedRealtime(); UpdateJob.whenWifi(this, Catalog.apps, 60000); } Installer.unlisten(onState); }

    @Override protected void onResume() {
        super.onResume();
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(this);
        App a = waiting;
        waiting = null;
        if (a != null && Compat.canInstall(this)) Installer.start(this, a);
        top = this;
        out = false;
        afterShown(() -> InstallReceiver.back(this));
        render();
        if (this instanceof TestActivity) { if (testBar != null) { ((ViewGroup) testBar.getParent()).removeView(testBar); testBar = null; } } else testBar();
    }

    private static boolean out; // hum khud kisi aur app me bhej rahe hain (install, file chunna, share): wapas aayenge

    @Override public void startActivityForResult(Intent i, int request, android.os.Bundle b) {
        String to = i.getComponent() == null ? "" : i.getComponent().getPackageName();
        out = !to.equals(getPackageName());
        super.startActivityForResult(i, request, b);
    }

    abstract void render();

    /** Screen ke kinaron par system ki jagah: left, top, right, bottom. */
    int[] edge = new int[4];

    /** Poori screen istemal karo; onEdge apni views ko bars aur notch se bachata hai. */
    void edgeToEdge(View root, Runnable onEdge) {
        Compat.noNavScrim(getWindow());
        bars(false, false);
        Floor floor = new Floor(floorTone(), col(R.color.line), dp(1) / 2f);
        root.setForeground(floor);
        root.setOnApplyWindowInsetsListener((v, i) -> {
            edge = Compat.insets(i);
            floor.high = floorTone() == 0 ? 0 : Compat.buttons(i);
            root.invalidate();
            onEdge.run();
            return i;
        });
    }

    /** Phone ke back/home/recent button ke peeche ki pakki patti; 0 = is page par nahi (poori screen wale). */
    int floorTone() { return Build.VERSION.SDK_INT < 27 ? 0xFF1D1917 : col(R.color.bg); }

    /** Teen button wale phone me list aur tab bar button ke peeche nahi dikhte: dono alag, saaf. */
    private static final class Floor extends android.graphics.drawable.Drawable {
        private final android.graphics.Paint p = new android.graphics.Paint();
        private final int tone, edge;
        private final float thin;
        int high;

        Floor(int tone, int edge, float thin) { this.tone = tone; this.edge = edge; this.thin = Math.max(1, thin); }

        @Override public void draw(android.graphics.Canvas c) {
            if (high == 0) return;
            android.graphics.Rect b = getBounds();
            p.setColor(tone);
            c.drawRect(b.left, b.bottom - high, b.right, b.bottom, p);
            p.setColor(edge);
            c.drawRect(b.left, b.bottom - high, b.right, b.bottom - high + thin, p);
        }

        @Override public void setAlpha(int a) {}
        @Override public void setColorFilter(android.graphics.ColorFilter f) {}
        @Override public int getOpacity() { return android.graphics.PixelFormat.TRANSLUCENT; }
    }

    /** Laal ke upar safed icon, baaki jagah theme ke hisaab se. */
    void bars(boolean topRed, boolean bottomRed) {
        boolean night = (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK)
                == Configuration.UI_MODE_NIGHT_YES;
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                | (night || topRed ? 0 : View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR)
                | (night || bottomRed ? 0 : View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR));
    }

    private static final int[] ACCENTS = {R.color.accent, R.color.accent_1, R.color.accent_2, R.color.accent_3, R.color.accent_4, R.color.accent_5, R.color.accent_6, R.color.accent_7};
    private static final int[] SOFTS = {R.color.accent_soft, R.color.soft_1, R.color.soft_2, R.color.soft_3, R.color.soft_4, R.color.soft_5, R.color.soft_6, R.color.soft_7};
    private static final int[] ONS = {R.color.on_accent, R.color.on_1, R.color.on_2, R.color.on_3, R.color.on_4, R.color.on_5, R.color.on_6, R.color.on_7};
    static final int[] BRANDS = {R.color.brand, R.color.brand_1, R.color.brand_2, R.color.brand_3, R.color.brand_4, R.color.brand_5};
    private static final int[] BRAND8 = {R.color.brand, R.color.brand_1, R.color.brand_2, R.color.brand_3, R.color.brand_4, R.color.brand_5, R.color.brand_6, R.color.brand_7};
    private static final int[] STYLES = {0, R.style.Accent1, R.style.Accent2, R.style.Accent3, R.style.Accent4, R.style.Accent5, R.style.Accent6, R.style.Accent7};
    private int look;
    private int[] wall; // wallpaper ke rang
    private boolean amoled;
    int fest = -1; // chalta tahevar, -1 = aam din

    /** Rang, Settings me chune hue "App ka rang" ke hisaab se. */
    int col(int id) {
        if (wall != null) {
            if (id == R.color.accent) return wall[0];
            if (id == R.color.accent_soft) return wall[1];
            if (id == R.color.on_accent) return wall[2];
            if (id == R.color.brand) return wall[3];
        }
        if (amoled) {
            if (id == R.color.bg) return 0xFF000000;
            if (id == R.color.surface) return 0xFF14110F;
            if (id == R.color.line) return 0xFF2A2522;
        }
        if (look == 0 || id != R.color.accent && id != R.color.accent_soft && id != R.color.on_accent && id != R.color.brand) { // chuna hua rang patch se nahi badalta
            int was = getColor(id);
            return Patch.color(this, id, was);
        }
        if (id == R.color.accent) id = ACCENTS[look];
        else if (id == R.color.accent_soft) id = SOFTS[look];
        else if (id == R.color.on_accent) id = ONS[look];
        else if (id == R.color.brand) id = BRAND8[look];
        return getColor(id);
    }

    boolean night() { return (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES; }

    void tint(android.widget.Switch s) {
        s.setThumbDrawable(Skin.thumb(this));
        s.setTrackDrawable(Skin.track(this));
        s.setShowText(false);
        s.setSwitchMinWidth(dp(54));
        s.setBackground(null);
    }

    @Override protected void onCreate(android.os.Bundle b) {
        Diary.start(this); // sabse pehle: nabz isi page se ginti shuru kare
        Clock.start(this);
        UpdateJob.tidy(this);
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(this);
        fest = Fest.now(this);
        look = fest >= 0 ? Scenery.LOOK[fest] : Math.max(0, Math.min(BRANDS.length - 1, prefs().getInt("color", 0)));
        amoled = prefs().getInt("theme", 0) == 3;
        if (fest < 0 && prefs().getInt("color", 0) == 6) wall = Compat.wallpaper(this, (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES);
        if (wall != null) { look = 0; getTheme().applyStyle(R.style.AccentWall, true); }
        if (look > 0) getTheme().applyStyle(STYLES[look], true);
        super.onCreate(b);
        if (b == null) Diary.note("SCREEN", getClass().getSimpleName().replace("Activity", "") + where());
    }

    private String where() {
        String s = "";
        for (String k : new String[] {"page", "category", "pkg", "part"}) if (getIntent().hasExtra(k)) s += " " + getIntent().getExtras().get(k);
        return s;
    }

    // ---------------------------------------------------------------- app lock

    private static boolean open, asking;
    private static long leftAt;
    private View shield;

    static boolean locked(Context c) {
        return !open && c.getSharedPreferences("jk", MODE_PRIVATE).getBoolean("lock", false)
                && c.getSystemService(android.app.KeyguardManager.class).isDeviceSecure();
    }

    boolean shielded() { return shield != null; }

    void unlocked() {
        open = true;
        guard();
    }

    private void guard() {
        Compat.privacy(this, prefs().getBoolean("lock", false), !prefs().getBoolean("shots", true));
        ViewGroup root = (ViewGroup) getWindow().getDecorView();
        View content = findViewById(android.R.id.content);
        if (!locked(this)) {
            if (shield != null) root.removeView(shield);
            shield = null;
            content.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_AUTO);
            return;
        }
        if (shield == null) {
            LinearLayout l = column();
            l.setGravity(Gravity.CENTER);
            l.setBackgroundColor(col(R.color.bg));
            l.setClickable(true);
            l.addView(new Bag.Logo(this), dp(88), dp(88));
            l.addView(text("JK Store lock hai", 20, R.color.ink, true), lp(WRAP, WRAP, 0, 0, 20, 0, 24));
            TextView b = text("Kholo", 16, R.color.on_accent, true);
            b.setGravity(Gravity.CENTER);
            b.setBackground(box(R.color.accent, 14));
            b.setOnClickListener(v -> ask());
            l.addView(b, dp(180), dp(52));
            root.addView(shield = l, MATCH, MATCH);
            content.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);
        }
        if (!asking) ask();
    }

    private void ask() {
        android.content.Intent i = getSystemService(android.app.KeyguardManager.class)
                .createConfirmDeviceCredentialIntent("JK Store", Lang.t("App kholne ke liye phone ka lock kholo"));
        if (i == null) { unlocked(); return; } // phone ka lock hi hata diya gaya
        asking = true;
        startActivityForResult(i, 77);
    }

    @Override protected void onActivityResult(int request, int result, android.content.Intent data) {
        super.onActivityResult(request, result, data);
        if (request == InstallReceiver.ASK) { InstallReceiver.refused(this); return; }
        if (request == 79) {
            asking = false;
            Runnable r = then;
            then = null;
            if (result == RESULT_OK && r != null) r.run();
            return;
        }
        if (request != 77) return;
        asking = false;
        if (result == RESULT_OK) unlocked();
    }

    private Runnable then;

    /** Fingerprint ya phone ka PIN; sahi hone par hi aage. */
    void askPhone(Runnable ok) {
        Intent i = getSystemService(android.app.KeyguardManager.class).createConfirmDeviceCredentialIntent("JK Store", Lang.t("Aage badhne ke liye pehchaan do"));
        if (i == null) { ok.run(); return; }
        then = ok;
        asking = true;
        startActivityForResult(i, 79);
    }

    /** Install se pehle: bachchon ka PIN, phir (on ho to) fingerprint. */
    void gate(Runnable ok) {
        Kids.ask(this, () -> { if (prefs().getBoolean("finger", false)) askPhone(ok); else ok.run(); });
    }

    static final int[] FACES = {0xFFC8321A, 0xFF1F6F5C, 0xFF2F5DA8, 0xFF8A4B14, 0xFF7A2E6B, 0xFF3D4A57};

    SharedPreferences prefs() { return getSharedPreferences("jk", MODE_PRIVATE); }
    String myName() { return prefs().getString("name", ""); }

    /** Settings me chuna hua theme: 0 phone jaisa, 1 light, 2 dark. */
    @Override protected void attachBaseContext(Context c) {
        super.attachBaseContext(c);
        SharedPreferences p = c.getSharedPreferences("jk", MODE_PRIVATE);
        Lang.load(c);
        Compat.calm = p.getBoolean("calm", false);
        font(p.getInt("font", 0));
        boolean easy = p.getBoolean("easy", false);
        int t = p.getInt("theme", 0), z = Math.max(0, Math.min(SettingsActivity.SIZES.length - 1, p.getInt("size", 1)));
        if (easy) z = SettingsActivity.SIZES.length - 1;
        if (t == 0 && z == 1) return;
        Configuration n = new Configuration();
        n.fontScale = z == 1 ? 0 : c.getResources().getConfiguration().fontScale * SettingsActivity.SIZES[z];
        if (t > 0) n.uiMode = t >= 2 ? Configuration.UI_MODE_NIGHT_YES : Configuration.UI_MODE_NIGHT_NO;
        applyOverrideConfiguration(n);
    }

    static GradientDrawable circle(int color) {
        GradientDrawable g = new GradientDrawable();
        g.setShape(GradientDrawable.OVAL);
        g.setColor(color);
        return g;
    }

    /** Naam ka pehla akshar; naam na ho to insaan ka nishan. */
    View avatar(int size) {
        View v;
        if (myName().isEmpty()) {
            ImageView i = new ImageView(this);
            i.setImageResource(R.drawable.ic_person);
            i.setPadding(dp(size / 4f), dp(size / 4f), dp(size / 4f), dp(size / 4f));
            v = i;
        } else {
            TextView t = text(myName().substring(0, myName().offsetByCodePoints(0, 1)).toUpperCase(), 14, R.color.on_brand, true);
            t.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, size * .44f);
            t.setGravity(Gravity.CENTER);
            v = t;
        }
        v.setBackground(circle(FACES[Math.min(FACES.length - 1, prefs().getInt("face", 0))]));
        return v;
    }

    void clearButtons() { buttons.clear(); rows.clear(); }

    View actionButton(App a, boolean wide) {
        ActionButton b = new ActionButton(this, a, wide);
        buttons.add(b::refresh);
        return b;
    }

    /** Bahar se lagi app ko JK Store ke haath se lagane wala button; naya ho to aam Install. */
    View verifyButton(App a) {
        ActionButton b = new ActionButton(this, a, true, true);
        buttons.add(b::refresh);
        return b;
    }

    /** List ke liye kitni chaudai (dp). */
    int roomDp() { return getResources().getConfiguration().screenWidthDp; }

    /** Phone par 1 line, chaudi screen / tablet par 2 ya 3 saath-saath. */
    void grid(List<App> apps, Function<App, String> sub) {
        int cols = Math.max(1, Math.min(3, roomDp() / 340));
        for (int i = 0; i < apps.size(); i += cols) {
            LinearLayout line = row();
            for (int k = i; k < i + cols; k++)
                line.addView(k < apps.size() ? appRow(apps.get(k), sub.apply(apps.get(k))) : new View(this),
                        new LinearLayout.LayoutParams(0, WRAP, 1));
            sheet().addView(line);
        }
    }

    View appRow(App a, String sub) {
        LinearLayout r = row();
        r.setPadding(dp(20), dp(10), dp(20), dp(10));
        r.setBackground(box(R.color.bg, 0));
        View ic = icon(a, 56);
        r.addView(ic, dp(56), dp(56));
        LinearLayout m = column();
        m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
        m.addView(oneLine(text(sub, 13, R.color.muted, false)));
        m.addView(oneLine(text((a.ratings > 0 ? App.stars(a.rating) + "  ·  " : "") + a.sizeText(), 13, R.color.muted, false)));
        r.addView(m, lp(0, WRAP, 1, 14, 0, 12, 0));
        View action = actionButton(a, false);
        if (firstButton == null) firstButton = action;
        r.addView(action);
        r.setOnClickListener(v -> openDetail(a, r, ic));
        hold(r, a, ic);
        rows.put(a.pkg, r);
        return r;
    }

    int rowTone = -1; // 0 se upar: lineon par is rang ke nishan

    void setting(String title, String sub, View right, View.OnClickListener tap) {
        LinearLayout r = row();
        r.setPadding(dp(rowTone < 0 ? 18 : 14), dp(12), dp(rowTone < 0 ? 18 : 16), dp(12));
        r.setMinimumHeight(dp(rowTone < 0 ? 64 : 70));
        r.setBackground(box(R.color.surface, 22));
        if (rowTone >= 0) r.addView(Skin.badge(this, Skin.icon(title), getColor(TINT[rowTone]), getColor(INK[rowTone]), 42), lp(dp(42), dp(42), 0, 0, 0, 14, 0));
        LinearLayout m = column();
        m.addView(text(title, 16, R.color.ink, true));
        if (sub != null) m.addView(text(sub, 13, R.color.muted, false));
        r.addView(m, lp(0, WRAP, 1, 0, 0, 12, 0));
        r.addView(right);
        if (right instanceof Switch) {
            right.setContentDescription(Lang.t(title));
            r.setOnClickListener(v -> ((Switch) right).toggle());
        } else r.setOnClickListener(tap);
        sheet().addView(r);
    }

    void heading(String s) {
        TextView t = text(s, 18, R.color.ink, true);
        sheet().addView(t, lp(MATCH, WRAP, 0, 20, 20, 20, 12));
    }

    /** heading, setting aur grid isi me jaate hain. */
    abstract LinearLayout sheet();
    View firstButton;

    // ---------------------------------------------------------------- ek page se doosra

    private MorphFrame frame;

    /** Page ko morph frame me rakho; b == null matlab abhi-abhi khula. */
    void setMorph(View root, Bundle b) {
        frame = new MorphFrame(this, root, getIntent());
        setContentView(frame);
        if (b == null && Compat.animationsOn()) frame.enter();
    }

    void morphIcon(View v) { if (frame != null) frame.icon(v); }

    /** from = jo card dabaya, icon = uske andar ka icon jo saath udega (ya null). */
    void go(Intent i, View from, View icon, int corner, int tone, float round) {
        if (from != null) {
            i.putExtra("from", spot(from)).putExtra("wide", getResources().getDisplayMetrics().widthPixels)
                    .putExtra("corner", (float) corner).putExtra("tone", tone).putExtra("round", round);
            if (icon != null) i.putExtra("icon", spot(icon));
        }
        startActivity(i);
        overridePendingTransition(0, 0);
    }

    private static int[] spot(View v) {
        int[] p = new int[2];
        v.getLocationOnScreen(p);
        return new int[] {p[0], p[1], p[0] + v.getWidth(), p[1] + v.getHeight()};
    }

    void openDetail(App a, View from, View icon) {
        Diary.note("OPEN", a.pkg);
        go(new Intent(this, DetailActivity.class).putExtra("pkg", a.pkg), from, icon, 0, col(R.color.bg), .2f);
    }

    @Override public void onBackPressed() {
        if (cover != null) cover.close(); else super.onBackPressed();
    }

    /** Halka sa vibration; Settings se band ho sakta hai. */
    void buzz(View v) {
        if (Patch.on(this, "buzz", true)) v.performHapticFeedback(android.view.HapticFeedbackConstants.VIRTUAL_KEY);
    }

    /** Install ya update poora: button ki jagah se khushi. */
    void cheer(View from) {
        if (!Compat.animationsOn()) return;
        from.post(() -> {
            if (isDestroyed() || !from.isShown()) return;
            int[] p = new int[2];
            from.getLocationInWindow(p);
            buzz(from);
            ((ViewGroup) getWindow().getDecorView()).addView(new Lively.Party(this, p[0] + from.getWidth() / 2f, p[1] + from.getHeight() / 2f), MATCH, MATCH);
        });
    }

    // ---------------------------------------------------------------- app ka menu, share aur jaanch

    void hold(View v, App a, View from) {
        v.setOnLongClickListener(x -> { quick(a, from); return true; });
    }

    /** App dabaye rakho: Install, Share, Save. */
    private void quick(App a, View from) {
        if (cover != null) return;
        boolean have = a.installed(this) >= 0, update = a.hasUpdate(this), keep = Shelf.saved(this, a.pkg);
        Cover.menu(this, from, c -> {
            LinearLayout top = row();
            top.setPadding(dp(16), dp(16), dp(16), dp(12));
            top.addView(icon(a, 48), dp(48), dp(48));
            LinearLayout m = column();
            m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
            m.addView(oneLine(text(Lang.t(a.category) + "  ·  " + a.sizeText(), 13, R.color.muted, false)));
            top.addView(m, lp(0, WRAP, 1, 12, 0, 0, 0));
            c.panel.addView(top);
            if (a.supported()) option(c, R.drawable.ic_update, have && !update ? "Open" : update ? "Update" : "Install", () -> {
                if (have && !update) Installer.open(this, a); else tapInstall(a);
            });
            option(c, R.drawable.ic_share, "Share", () -> share(a));
            option(c, R.drawable.ic_heart, keep ? "Save se hatao" : "Save karo", () -> save(a));
            option(c, R.drawable.ic_list, "List me daalo", () -> Lists.pick(this, a));
            if (!Kids.on(this)) option(c, R.drawable.ic_hide, "Ye app chhupao", () -> hide(a));
            c.panel.addView(new View(this), MATCH, dp(8));
        });
    }

    private void option(Cover c, int icon, String name, Runnable go) {
        TextView t = text(name, 16, R.color.ink, false);
        t.setGravity(Gravity.CENTER_VERTICAL);
        t.setMinHeight(dp(52));
        t.setPadding(dp(22), 0, dp(16), 0);
        t.setCompoundDrawablesRelativeWithIntrinsicBounds(icon, 0, 0, 0);
        t.setCompoundDrawablePadding(dp(18));
        t.setCompoundDrawableTintList(ColorStateList.valueOf(col(R.color.accent)));
        t.setBackground(box(R.color.bg, 0));
        t.setOnClickListener(v -> { buzz(v); c.close(); go.run(); });
        c.panel.addView(t, MATCH, WRAP);
    }

    /** "12 MB → 14 MB (+2 MB)", aur chhota update ho to asli download. */
    String change(App a) {
        long was = Shelf.bytes(this, a.pkg), by = a.size - was;
        App.Delta d = a.delta(this);
        if (d != null) return Lang.f("Sirf %s download", Shelf.size(d.size));
        if (was == 0 || a.size == 0 || Math.abs(by) < 1024) return a.sizeText();
        return Shelf.size(was) + " → " + a.sizeText() + " (" + (by > 0 ? "+" : "−") + Shelf.size(Math.abs(by)) + ")";
    }

    /** Store me kahin na dikhe; Settings > Suraksha se wapas. */
    void hide(App a) {
        new android.app.AlertDialog.Builder(this).setTitle(a.name).setMessage(Lang.t("Ye app store me nahi dikhegi aur iske update bhi nahi aayenge. Settings > Suraksha > Chhupi hui apps se wapas la sakte ho."))
                .setNegativeButton(Lang.t("Cancel"), null).setPositiveButton(Lang.t("Chhupao"), (d, w) -> {
                    java.util.Set<String> s = new java.util.HashSet<>(prefs().getStringSet("hidden", java.util.Collections.emptySet()));
                    s.add(a.pkg);
                    prefs().edit().putStringSet("hidden", s).apply();
                    Catalog.again(this);
                    render();
                }).show();
    }

    void save(App a) {
        boolean on = Shelf.flip(this, a.pkg);
        Installer.toast(getApplicationContext(), Lang.t(on ? "Save ho gayi. My apps me milegi." : "Save se hat gayi"));
        saveChanged();
    }

    void saveChanged() {}

    void share(App a) {
        if (cover != null) return;
        String link = Catalog.link(a);
        Cover.sheet(this, c -> {
            TextView t = text(a.name, 21, R.color.ink, true), s = text("Dost ko ye QR scan karne do", 14, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            s.setGravity(Gravity.CENTER);
            c.panel.addView(t, lp(MATCH, WRAP, 0, 24, 4, 24, 2));
            c.panel.addView(s, lp(MATCH, WRAP, 0, 24, 0, 24, 16));
            View q = new Lively.Code(this, link);
            round(q, 20);
            c.panel.addView(q, lp(dp(232), dp(232), 0, 0, 0, 0, 16));
            ((LinearLayout.LayoutParams) q.getLayoutParams()).gravity = Gravity.CENTER_HORIZONTAL;
            if (Catalog.site.isEmpty()) {
                TextView n = text("Dost ke phone me JK Store hona chahiye.", 13, R.color.muted, false);
                n.setGravity(Gravity.CENTER);
                c.panel.addView(n, lp(MATCH, WRAP, 0, 24, 0, 24, 14));
            }
            TextView go = button("Link bhejo", true);
            go.setOnClickListener(v -> {
                buzz(v);
                c.close();
                Diary.note("SHARE", a.pkg);
                Ledger.points(this, 5);
                startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain")
                        .putExtra(Intent.EXTRA_TEXT, Lang.f("%s, JK Store par:", a.name) + " " + link), Lang.t("Share karo")));
            });
            c.panel.addView(go, lp(MATCH, WRAP, 0, 24, 0, 24, 0));
            TextView file = button("Bina internet bhejo", false); // Quick Share, Bluetooth: phone wali file hi
            file.setOnClickListener(v -> {
                buzz(v);
                c.close();
                startActivity(new Intent(this, SendActivity.class).putExtra("pkg", a.pkg));
            });
            c.panel.addView(file, lp(MATCH, WRAP, 0, 24, 10, 24, 0));
        });
    }

    /** "JK Verified" ka matlab, aur phone me lagi file ki asli jaanch. */
    void verified(App a) {
        if (cover != null) return;
        Cover.sheet(this, c -> {
            View s = new Lively.Seal(this);
            c.panel.addView(s, lp(dp(72), dp(72), 0, 0, 4, 0, 12));
            ((LinearLayout.LayoutParams) s.getLayoutParams()).gravity = Gravity.CENTER_HORIZONTAL;
            TextView t = text("JK Verified", 21, R.color.ink, true), w = text("Install se pehle har file ka fingerprint JK Store ki list se milaya jaata hai. Zara bhi badli ho to install nahi hoti.", 15, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            w.setGravity(Gravity.CENTER);
            c.panel.addView(t, lp(MATCH, WRAP, 0, 24, 0, 24, 6));
            c.panel.addView(w, lp(MATCH, WRAP, 0, 28, 0, 28, 14));
            TextView now = text(a.installed(this) < 0 ? "Abhi phone me nahi hai" : "Phone wali file jaanch raha hoon…", 15, R.color.ink, true);
            now.setGravity(Gravity.CENTER);
            now.setPadding(dp(16), dp(14), dp(16), dp(14));
            now.setBackground(box(R.color.surface, 16));
            c.panel.addView(now, lp(MATCH, WRAP, 0, 24, 0, 24, 10));
            TextView id = text("SHA-256  " + a.sha256.replaceAll("(.{16})(?=.)", "$1 "), 12, R.color.muted, false);
            id.setGravity(Gravity.CENTER);
            id.setTypeface(Typeface.MONOSPACE);
            c.panel.addView(id, lp(MATCH, WRAP, 0, 24, 0, 24, 0));
            if (a.installed(this) >= 0) Installer.check(this, a, r -> now.setText(Lang.t(r == 1 ? "✓ Phone me lagi file asli hai" : r == 0 ? "Phone me purana version hai, pehle update karo" : "Phone wali file JK Store ki file se alag hai")));
        });
    }

    /** Bada card: "Aaj ki app" aur category ki top app. */
    View spotlight(App a, String label, int tone) {
        int tint = getColor(TINT[tone % TINT.length]), ink = getColor(INK[tone % INK.length]);
        FrameLayout f = new FrameLayout(this);
        GradientDrawable g = new GradientDrawable();
        g.setColor(tint);
        g.setCornerRadius(dp(28));
        f.setBackground(new RippleDrawable(ColorStateList.valueOf(0x22808080), g, g));
        LinearLayout r = row();
        r.setPadding(dp(20), dp(20), dp(20), dp(20));
        LinearLayout m = column();
        TextView l = text(label, 13, R.color.ink, true);
        l.setTextColor(ink);
        m.addView(l);
        TextView n = text(a.name, 24, R.color.ink, true);
        n.setMaxLines(2);
        n.setEllipsize(TextUtils.TruncateAt.END);
        m.addView(n, lp(MATCH, WRAP, 0, 0, 6, 0, 0));
        TextView s = text(a.summary.isEmpty() ? a.description : a.summary, 14, R.color.muted, false);
        s.setMaxLines(2);
        s.setEllipsize(TextUtils.TruncateAt.END);
        m.addView(s, lp(MATCH, WRAP, 0, 0, 4, 0, 14));
        View act = actionButton(a, false);
        if (firstButton == null) firstButton = act;
        m.addView(act, WRAP, WRAP);
        r.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
        View ic = icon(a, 108);
        r.addView(new Lively.Bob(this, ic), lp(dp(108), dp(108), 0, 16, 0, 0, 0));
        r.setClipChildren(false);
        f.addView(r, MATCH, WRAP);
        f.setOnClickListener(v -> go(new Intent(this, DetailActivity.class).putExtra("pkg", a.pkg), f, ic, 28, tint, .2f));
        hold(f, a, ic);
        return f;
    }

    static final int[] TINT = {R.color.accent_soft, R.color.soft_1, R.color.soft_2, R.color.soft_3, R.color.soft_4, R.color.soft_5};
    static final int[] INK = {R.color.accent, R.color.accent_1, R.color.accent_2, R.color.accent_3, R.color.accent_4, R.color.accent_5};

    void info(String page, View from) {
        go(new Intent(this, InfoActivity.class).putExtra("page", page), from, null, 18, col(R.color.surface), 0);
    }

    @Override public void finish() {
        if (frame != null && Compat.animationsOn() && !isFinishing() && hasWindowFocus()) {
            frame.leave(this::close);
        } else if (frame == null || !frame.leaving()) close();
    }

    private void close() {
        super.finish();
        overridePendingTransition(0, 0);
    }

    /** Rang wale gole me safed nishan. */
    View bubble(int icon, int tone, int size) {
        ImageView i = new ImageView(this);
        i.setImageResource(icon);
        i.setPadding(dp(size * .25f), dp(size * .25f), dp(size * .25f), dp(size * .25f));
        i.setBackground(circle(getColor(BRANDS[tone % BRANDS.length])));
        return i;
    }

    TextView button(String s, boolean solid) {
        TextView t = text(s, 15, solid ? R.color.on_accent : R.color.accent, true);
        t.setGravity(Gravity.CENTER);
        t.setPadding(dp(16), 0, dp(16), 0);
        t.setBackground(box(solid ? R.color.accent : R.color.accent_soft, 14));
        t.setMinHeight(dp(48));
        return t;
    }

    boolean savingData() {
        return prefs().getBoolean("wifi_only", false)
                && getSystemService(android.net.ConnectivityManager.class).isActiveNetworkMetered();
    }

    void askData(Runnable go) {
        new android.app.AlertDialog.Builder(this).setMessage(Lang.t("Tum abhi mobile data par ho. Phir bhi download karein?"))
                .setNegativeButton(Lang.t("Cancel"), null).setPositiveButton(Lang.t("Download karo"), (d, w) -> go.run()).show();
    }

    /** Chalte download ka menu: roko, aage badhao, hatao. */
    void loadMenu(App a, View from) {
        if (cover != null) return;
        boolean held = Installer.state(a.pkg) == Installer.PAUSED;
        Cover.menu(this, from, c -> {
            c.panel.addView(oneLine(text(a.name, 16, R.color.ink, true)), lp(MATCH, WRAP, 0, 22, 18, 16, 8));
            option(c, R.drawable.ic_update, held ? "Aage badhao" : "Roko", () -> { if (held) Installer.start(this, a); else Installer.pause(a); });
            option(c, R.drawable.ic_close, "Download hatao", () -> Installer.cancel(this, a));
            if (!(this instanceof DownloadsActivity)) option(c, R.drawable.ic_log, "Saare download", () -> downloads(null));
            c.panel.addView(new View(this), MATCH, dp(8));
        });
    }

    void downloads(View from) { go(new Intent(this, DownloadsActivity.class), from, null, 18, col(R.color.surface), 0); }

    /** "3.1 MB / 8 MB · 1.2 MB/s · 4 second baaki", khud badalta hua; download na ho to gayab. */
    TextView progressLine(App a) {
        TextView t = text("", 13, R.color.muted, false);
        Runnable r = () -> {
            int s = Installer.state(a.pkg);
            Installer.Job j = Installer.job(a.pkg);
            t.setVisibility(s == Installer.IDLE || s == Installer.INSTALLING || j == null ? View.GONE : View.VISIBLE);
            if (j == null) return;
            String size = Shelf.size(j.done) + " / " + Shelf.size(j.total);
            if (s == Installer.PAUSED) t.setText(size + "  ·  " + Lang.t("Ruka hua"));
            else if (s == Installer.WAITING) t.setText(size + "  ·  " + Lang.t("Line me hai"));
            else {
                long left = j.speed <= 0 ? -1 : Math.max(0, j.total - j.done) / j.speed;
                t.setText(j.speed <= 0 ? size : size + "  ·  " + Shelf.size(j.speed) + "/s  ·  " + (left < 60 ? Lang.f("%d second baaki", left + 1) : Lang.f("%d minute baaki", left / 60 + 1)));
            }
        };
        r.run();
        live(r);
        return t;
    }

    /** Download ki haalat badalne par chalega. */
    void live(Runnable r) { buttons.add(r); }

    void tapInstall(App a) { gate(() -> tapInstall2(a)); }

    private void tapInstall2(App a) {
        if (savingData() && !Installer.ready(this, a) && Origin.here(this, a) == null) askData(() -> beginInstall(a)); else beginInstall(a);
    }

    private void beginInstall(App a) {
        if (Compat.canInstall(this)) { Installer.start(this, a); return; }
        waiting = a;
        Installer.toast(getApplicationContext(), Lang.t("Ek baar JK Store ko 'Allow' karo, phir wapas aao."));
        startActivity(Compat.allowInstallScreen(this));
    }

    int dp(float v) { return Math.round(v * getResources().getDisplayMetrics().density); }

    TextView text(String s, int sp, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(Lang.t(s));
        t.setTextSize(sp);
        t.setTextColor(col(color));
        t.setTypeface(bold ? BOLD : PLAIN);
        return t;
    }

    TextView oneLine(TextView t) {
        t.setSingleLine(true);
        t.setEllipsize(TextUtils.TruncateAt.END);
        return t;
    }

    RippleDrawable box(int color, int radius) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(col(color));
        g.setCornerRadius(dp(radius));
        return new RippleDrawable(ColorStateList.valueOf(0x22808080), g, g);
    }

    LinearLayout column() {
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL);
        return l;
    }

    LinearLayout row() {
        LinearLayout l = new LinearLayout(this);
        l.setGravity(Gravity.CENTER_VERTICAL);
        return l;
    }

    LinearLayout.LayoutParams lp(int w, int h, float weight, int l, int t, int r, int b) {
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(w, h, weight);
        p.setMargins(dp(l), dp(t), dp(r), dp(b));
        return p;
    }

    void round(View v, int radius) {
        int r = dp(radius);
        v.setOutlineProvider(new ViewOutlineProvider() {
            @Override public void getOutline(View x, Outline o) { o.setRoundRect(0, 0, x.getWidth(), x.getHeight(), r); }
        });
        v.setClipToOutline(true);
    }

    /** App icon; icon na mile to naam ka pehla akshar. */
    View icon(App a, int size) {
        FrameLayout f = new FrameLayout(this);
        TextView letter = text(a.name.isEmpty() ? "?" : a.name.substring(0, 1).toUpperCase(), size / 2, R.color.accent, true);
        letter.setGravity(Gravity.CENTER);
        letter.setBackgroundColor(col(R.color.accent_soft));
        f.addView(letter, MATCH, MATCH);
        ImageView img = new ImageView(this);
        img.setScaleType(ImageView.ScaleType.CENTER_CROP);
        f.addView(img, MATCH, MATCH);
        Images.into(img, a.icon, dp(size), () -> letter.setVisibility(View.GONE));
        round(f, size / 5);
        f.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);
        return f;
    }
}
