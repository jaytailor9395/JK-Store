package com.jk.store;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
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
    static final Typeface BOLD = Typeface.create("sans-serif-medium", Typeface.NORMAL);

    private final List<Runnable> buttons = new ArrayList<>();
    private final Runnable onState = () -> {
        for (Runnable r : new ArrayList<>(buttons)) r.run();
        stateChanged();
    };

    void stateChanged() {}
    private App waiting; // "Allow" screen se wapas aane par yahi install hogi

    private static int visible;
    static boolean visible() { return visible > 0; }

    @Override protected void onStart() {
        super.onStart();
        if (visible == 0 && leftAt > 0 && android.os.SystemClock.elapsedRealtime() - leftAt > 60000) open = false; // 1 minute bahar rahe
        visible++;
        Installer.listen(onState);
        guard();
    }
    @Override protected void onStop() { super.onStop(); if (--visible == 0) leftAt = android.os.SystemClock.elapsedRealtime(); Installer.unlisten(onState); }

    @Override protected void onResume() {
        super.onResume();
        if (Catalog.apps.isEmpty()) Catalog.loadSaved(this);
        App a = waiting;
        waiting = null;
        if (a != null && Compat.canInstall(this)) Installer.start(this, a);
        render();
    }

    abstract void render();

    /** Screen ke kinaron par system ki jagah: left, top, right, bottom. */
    int[] edge = new int[4];

    /** Poori screen istemal karo; onEdge apni views ko bars aur notch se bachata hai. */
    void edgeToEdge(View root, Runnable onEdge) {
        Compat.noNavScrim(getWindow());
        bars(false, false);
        root.setOnApplyWindowInsetsListener((v, i) -> {
            edge = Compat.insets(i);
            onEdge.run();
            return i;
        });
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

    private static final int[] ACCENTS = {R.color.accent, R.color.accent_1, R.color.accent_2, R.color.accent_3, R.color.accent_4, R.color.accent_5};
    private static final int[] SOFTS = {R.color.accent_soft, R.color.soft_1, R.color.soft_2, R.color.soft_3, R.color.soft_4, R.color.soft_5};
    private static final int[] ONS = {R.color.on_accent, R.color.on_1, R.color.on_2, R.color.on_3, R.color.on_4, R.color.on_5};
    static final int[] BRANDS = {R.color.brand, R.color.brand_1, R.color.brand_2, R.color.brand_3, R.color.brand_4, R.color.brand_5};
    private static final int[] STYLES = {0, R.style.Accent1, R.style.Accent2, R.style.Accent3, R.style.Accent4, R.style.Accent5};
    private int look;

    /** Rang, Settings me chune hue "App ka rang" ke hisaab se. */
    int col(int id) {
        if (id == R.color.accent) id = ACCENTS[look];
        else if (id == R.color.accent_soft) id = SOFTS[look];
        else if (id == R.color.on_accent) id = ONS[look];
        else if (id == R.color.brand) id = BRANDS[look];
        return getColor(id);
    }

    void tint(android.widget.Switch s) {
        int[][] st = {{android.R.attr.state_checked}, {}};
        s.setThumbTintList(new ColorStateList(st, new int[] {col(R.color.accent), col(R.color.muted)}));
        s.setTrackTintList(new ColorStateList(st, new int[] {col(R.color.accent), col(R.color.muted)}));
    }

    @Override protected void onCreate(android.os.Bundle b) {
        look = Math.max(0, Math.min(STYLES.length - 1, prefs().getInt("color", 0)));
        if (look > 0) getTheme().applyStyle(STYLES[look], true);
        super.onCreate(b);
        Diary.start(this);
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
        if (request != 77) return;
        asking = false;
        if (result == RESULT_OK) unlocked();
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
        int t = p.getInt("theme", 0), z = Math.max(0, Math.min(SettingsActivity.SIZES.length - 1, p.getInt("size", 1)));
        if (t == 0 && z == 1) return;
        Configuration n = new Configuration();
        n.fontScale = z == 1 ? 0 : c.getResources().getConfiguration().fontScale * SettingsActivity.SIZES[z];
        if (t > 0) n.uiMode = t == 2 ? Configuration.UI_MODE_NIGHT_YES : Configuration.UI_MODE_NIGHT_NO;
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

    void clearButtons() { buttons.clear(); }

    View actionButton(App a, boolean wide) {
        ActionButton b = new ActionButton(this, a, wide);
        buttons.add(b::refresh);
        return b;
    }

    /** Phone par 1 line, chaudi screen / tablet par 2 ya 3 saath-saath. */
    void grid(List<App> apps, Function<App, String> sub) {
        int cols = Math.max(1, Math.min(3, getResources().getConfiguration().screenWidthDp / 340));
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
        return r;
    }

    void setting(String title, String sub, View right, View.OnClickListener tap) {
        LinearLayout r = row();
        r.setPadding(dp(18), dp(12), dp(18), dp(12));
        r.setMinimumHeight(dp(64));
        r.setBackground(box(R.color.surface, 18));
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

    void tapInstall(App a) {
        if (savingData()) askData(() -> beginInstall(a)); else beginInstall(a);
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
        if (bold) t.setTypeface(BOLD);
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
