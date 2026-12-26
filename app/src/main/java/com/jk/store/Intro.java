package com.jk.store;

import android.animation.TimeAnimator;
import android.annotation.SuppressLint;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/**
 * Splash se home tak ek hi lagataar drishya:
 * safed tile khulti hai -> bag beech me aata hai -> store ki apps ek-ek karke bag me girti hain ->
 * bag wapas tile me jaakar header ka logo banta hai. Pehli baar (ya terms badalne par) Continue tak rukta hai.
 */
@SuppressLint("ViewConstructor")
final class Intro extends FrameLayout {
    static final float CORNER = .24f;
    static final int LENGTH = 2000;                              // roz ka splash
    private static final int DROP = 420, EACH = 270, FALL = 360; // apps ka girna
    private static final int GO = 880, FOLD = 460, STILL = 1400; // home tak; onboarding tak; bina animation ke rukna
    private static final int DEEP = 0xFF5A1A0C, BLUE = 0xFF2F8DF5;
    private static final int[] LIGHT = {0xFFFBE6E0, 0xFFF6C5B6, 0xFFF9D5CA, 0xFFFFF6F2, 0xFFFFFFFF}, DARK = {0xFF1F1411, 0xFF2A1A15, 0xFF33201A, 0xFF40261E, 0xFF4C2A20};
    private static final int[] PACKED = {R.drawable.p_player, R.drawable.p_ludo, R.drawable.p_calculator, R.drawable.p_cargame};
    private static final PathInterpolator MOVE = new PathInterpolator(.5f, 0, .1f, 1), OUT = new PathInterpolator(.15f, .8f, .2f, 1), POP = new PathInterpolator(.3f, 1.35f, .5f, 1);

    interface Host {
        void agreed();       // Continue dabaya
        void calm();         // sab ruka hua hai: home taiyar karne ka sahi pal
        void bars(boolean bottomDark);
        void end();
    }

