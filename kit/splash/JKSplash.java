package com.jk.yourapp; // apna package

import android.animation.TimeAnimator;
import android.animation.ValueAnimator;
import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.graphics.*;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.view.*;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;
import android.widget.TextView;

/**
 * JK apps ka splash: sab apps me ek jaisa neeche ka hissa, aur beech me har app ka APNA drishya.
 * Apna drishya sirf Scene me likho. Baaki yahan kuch badalna nahi padta.
 *
 * Kram: app ka icon tile se khulta hai -> Scene -> pehli baar Continue, warna 2 second -> tile home ke logo tak jaati hai.
 */
public final class JKSplash extends FrameLayout {
    /** >>> HAR APP KA APNA DRISHYA YAHAN SE AATA HAI <<< */
    public interface Scene {
        /** t = second (0 se), box = khaali jagah: title ke neeche, neeche wale hisse ke upar. in = 0..1 aana-jaana. */
        void draw(Canvas c, RectF box, float t, float in, boolean dark);
    }
    public interface Links { void open(boolean privacy); } // apna offline page kholo

    public int light = 0xFFFBE6E0, dark = 0xFF1F1411, ink = 0xFF26324A, inkDark = 0xFFFFFFFF; // app ke apne rang
    public int termsVersion = 1; // terms badlo to 1 badhao: sabse ek baar phir poocha jayega
    public static final int LENGTH = 2000;

