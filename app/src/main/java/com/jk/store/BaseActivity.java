package com.jk.store;

import android.app.Activity;
import android.content.Context;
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
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/** Dono screens ke common views aur Install button ka logic. */
abstract class BaseActivity extends Activity {
    static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT, WRAP = ViewGroup.LayoutParams.WRAP_CONTENT;
    static final Typeface BOLD = Typeface.create("sans-serif-medium", Typeface.NORMAL);

    private final List<Runnable> buttons = new ArrayList<>();
    private final Runnable onState = () -> { for (Runnable r : buttons) r.run(); };
    private App waiting; // "Allow" screen se wapas aane par yahi install hogi

    private static int visible;
    static boolean visible() { return visible > 0; }

    @Override protected void onStart() { super.onStart(); visible++; Installer.listen(onState); }
    @Override protected void onStop() { super.onStop(); visible--; Installer.unlisten(onState); }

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

    static final int[] FACES = {0xFFC8321A, 0xFF1F6F5C, 0xFF2F5DA8, 0xFF8A4B14, 0xFF7A2E6B, 0xFF3D4A57};

    SharedPreferences prefs() { return getSharedPreferences("jk", MODE_PRIVATE); }
    String myName() { return prefs().getString("name", ""); }

    /** Settings me chuna hua theme: 0 phone jaisa, 1 light, 2 dark. */
    @Override protected void attachBaseContext(Context c) {
        super.attachBaseContext(c);
        int t = c.getSharedPreferences("jk", MODE_PRIVATE).getInt("theme", 0);
        if (t == 0) return;
        Configuration n = new Configuration();
        n.fontScale = 0; // baaki sab phone ka hi rahe
        n.uiMode = t == 2 ? Configuration.UI_MODE_NIGHT_YES : Configuration.UI_MODE_NIGHT_NO;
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

    TextView actionButton(App a, boolean wide) {
        TextView b = text("", 14, R.color.on_accent, true);
        b.setGravity(Gravity.CENTER);
        b.setMinWidth(dp(92));
        b.setMinHeight(dp(wide ? 48 : 40));
        b.setPadding(dp(16), 0, dp(16), 0);
        Runnable r = () -> bind(b, a, wide);
        r.run();
        buttons.add(r);
        return b;
    }

    private void bind(TextView b, App a, boolean wide) {
        int s = Installer.state(a.pkg);
        long have = a.installed(this);
        boolean solid = false;
        b.setEnabled(true);
        if (s == Installer.INSTALLING) {
            b.setText("Installing…");
            b.setEnabled(false);
        } else if (s >= 0) {
            b.setText(wide ? "Cancel · " + s + "%" : s + "%");
            b.setContentDescription("Download " + s + " percent, tap to cancel");
            b.setOnClickListener(v -> Installer.cancel(a));
        } else if (have >= a.versionCode) {
            b.setText("Open");
            b.setOnClickListener(v -> Installer.open(this, a));
        } else if (!a.supported()) {
            b.setText("Not supported");
            b.setEnabled(false);
        } else {
            solid = true;
            b.setText(have >= 0 ? "Update" : "Install");
            b.setOnClickListener(v -> tapInstall(a));
        }
        if (s < 0 || s == Installer.INSTALLING) b.setContentDescription(null);
        b.setTextColor(getColor(!b.isEnabled() ? R.color.muted : solid ? R.color.on_accent : R.color.accent));
        b.setBackground(box(!b.isEnabled() ? R.color.surface : solid ? R.color.accent : R.color.accent_soft, 10));
    }

    void tapInstall(App a) {
        if (Compat.canInstall(this)) { Installer.start(this, a); return; }
        waiting = a;
        Installer.toast(getApplicationContext(), "Ek baar JK Store ko 'Allow' karo, phir wapas aao.");
        startActivity(Compat.allowInstallScreen(this));
    }

    int dp(float v) { return Math.round(v * getResources().getDisplayMetrics().density); }

    TextView text(String s, int sp, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(sp);
        t.setTextColor(getColor(color));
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
        g.setColor(getColor(color));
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
        letter.setBackgroundColor(getColor(R.color.accent_soft));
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