    private final BaseActivity a;
    private final Host host;
    private final int length; // test build me lamba ho sakta hai, taaki dheema emulator beech me tap kar sake
    private final boolean ask, fold, plain; // Continue chahiye; aage onboarding; onboarding ke baad ka aakhri hissa
    private final Bag bag = new Bag();
    private final Scenery art;
    private final int fest;
    private final float d, sp, dkTo, dkFrom;
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG), word = new Paint(Paint.ANTI_ALIAS_FLAG),
            pic = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG), deep = new Paint();
    private final Path clip = new Path(), tick = new Path(), mask = new Path();
    private final Path shape = Compat.iconMask();
    private final RectF box = new RectF();
    private final Matrix fit = new Matrix();
    private final Bitmap[] apps = new Bitmap[PACKED.length];
    private final TextView terms, privacy, line1, go;
    private final TimeAnimator clock = new TimeAnimator();
    private float t, gone = -1, icon; // ms; icon = splash wale icon ka poora khaana px me
    private boolean started, still, paused, agreed, calm, ended, barsUp;
    private View logo;
    private List<View> content = new ArrayList<>();
    private float lx, ly, ls;

    Intro(BaseActivity a, boolean ask, boolean fold, boolean plain, Host host) {
        super(a);
        this.a = a;
        this.host = host;
        length = BuildConfig.DEBUG ? a.prefs().getInt("splash_ms", LENGTH) : LENGTH;
        this.ask = ask;
        this.fold = fold;
        this.plain = plain;
        fest = a.fest;
        d = getResources().getDisplayMetrics().density;
        sp = Math.min(getResources().getDisplayMetrics().scaledDensity, 1.2f * d);
        dkTo = night(a) ? 1 : 0;
        dkFrom = plain ? dkTo : night(a.getApplicationContext()) ? 1 : 0; // system splash phone ki theme me hota hai, app apni me
        art = new Scenery(d);
        icon = 240 * d;
        setWillNotDraw(false);
        setClickable(true);
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
        word.setTextAlign(Paint.Align.CENTER);

        terms = link("Terms & Conditions", InfoActivity.TERMS, Gravity.END);
        privacy = link("Privacy Policy", InfoActivity.PRIVACY, Gravity.START);
        line1 = label(14);
        line1.setGravity(Gravity.CENTER);
        line1.setText("By continuing, you agree to the Terms & Conditions and Privacy Policy");
        go = label(17);
        go.setTypeface(BaseActivity.BOLD);
        go.setText("Continue");
        go.setTextColor(0xFF26324A);
        go.setGravity(Gravity.CENTER);
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(0xFFF5A524);
        g.setCornerRadius(16 * d);
        go.setBackground(new android.graphics.drawable.RippleDrawable(android.content.res.ColorStateList.valueOf(0x33000000), g, null));
        go.setOnClickListener(v -> {
            if (agreed || go.getAlpha() < .5f) return;
            agreed = true;
            host.agreed();
            leave();
        });
        if (plain) for (View v : new View[] {terms, privacy, line1, go}) v.setVisibility(GONE);
        else if (!ask) { line1.setVisibility(GONE); go.setVisibility(GONE); } else { line1.setVisibility(INVISIBLE); go.setVisibility(INVISIBLE); }
        clock.setTimeListener((x, total, dt) -> tick(Math.min(dt, 48))); // atka hua frame kahani na kudaye
        if (!plain) icons();
    }

    static boolean night(Context c) {
        return (c.getResources().getConfiguration().uiMode & android.content.res.Configuration.UI_MODE_NIGHT_MASK) == android.content.res.Configuration.UI_MODE_NIGHT_YES;
    }

    private TextView label(float size) {
        TextView v = new TextView(a);
        v.setTextSize(android.util.TypedValue.COMPLEX_UNIT_PX, size * sp);
        v.setTextColor(0xFFFFFFFF);
        v.setAlpha(0);
        addView(v, new LayoutParams(BaseActivity.WRAP, BaseActivity.WRAP));
        return v;
    }

    private TextView link(String s, String page, int side) {
        TextView v = label(13);
        v.setText(s);
        v.setGravity(Gravity.CENTER_VERTICAL | side);
        v.setMinHeight((int) (44 * d));
        v.setPadding((int) (10 * d), 0, (int) (10 * d), 0);
        v.setOnClickListener(x -> {
            if (gone >= 0 || paused || x.getAlpha() < .5f) return;
            paused = true; // wapas aane par yahin se aage
            a.startActivity(new Intent(a, InfoActivity.class).putExtra("page", page));
        });
        return v;
    }

    /** Phone me rakhe icon, warna app ke andar wale: bina internet bhi. */
    private void icons() {
        List<String> urls = new ArrayList<>();
        for (App x : Catalog.apps) if (!x.pkg.equals(a.getPackageName()) && !x.icon.isEmpty() && urls.size() < apps.length) urls.add(x.icon);
        Context c = a.getApplicationContext();
        int px = (int) (58 * d);
        new Thread(() -> {
            for (int i = 0; i < apps.length; i++) {
                Bitmap b = i < urls.size() ? Images.saved(c, urls.get(i), px) : null;
                if (b == null) b = Images.packed(c, PACKED[i], px);
                Bitmap got = b;
                int k = i;
                Catalog.UI.post(() -> apps[k] = got);
            }
        }).start();
    }

    boolean started() { return started; }
    /** Continue ka intezaar: screen ghoome to phir yahin se. */
    boolean asking() { return ask && !agreed; }

    /** iconPx: system splash ne icon jis khaane me dikhaya (0 = pata nahi); ready: seedha ruke hue drishya se. */
    void start(int iconPx, boolean ready, View logo, List<View> content) {
        if (started) return;
        started = true;
        if (iconPx > 0) icon = iconPx;
        this.logo = logo;
        this.content = content;
        still = !Compat.animationsOn();
        logo.setAlpha(0);
        for (View v : content) v.setAlpha(0);
        host.bars(!plain);
        if (ready || still) t = LENGTH;
        if (plain) leave();
        if (still) { step(); if (!ask) again(); } else clock.start();
    }

    private void again() { postDelayed(() -> { if (!paused && gone < 0) leave(); }, STILL); }

    /** Terms ya Privacy padh kar wapas aaye. */
    void resume() {
        if (!paused) return;
        paused = false;
        if (still && !ask) again();
    }

    private void tick(long dt) {
        if (paused || ended) return;
        t += dt;
        if (gone >= 0) gone += dt;
        else if (!calm && t >= DROP + EACH * (apps.length - 1) + FALL + 260) { calm = true; host.calm(); }
        else if (t >= length && !asking()) leave();
        if (asking() && t > 6500 && fest < 0) return; // Continue ka intezaar: battery bachao
        step();
    }

    private void leave() {
        if (gone >= 0 || ended) return;
        if (!calm) { calm = true; host.calm(); }
        locate();
        gone = 0;
        if (still) finish();
    }

    private void locate() {
        int[] me = new int[2], xy = new int[2];
        getLocationInWindow(me);
        logo.getLocationInWindow(xy);
        lx = xy[0] - me[0];
        ly = xy[1] - me[1];
        ls = logo.getWidth();
    }

    private void step() {
        if (gone >= 0 && !fold) {
            for (int i = 0; i < content.size(); i++) {
                float q = OUT.getInterpolation(part(gone, 260 + i * 60, 520));
                content.get(i).setAlpha(q);
                content.get(i).setTranslationY((1 - q) * 36 * d);
            }
            if (!barsUp && gone > 300) { barsUp = true; host.bars(false); }
        }
        place();
        invalidate();
        if (gone >= (fold ? FOLD : GO)) finish();
    }

    private void finish() {
        if (ended) return;
        ended = true;
        clock.end();
        if (!fold) {
            for (View v : content) { v.setAlpha(1); v.setTranslationY(0); }
            logo.setAlpha(1);
        }
        host.bars(false);
        host.end();
    }

    @Override protected void onDetachedFromWindow() {
        clock.end();
        super.onDetachedFromWindow();
    }

    @Override public boolean onTouchEvent(MotionEvent e) {
        if (e.getActionMasked() == MotionEvent.ACTION_UP && started && gone < 0 && !still) {
            if (asking()) t = Math.max(t, LENGTH - 550); else leave(); // tap = aage badho
        }
        return true;
    }

    // ---------------------------------------------------------------- naap

    private static float part(float t, float from, float dur) { return Math.max(0, Math.min(1, (t - from) / dur)); }
    private static float mix(float a, float b, float q) { return a + (b - a) * q; }

    private float w, h, u, cx, by, size, titleY, titleSize, rowY, fromY, footTop, footShow, askShow;
    private float fx;       // neeche ke hisse ka beech
    private boolean wide, side; // side: aada phone, Continue daayen aur bag baayen

    /** Chhota phone, aada phone ya tablet: sab is naap se. */
    private void measureAll() {
        w = getWidth();
        h = getHeight();
        wide = w > h;
        float top = a.edge[1], low = a.edge[3];
        u = Math.max(.5f, Math.min(1.45f, Math.min(w / d / 360, h / d / (wide ? 600 : 700)))) * d;
        side = ask && wide && h < 480 * d;
        fx = cx = (a.edge[0] + w - a.edge[2]) / 2;
        if (side) { cx = (a.edge[0] + w * .48f) / 2; fx = (w * .52f + w - a.edge[2]) / 2; }
        titleSize = (wide ? 40 : 45) * u;
        titleY = Math.max(top + (fest >= 0 ? 32 * d : 4 * d) + titleSize * .75f, h * (fest >= 0 ? .145f : .135f));
        float links = h - low - (wide ? 2 : 10) * d - 22 * d; // Terms · Privacy ka beech
        rowY = links - 33 * d;
        fromY = rowY - 27 * d;
        footTop = fromY - 20 * d;
        float asked = ask ? go.getMeasuredHeight() + line1.getMeasuredHeight() + 26 * d : 0;
        if (side) { // khada dher poori unchai ke beech me
            float tall = asked + links + 22 * d - footTop, move = (h - low + top) / 2 + tall / 2 - (links + 22 * d);
            move = Math.min(0, move);
            rowY += move; fromY += move; footTop += move;
        }
        float a0 = titleY + titleSize * .6f + (fest >= 0 ? 30 * u : 8 * u), b0 = side ? h - low - 16 * d : footTop - asked - 34 * u;
        size = Math.min((wide ? 330 : 394) * u, Math.max(60 * d, b0 - a0) / .6f);
        by = mix(a0, b0, .53f);
    }

    @Override protected void onLayout(boolean changed, int l, int t0, int r, int b) {
        if (w0 != r - l) { // chaudai ke hisaab se line aur button
            w0 = r - l;
            boolean half = ask && w0 > b - t0 && b - t0 < 480 * d;
            float room = half ? w0 * .48f - a.edge[2] - 40 * d : w0 - 48 * d - a.edge[0] - a.edge[2];
            int most = (int) Math.min(room, 420 * d);
            line1.setMaxWidth((int) Math.min(room, (w0 > b - t0 && !half ? 640 : 330) * d));
            go.setMinWidth(most);
            go.setMinHeight((int) (52 * d));
            for (View v : new View[] {terms, privacy, line1, go}) v.measure(MeasureSpec.makeMeasureSpec(w0, MeasureSpec.AT_MOST), MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED));
        }
        for (View v : new View[] {terms, privacy, line1, go}) v.layout(0, 0, v.getMeasuredWidth(), v.getMeasuredHeight());
        place();
    }
    private int w0;

    @Override protected void onMeasure(int ws, int hs) {
        w0 = 0;
        setMeasuredDimension(MeasureSpec.getSize(ws), MeasureSpec.getSize(hs));
    }

    private void put(View v, float x, float y, float alpha) {
        v.setTranslationX(x);
        v.setTranslationY(y);
        v.setAlpha(alpha);
        if (v.getVisibility() == INVISIBLE && alpha > 0) v.setVisibility(VISIBLE);
    }

    /** Neeche ke asli button apni jagah: TalkBack aur keyboard bhi inhe chala sakte hain. */
    private void place() {
        if (getWidth() == 0 || plain) return;
        measureAll();
        float bye = part(gone, 0, 260);
        footShow = OUT.getInterpolation(part(t, 120, 480));
        askShow = ask ? OUT.getInterpolation(part(t, LENGTH - 550, 420)) : 0;
        float al = footShow * (1 - bye), down = (1 - footShow) * 30 * d + MOVE.getInterpolation(bye) * 60 * d;
        float gap = 7 * d, sum = terms.getMeasuredWidth() + privacy.getMeasuredWidth() + gap, x = fx - sum / 2, y = rowY + 33 * d - terms.getMeasuredHeight() / 2f + down;
        put(terms, x, y, al);
        put(privacy, x + terms.getMeasuredWidth() + gap, y, al);
        if (!ask) return;
        float gy = footTop - go.getMeasuredHeight() - 2 * d;
        put(go, fx - go.getMeasuredWidth() / 2f, gy + down + (1 - askShow) * 24 * d, askShow * (1 - bye));
        put(line1, fx - line1.getMeasuredWidth() / 2f, gy - line1.getMeasuredHeight() - 12 * d + down + (1 - askShow) * 24 * d, askShow * (1 - bye));
    }

    // ---------------------------------------------------------------- tasveer

    private int tone(int i) { return ActionButton.blend(LIGHT[i], DARK[i], mix(dkFrom, dkTo, part(t, 60, 340))); }

    @Override protected void dispatchDraw(Canvas c) {
        measureAll();
        float open = plain ? 1 : OUT.getInterpolation(part(t, 20, 520)), bye = part(gone, 0, 260);
        float m = fold ? 0 : MOVE.getInterpolation(part(gone, 40, GO - 60)), f = fold ? MOVE.getInterpolation(part(gone, 40, FOLD - 40)) : 0;
        float z = plain ? icon : mix(icon, size, POP.getInterpolation(part(t, 20, 520))), y = plain ? h / 2 : mix(h / 2, by, open);
        if (f > 0) { z = mix(z, 240 * d, f); y = mix(y, h / 2, f); } // onboarding yahin se shuru hoti hai
        float mid = plain ? w / 2 : mix(cx, w / 2, f), lift = 0;
        for (int i = 0; i < apps.length && !plain; i++) { // har app padte hi bag halka sa dabta hai
            float q = (t - DROP - i * EACH - FALL) / 1000;
            if (q > 0 && q < .8f) lift += (float) (Math.sin(q * 26) * Math.exp(-q * 11));
        }
        float bx = mix(mid, lx + ls / 2, m), yy = mix(y, ly + ls / 2, m), zz = mix(z, ls * 1.5f, m), tile = zz / 1.5f;

        int keep = c.save();
        if (m > 0) { // drishya simat kar header ka logo
            float s = mix((float) Math.hypot(w, h), ls / 2, m), r = mix(s, ls * CORNER, m);
            clip.rewind();
            clip.addRoundRect(bx - s, yy - s, bx + s, yy + s, r, r, Path.Direction.CW);
            c.clipPath(clip);
        }
        c.drawColor(tone(0));
        if (!plain) {
            float reach = Math.min(w, (wide ? .8f : .72f) * h), grow = 1 + .05f * Math.min(t, 6000) / 1000;
            for (int i = 1; i < 5; i++) {
                float q = OUT.getInterpolation(part(t, 30 + (4 - i) * 50, 700 + (4 - i) * 80)) * (1 - f);
                if (q <= 0) continue;
                p.setColor(tone(i));
                c.drawCircle(mid, y, mix(icon / 3, reach * (1.2f - i * .2f) * grow, q), p);
            }
            float in = open * (1 - bye), sec = t / 1000;
            if (fest >= 0 && in > 0) { // tahevar ki sajawat: bag ke peeche aur neeche ke hisse se upar
                art.fly(fest, c, w, footTop, sec + 20, 14, 22 * d, in * .8f);
                c.save();
                c.translate(0, a.edge[1] - (1 - in) * 50 * d);
                art.garland(fest, c, w, 32 * d, sec);
                c.restore();
            }
            if (open < 1) { // system splash wali tile khul kar gol ghera banti hai
                float s = mix(icon / 3, z * .5f, open);
                fit.setScale(s / 50, s / 50);
                fit.postTranslate(cx - s, y - s);
                shape.transform(fit, mask);
                p.setColor(ActionButton.blend(0xFFFFFFFF, tone(4), open));
                p.setAlpha((int) (255 * (1 - open * open)));
                c.drawPath(mask, p);
            }
            title(c, in, open);
        }
        if (m > 0) tile(c, bx, yy, tile, Math.min(1, m * 4), 0);
        float sx = 1 + .05f * lift, sy = 1 - .07f * lift;
        bag.draw(c, bx, yy, zz, sx, sy, 0, Bag.BACK);
        if (!plain && bye < 1) for (int i = 0; i < apps.length; i++) fall(c, i, y, z, 1 - bye);
        bag.draw(c, bx, yy, zz, sx, sy, 0, Bag.FRONT);
        if (!plain) foot(c, bye);
        c.restoreToCount(keep);

        if (m > .5f) { // aakhri pal: hubahu header wala logo
            tile(c, bx, yy, tile, 1, part(m, .55f, .35f));
            bag.draw(c, bx, yy, zz, 1, 1, 0);
            float k = part(m, .8f, .2f);
            if (fest >= 0 && k > 0) {
                c.save();
                c.scale(k, k, bx - tile / 2, yy - tile / 2);
                art.mark(fest, c, bx - tile / 2, yy - tile / 2, tile, 2.6f);
                c.restore();
            }
        }
        super.dispatchDraw(c);
    }

    private void tile(Canvas c, float x, float y, float s, float alpha, float edge) {
        p.setColor(0xFFFFFFFF);
        p.setAlpha((int) (255 * alpha));
        c.drawRoundRect(x - s / 2, y - s / 2, x + s / 2, y + s / 2, s * CORNER, s * CORNER, p);
        if (edge > 0) Bag.edge(c, line, x - s / 2, y - s / 2, x + s / 2, y + s / 2, s * CORNER, d, edge);
    }

    private void title(Canvas c, float in, float open) {
        if (in <= 0) return;
        word.setTypeface(Typeface.create("sans-serif-black", Typeface.NORMAL));
        word.setTextSize(titleSize);
        word.setColor(ActionButton.blend(0xFF26324A, 0xFFFFFFFF, mix(dkFrom, dkTo, open)));
        word.setAlpha((int) (255 * in));
        float y = titleY + (1 - open) * 18 * d;
        c.drawText("JK Store", cx, y + titleSize * .35f, word);
        if (fest < 0) return;
        float s = 17 * u;
        word.setTypeface(BaseActivity.BOLD);
        word.setTextSize(s);
        String wish = Lang.t(Fest.WISH[fest]);
        while (word.measureText(wish) > w * .9f && s > 10 * d) word.setTextSize(s -= d);
        word.setAlpha((int) (255 * in * OUT.getInterpolation(part(t, 300, 400))));
        c.drawText(wish, cx, titleY + titleSize * .55f + 20 * u, word);
    }

    /** App title ke neeche se nikal kar bag ke munh me girti hai. */
    private void fall(Canvas c, int i, float y, float z, float alpha) {
        float q = (t - DROP - i * EACH) / FALL;
        Bitmap b = apps[i];
        if (q <= 0 || q >= 1.3f || b == null) return;
        float e = Math.min(1, q), from = titleY + titleSize * .55f + (fest >= 0 ? 30 * u : 0) + 30 * u, to = y + z * .06f;
        from = Math.min(from, y - z * .24f); // chhoti screen
        float s = Math.min(54 * u, z * .16f) * OUT.getInterpolation(Math.min(1, q * 2.5f)) * mix(1, .84f, e), side = i % 2 == 0 ? -1 : 1;
        c.save();
        c.translate(cx + side * 14 * u * (1 - e), mix(from, to, e * e));
        c.rotate(-side * 16 * (1 - e));
        box.set(-s / 2, -s / 2, s / 2, s / 2);
        pic.setAlpha((int) (255 * alpha));
        c.drawBitmap(b, null, box, pic);
        c.restore();
    }

    private void foot(Canvas c, float bye) {
        float al = footShow * (1 - bye);
        if (al <= 0) return;
        float down = (1 - footShow) * 30 * d + MOVE.getInterpolation(bye) * 60 * d;
        float asked = ask ? (go.getMeasuredHeight() + line1.getMeasuredHeight() + 20 * d) * askShow : 0;
        float top = footTop - asked - 62 * u, full = footTop - asked + 4 * d;
        deep.setShader(new LinearGradient(side ? w * .42f : 0, side ? 0 : top, side ? w * .54f : 0, side ? 0 : full, new int[] {DEEP & 0xFFFFFF, 0xE05A1A0C, DEEP}, new float[] {0, .72f, 1}, Shader.TileMode.CLAMP));
        deep.setAlpha((int) (255 * al));
        c.save();
        c.translate(0, down);
        c.drawRect(side ? w * .42f : 0, side ? -60 * d : top, w, h + 90 * d, deep);

        word.setTypeface(Typeface.DEFAULT);
        word.setColor(0xFFFFFFFF);
        word.setTextSize(12 * sp);
        word.setAlpha((int) (210 * al));
        c.drawText("from", fx, fromY + 4 * sp, word);
        word.setTypeface(BaseActivity.BOLD);
        word.setTextSize(18 * sp);
        word.setAlpha((int) (255 * al));
        float n = word.measureText("JK Store"), s = 24 * d, r = 8 * d, x = fx - (s + 8 * d + n + 7 * d + 2 * r) / 2;
        tile(c, x + s / 2, rowY, s, al, 0);
        bag.fade = al;
        bag.draw(c, x + s / 2, rowY, s * 1.5f, 1, 1, 0);
        bag.fade = 1;
        c.drawText("JK Store", x + s + 8 * d + n / 2, rowY + 6.3f * sp, word);
        verified(c, x + s + 15 * d + n + r, rowY, r, al);
        p.setColor(0xFFFFFFFF);
        p.setAlpha((int) (200 * al));
        float sum = terms.getMeasuredWidth() + privacy.getMeasuredWidth() + 7 * d;
        c.drawCircle(fx - sum / 2 + terms.getMeasuredWidth() + 3.5f * d, rowY + 33 * d, 2 * d, p);
        c.restore();
    }

    private void verified(Canvas c, float x, float y, float r, float al) {
        tick.rewind();
        for (int i = 0; i < 24; i++) {
            double g = i * Math.PI / 12;
            float q = r * (i % 2 == 0 ? 1.09f : .93f), px = x + q * (float) Math.cos(g), py = y + q * (float) Math.sin(g);
            if (i == 0) tick.moveTo(px, py); else tick.lineTo(px, py);
        }
        tick.close();
        p.setColor(BLUE);
        p.setAlpha((int) (255 * al));
        c.drawPath(tick, p);
        tick.rewind();
        tick.moveTo(x - r * .42f, y);
        tick.lineTo(x - r * .1f, y + r * .33f);
        tick.lineTo(x + r * .45f, y - r * .32f);
        line.setColor(0xFFFFFFFF);
        line.setAlpha((int) (255 * al));
        line.setStrokeWidth(r * .27f);
        c.drawPath(tick, line);
    }
}