    private static final int GO = 800, DEEP = 0xFF5A1A0C, AMBER = 0xFFF5A524, BLUE = 0xFF2F8DF5;
    private final PathInterpolator move = new PathInterpolator(.5f, 0, .1f, 1), out = new PathInterpolator(.15f, .8f, .2f, 1);
    private final Activity a;
    private final Scene scene;
    private final Runnable end;
    private final Drawable icon;
    private final String name;
    private final Bitmap store;
    private final float d, sp;
    private final TextView terms, privacy, agree, go;
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG), word = new Paint(Paint.ANTI_ALIAS_FLAG), deep = new Paint();
    private final Path path = new Path();
    private final RectF box = new RectF();
    private final TimeAnimator clock = new TimeAnimator();
    private final boolean night, still;
    private boolean ask, paused, done;
    private float t, gone = -1;
    private int top, low;
    private View target;

    /** target = home ke header ka logo (na ho to null: splash naram ho kar hat jaata hai). end = splash hat gaya. */
    public static JKSplash show(Activity a, View target, Scene scene, Links links, Runnable end) {
        JKSplash s = new JKSplash(a, target, scene, links, end);
        ((ViewGroup) a.getWindow().getDecorView()).addView(s, -1, -1);
        s.begin();
        return s;
    }

    private JKSplash(Activity a, View target, Scene scene, Links links, Runnable end) {
        super(a);
        this.a = a;
        this.target = target;
        this.scene = scene;
        this.end = end;
        d = getResources().getDisplayMetrics().density;
        sp = Math.min(getResources().getDisplayMetrics().scaledDensity, 1.2f * d);
        night = (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES;
        still = Build.VERSION.SDK_INT >= 26 && !ValueAnimator.areAnimatorsEnabled();
        icon = a.getPackageManager().getApplicationIcon(a.getApplicationInfo());
        name = a.getApplicationInfo().loadLabel(a.getPackageManager()).toString();
        store = BitmapFactory.decodeResource(getResources(), R.drawable.jk_store_logo);
        setWillNotDraw(false);
        setClickable(true);
        terms = text("Terms & Conditions", 13);
        privacy = text("Privacy Policy", 13);
        for (TextView v : new TextView[] {terms, privacy}) {
            v.setMinHeight((int) (44 * d));
            v.setGravity(Gravity.CENTER);
            v.setPadding((int) (10 * d), 0, (int) (10 * d), 0);
            v.setOnClickListener(x -> { if (gone < 0 && !paused && v.getAlpha() > .5f) { paused = true; links.open(v == privacy); } });
        }
        agree = text("By continuing, you agree to the Terms & Conditions and Privacy Policy", 14);
        agree.setGravity(Gravity.CENTER);
        go = text("Continue", 17);
        go.setTypeface(Typeface.DEFAULT_BOLD);
        go.setTextColor(0xFF26324A);
        go.setGravity(Gravity.CENTER);
        go.setMinHeight((int) (52 * d));
        GradientDrawable g = new GradientDrawable();
        g.setColor(AMBER);
        g.setCornerRadius(16 * d);
        go.setBackground(g);
        go.setOnClickListener(v -> {
            if (!ask || go.getAlpha() < .5f) return;
            ask = false;
            saved().edit().putInt("jk_terms", termsVersion).apply();
            leave();
        });
        setOnClickListener(v -> { if (ask) t = Math.max(t, LENGTH - 500); else leave(); }); // tap = skip
        setOnApplyWindowInsetsListener((v, i) -> { top = i.getSystemWindowInsetTop(); low = i.getSystemWindowInsetBottom(); return i; });
        clock.setTimeListener((x, all, dt) -> tick(Math.min(dt, 48)));
        word.setTextAlign(Paint.Align.CENTER);
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
    }

    private SharedPreferences saved() { return a.getSharedPreferences("jk_splash", Context.MODE_PRIVATE); }

    private void begin() {
        ask = saved().getInt("jk_terms", 0) < termsVersion;
        if (!ask) { agree.setVisibility(GONE); go.setVisibility(GONE); }
        requestApplyInsets();
        if (target != null) target.setAlpha(0);
        if (still) { t = LENGTH; if (!ask) postDelayed(this::leave, 1200); } else clock.start();
    }

    /** Terms/Privacy se wapas: Activity ke onResume me bulao. */
    public void resume() { if (paused) { paused = false; if (still && !ask) postDelayed(this::leave, 800); } }

    private TextView text(String s, float size) {
        TextView v = new TextView(a);
        v.setText(s);
        v.setTextSize(android.util.TypedValue.COMPLEX_UNIT_PX, size * sp);
        v.setTextColor(0xFFFFFFFF);
        addView(v, new LayoutParams(-2, -2));
        return v;
    }

    private void tick(long dt) {
        if (paused || done) return;
        t += dt;
        if (gone >= 0) gone += dt; else if (t >= LENGTH && !ask) leave();
        invalidate();
        if (gone >= GO) finish();
    }

    private void leave() { if (gone < 0 && !done && !paused) { gone = 0; if (still) finish(); } }

    private void finish() {
        if (done) return;
        done = true;
        clock.end();
        if (target != null) target.setAlpha(1);
        ViewParent up = getParent();
        post(() -> { if (up != null) ((ViewGroup) up).removeView(this); end.run(); });
    }

    @Override protected void onDetachedFromWindow() { clock.end(); super.onDetachedFromWindow(); }

    private float part(float v, float from, float dur) { return Math.max(0, Math.min(1, (v - from) / dur)); }
    private static float mix(float a, float b, float q) { return a + (b - a) * q; }

    @Override protected void onMeasure(int ws, int hs) {
        int w = MeasureSpec.getSize(ws), h = MeasureSpec.getSize(hs);
        go.setMinWidth((int) Math.min(w - 48 * d, 420 * d));
        agree.setMaxWidth((int) Math.min(w - 40 * d, (w > h ? 640 : 330) * d));
        super.onMeasure(ws, hs);
    }

    private void put(View v, float x, float y, float alpha) { v.setTranslationX(x); v.setTranslationY(y); v.setAlpha(alpha); }

    @Override protected void dispatchDraw(Canvas c) {
        float w = getWidth(), h = getHeight(), cx = w / 2, open = out.getInterpolation(part(t, 20, 520)), bye = part(gone, 0, 240), m = move.getInterpolation(part(gone, 40, GO - 60));
        float in = open * (1 - bye), foot = out.getInterpolation(part(t, 120, 480)) * (1 - bye), show = ask || go.getVisibility() == VISIBLE ? out.getInterpolation(part(t, LENGTH - 500, 400)) * (1 - bye) : 0;
        float down = (1 - foot) * 30 * d, links = h - low - 32 * d, row = links - 33 * d, footTop = row - 47 * d;
        float asked = go.getVisibility() == VISIBLE ? go.getHeight() + agree.getHeight() + 26 * d : 0;
        float titleSize = Math.min(38 * d, Math.min(w / 8, h / 14)), titleY = Math.max(top + titleSize, h * .135f);

        float lx = cx, ly = h / 2, ls = 40 * d;
        if (target != null) {
            int[] me = new int[2], at = new int[2];
            getLocationInWindow(me);
            target.getLocationInWindow(at);
            ls = target.getWidth();
            lx = at[0] - me[0] + ls / 2;
            ly = at[1] - me[1] + ls / 2;
        }
        int keep = c.save();
        if (m > 0 && target != null) {
            float r = mix((float) Math.hypot(w, h), ls / 2, m), k = mix(r, ls * .24f, m), x = mix(cx, lx, m), y = mix(h / 2, ly, m);
            path.rewind();
            path.addRoundRect(x - r, y - r, x + r, y + r, k, k, Path.Direction.CW);
            c.clipPath(path);
        }
        int all = target == null ? (int) (255 * (1 - m)) : 255;
        c.saveLayerAlpha(0, 0, w, h, all);
        c.drawColor(night ? dark : light);

        box.set(0, titleY + titleSize * .8f, w, footTop - asked - 30 * d);
        if (scene != null && in > 0) { int n = c.save(); scene.draw(c, box, t / 1000, in, night); c.restoreToCount(n); }

        word.setTypeface(Typeface.create("sans-serif-black", Typeface.NORMAL));
        word.setTextSize(titleSize);
        while (word.measureText(name) > w * .88f) word.setTextSize(word.getTextSize() - d);
        word.setColor(night ? inkDark : ink);
        word.setAlpha((int) (255 * in));
        c.drawText(name, cx, titleY + titleSize * .35f + (1 - open) * 18 * d, word);

        if (foot > 0) { // sab JK apps me ek jaisa
            float edge = footTop - (asked + 0) * (asked > 0 ? show : 0);
            deep.setShader(new LinearGradient(0, edge - 60 * d, 0, edge + 4 * d, new int[] {DEEP & 0xFFFFFF, 0xE05A1A0C, DEEP}, new float[] {0, .72f, 1}, Shader.TileMode.CLAMP));
            deep.setAlpha((int) (255 * foot));
            c.save();
            c.translate(0, down);
            c.drawRect(0, edge - 60 * d, w, h + 60 * d, deep);
            word.setColor(0xFFFFFFFF);
            word.setTypeface(Typeface.DEFAULT);
            word.setTextSize(12 * sp);
            word.setAlpha((int) (210 * foot));
            c.drawText("from", cx, row - 27 * d + 4 * sp, word);
            word.setTypeface(Typeface.DEFAULT_BOLD);
            word.setTextSize(18 * sp);
            word.setAlpha((int) (255 * foot));
            float n = word.measureText("JK Store"), s = 24 * d, r = 8 * d, x = cx - (s + 15 * d + n + 2 * r) / 2;
            path.rewind();
            path.addRoundRect(x, row - s / 2, x + s, row + s / 2, s * .24f, s * .24f, Path.Direction.CW);
            c.save();
            c.clipPath(path);
            p.setAlpha((int) (255 * foot));
            c.drawBitmap(store, null, new RectF(x, row - s / 2, x + s, row + s / 2), p);
            c.restore();
            c.drawText("JK Store", x + s + 8 * d + n / 2, row + 6.3f * sp, word);
            verified(c, x + s + 15 * d + n + r, row, r, foot);
            c.restore();
        }

        float open0 = 160 * d, z = mix(mix(open0, open0 * .7f, open), ls, m), x = mix(cx, lx, m), y = mix(h / 2, ly, m), al = target == null || m == 0 ? 1 - part(t, 260, 260) : 1;
        if (m > 0 && target != null) al = Math.min(1, m * 4);
        if (al > 0) { // icon apni tile me: shuru me system splash jaisa, ant me home ka logo
            path.rewind();
            float k = mix(z / 2, z * .24f, m);
            path.addRoundRect(x - z / 2, y - z / 2, x + z / 2, y + z / 2, k, k, Path.Direction.CW);
            c.save();
            c.clipPath(path);
            icon.setAlpha((int) (255 * al));
            icon.setBounds((int) (x - z / 2), (int) (y - z / 2), (int) (x + z / 2), (int) (y + z / 2));
            icon.draw(c);
            icon.setAlpha(255);
            c.restore();
        }
        c.restoreToCount(keep);

        float gap = 6 * d, sum = terms.getWidth() + privacy.getWidth() + gap, tx = cx - sum / 2, ty = links - terms.getHeight() / 2f + down;
        put(terms, tx, ty, foot);
        put(privacy, tx + terms.getWidth() + gap, ty, foot);
        p.setColor(0xFFFFFFFF);
        p.setAlpha((int) (200 * foot));
        c.drawCircle(tx + terms.getWidth() + gap / 2, links + down, 2 * d, p);
        if (go.getVisibility() == VISIBLE) {
            float gy = footTop - go.getHeight() - 2 * d + (1 - show) * 24 * d;
            put(go, cx - go.getWidth() / 2f, gy, show);
            put(agree, cx - agree.getWidth() / 2f, gy - agree.getHeight() - 12 * d, show);
        }
        super.dispatchDraw(c);
    }

    private void verified(Canvas c, float x, float y, float r, float al) {
        path.rewind();
        for (int i = 0; i < 24; i++) {
            double g = i * Math.PI / 12;
            float q = r * (i % 2 == 0 ? 1.09f : .93f), px = x + q * (float) Math.cos(g), py = y + q * (float) Math.sin(g);
            if (i == 0) path.moveTo(px, py); else path.lineTo(px, py);
        }
        path.close();
        p.setColor(BLUE);
        p.setAlpha((int) (255 * al));
        c.drawPath(path, p);
        path.rewind();
        path.moveTo(x - r * .42f, y);
        path.lineTo(x - r * .1f, y + r * .33f);
        path.lineTo(x + r * .45f, y - r * .32f);
        line.setColor(0xFFFFFFFF);
        line.setAlpha((int) (255 * al));
        line.setStrokeWidth(r * .27f);
        c.drawPath(path, line);
    }
}
