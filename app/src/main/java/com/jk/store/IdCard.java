package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Outline;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Shader;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.view.ViewOutlineProvider;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** User ka JK card: uske rang me, kone me bag, level ka ghera, aur phone jhukane par ghoomti chamak. Settings, Profile aur share teeno me yahi. */
@SuppressLint("ViewConstructor")
final class IdCard extends LinearLayout {
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), shine = new Paint(), dark = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path edge = new Path();
    private final Matrix move = new Matrix();
    private final int tone;
    private final float d;
    private final boolean still; // photo banate waqt: na chamak chale, na phone ka jhukaav
    private LinearGradient glow;
    private float lean;
    final View face;

    /** full: Profile aur share wala bada card; warna Settings wala, neeche teen ginti ke saath. */
    IdCard(BaseActivity a, boolean full, boolean still) {
        super(a);
        this.still = still;
        d = getResources().getDisplayMetrics().density;
        tone = BaseActivity.FACES[Math.max(0, Math.min(BaseActivity.FACES.length - 1, a.prefs().getInt("face", 0)))];
        setOrientation(VERTICAL);
        setPadding(a.dp(20), a.dp(18), a.dp(20), a.dp(18));
        setWillNotDraw(false);
        if (!still) {
            setClipToOutline(true);
            setElevation(a.dp(full ? 8 : 3));
            setOutlineProvider(new ViewOutlineProvider() {
                @Override public void getOutline(View v, Outline o) { o.setRoundRect(0, 0, v.getWidth(), v.getHeight(), 28 * d); }
            });
        }
        dark.setColor(ActionButton.blend(tone, 0xFFFFFFFF, .14f));

        int points = Ledger.points(a), level = Ledger.level(a);
        boolean top = level + 1 >= Ledger.LEVEL.length;
        LinearLayout head = a.row();
        head.addView(new Bag.Logo(a), a.dp(32), a.dp(32));
        TextView brand = white(a, "JK STORE", 13, true);
        brand.setLetterSpacing(.12f);
        head.addView(brand, a.lp(0, BaseActivity.WRAP, 1, 10, 0, 0, 0));
        Shelf.progress(a); // naya badge mila ho to yaad rahe
        TextView rank = white(a, points == 0 ? "Naya member" : Ledger.NAMES[level], 13, true);
        rank.setPadding(a.dp(12), a.dp(5), a.dp(12), a.dp(6));
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(0xFF26324A);
        g.setCornerRadius(a.dp(15));
        rank.setBackground(g);
        head.addView(rank);
        addView(head);

        LinearLayout mid = a.row();
        FrameLayout hold = new FrameLayout(a), ring = new FrameLayout(a);
        hold.addView(new Ring(a, top ? 1 : (points - Ledger.LEVEL[level]) / (float) (Ledger.LEVEL[level + 1] - Ledger.LEVEL[level])), BaseActivity.MATCH, BaseActivity.MATCH);
        ring.setBackground(BaseActivity.circle(0xFFFFFFFF));
        if (a.myName().isEmpty()) {
            ImageView i = new ImageView(a);
            i.setImageResource(R.drawable.ic_person);
            i.setColorFilter(tone);
            i.setPadding(a.dp(16), a.dp(16), a.dp(16), a.dp(16));
            ring.addView(i, BaseActivity.MATCH, BaseActivity.MATCH);
        } else {
            String n = a.myName();
            TextView t = a.text(n.substring(0, n.offsetByCodePoints(0, 1)).toUpperCase(), 14, R.color.ink, true);
            t.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, 29);
            t.setTextColor(tone);
            t.setGravity(Gravity.CENTER);
            ring.addView(t, BaseActivity.MATCH, BaseActivity.MATCH);
        }
        face = ring;
        hold.addView(ring, new FrameLayout.LayoutParams(a.dp(60), a.dp(60), Gravity.CENTER));
        mid.addView(hold, a.dp(74), a.dp(74));
        LinearLayout who = a.column();
        who.addView(a.oneLine(white(a, a.myName().isEmpty() ? "Apna naam likho" : a.myName(), 24, true)));
        TextView next = white(a, top ? "Sabse upar ka level!" : Lang.f("%s tak %d points baaki", Lang.t(Ledger.NAMES[level + 1]), Ledger.LEVEL[level + 1] - points), 14, false);
        next.setMaxLines(2);
        who.addView(next);
        mid.addView(who, a.lp(0, BaseActivity.WRAP, 1, 14, 0, 0, 0));
        addView(mid, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, full ? 26 : 18, 0, full ? 24 : 16));

        if (full) {
            String since = "";
            try {
                since = new SimpleDateFormat("MMM yyyy", Locale.US).format(new Date(a.getPackageManager().getPackageInfo(a.getPackageName(), 0).firstInstallTime));
            } catch (android.content.pm.PackageManager.NameNotFoundException ignored) {
                // apna hi package hamesha milta hai
            }
            addView(a.oneLine(white(a, Lang.f("Member %s se", since), 13, true)));
            return;
        }
        int have = 0, updates = 0;
        for (App x : Catalog.apps) {
            if (x.installed(a) >= 0) have++;
            if (x.hasUpdate(a)) updates++;
        }
        LinearLayout low = a.row();
        stat(a, low, String.valueOf(have), "Installed apps");
        stat(a, low, String.valueOf(updates), "Updates baaki");
        stat(a, low, String.valueOf(points), "Points");
        addView(low);
    }

    private static TextView white(BaseActivity a, String s, int sp, boolean bold) {
        TextView t = a.text(s, sp, R.color.on_brand, bold);
        t.setTextColor(0xFFFFFFFF);
        t.setShadowLayer(3 * a.getResources().getDisplayMetrics().density, 0, 0, 0x66000000);
        return t;
    }

    private void stat(BaseActivity a, LinearLayout r, String n, String label) {
        LinearLayout c = a.column();
        c.addView(white(a, n, 20, true));
        c.addView(white(a, label, 12, false));
        r.addView(c, new LayoutParams(0, BaseActivity.WRAP, 1));
    }

    /** Phone baayein-daayein jhuka: -1..1. */
    void lean(float x) { if (still) return; lean = x; invalidate(); }

    @Override protected void onSizeChanged(int w, int h, int ow, int oh) {
        int deep = ActionButton.blend(tone, 0xFF000000, .32f), warm = ActionButton.blend(tone, 0xFFF5A524, .62f), cool = ActionButton.blend(tone, 0xFF0E7C86, .6f);
        p.setShader(new LinearGradient(0, 0, w, h * .55f, new int[] {deep, tone, warm, tone, cool}, new float[] {0, .34f, .62f, .78f, 1}, Shader.TileMode.CLAMP));
        glow = new LinearGradient(0, 0, w * .42f, h * .2f, new int[] {0x00FFFFFF, 0x52FFFFFF, 0x00FFFFFF}, null, Shader.TileMode.CLAMP);
        edge.rewind();
        edge.addRoundRect(0, 0, w, h, 28 * d, 28 * d, Path.Direction.CW);
    }

    @Override protected void onDraw(Canvas c) {
        float w = getWidth(), h = getHeight();
        if (still) c.clipPath(edge);
        c.drawRect(0, 0, w, h, p);
        dark.setAlpha(70);
        Skin.shade(c, w - 150 * d, h - 132 * d, 176 * d, dark);
        long t = still ? 700 : SystemClock.uptimeMillis() % 5200;
        boolean run = Compat.animationsOn() && !still, pass = t < 1300 && Math.abs(lean) < .12f;
        if (still || run) {
            float at = still ? .5f : pass ? -.5f + 1.7f * t / 1300f : .34f + lean * .8f;
            if (still || pass || Math.abs(lean) >= .12f) {
                move.setTranslate(w * at, 0);
                glow.setLocalMatrix(move);
                shine.setShader(glow);
                c.drawRect(0, 0, w, h, shine);
            }
        }
        if (!run || !isShown()) return;
        if (pass) postInvalidateOnAnimation(); else postInvalidateDelayed(5200 - t);
    }

    /** Agle level tak ka raasta, chehre ke chaaron taraf. */
    private static final class Ring extends View {
        private final Paint q = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final float part;

        Ring(BaseActivity a, float part) { super(a); this.part = Math.max(.02f, Math.min(1, part)); q.setStyle(Paint.Style.STROKE); q.setStrokeCap(Paint.Cap.ROUND); q.setStrokeWidth(4 * getResources().getDisplayMetrics().density); }

        @Override protected void onDraw(Canvas c) {
            float s = q.getStrokeWidth() / 2 + 1, w = getWidth() - s;
            q.setColor(0x55FFFFFF);
            c.drawOval(s, s, w, w, q);
            q.setColor(0xFFFFFFFF);
            c.drawArc(s, s, w, w, -90, 360 * part, false, q);
        }
    }
}
