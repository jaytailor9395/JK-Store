package com.jk.store;

import android.animation.Animator;
import android.animation.AnimatorListenerAdapter;
import android.animation.ValueAnimator;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.view.View;
import android.view.animation.LinearInterpolator;
import android.view.animation.PathInterpolator;
import java.util.ArrayList;
import java.util.List;

/**
 * Splash se home tak ek hi lagataar animation:
 * bag dabta hai -> khulte hi apps bahar udti hain -> laal screen simat kar header ka logo banti hai.
 */
final class Intro extends View {
    static final float CORNER = .24f;
    private static final int TOTAL = 1500, BARS_AT = 860;
    static final int HELLO = 2000; // version aur Made in India padhne ka samay
    private static final PathInterpolator MOVE = new PathInterpolator(.5f, 0, .1f, 1), OUT = new PathInterpolator(.15f, .8f, .2f, 1);

    private final Bag bag;
    private final Paint red = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path clip = new Path();
    private final int[] xy = new int[2];
    private final float dp;
    private float box, t;
    private boolean started, barsDone;

    private View logo;
    private float lx, ly, ls;
    private final List<View> tiles = new ArrayList<>();
    private final List<float[]> spots = new ArrayList<>(); // x, y, size
    private List<View> content;
    private Runnable onBars, onEnd;
    private final MadeInIndia made;
    float bottomEdge; // nav bar ki jagah

    Intro(Context c) {
        super(c);
        int brand = c.getColor(R.color.brand);
        bag = new Bag(brand);
        red.setColor(brand);
        made = new MadeInIndia(c, 0xFFFFFFFF, true);
        dp = getResources().getDisplayMetrics().density;
        box = 288 * dp; // Android ke splash icon ka size
        setClickable(true); // animation ke dauraan galti se tap na ho
    }

    boolean started() { return started; }

    /** iconPx: system splash ne icon jis size me dikhaya (0 = pata nahi). */
    void start(boolean hello, int iconPx, View logo, List<View> icons, List<View> content, Runnable onBars, Runnable onEnd) {
        if (started) return;
        started = true;
        if (iconPx > 0) box = iconPx;
        this.logo = logo;
        this.content = content;
        this.onBars = onBars;
        this.onEnd = onEnd;
        locate(logo);
        lx = xy[0]; ly = xy[1]; ls = logo.getWidth();
        for (View v : icons) {
            locate(v);
            if (v.getWidth() == 0 || xy[0] >= getWidth() || xy[1] >= getHeight() || tiles.size() == 4) break;
            tiles.add(v);
            spots.add(new float[] {xy[0], xy[1], v.getWidth()});
            v.setAlpha(0);
        }
        logo.setAlpha(0);
        int from = hello ? -HELLO : 0;
        step(from);
        ValueAnimator a = ValueAnimator.ofFloat(from, TOTAL).setDuration(TOTAL - from);
        a.setInterpolator(new LinearInterpolator());
        a.addUpdateListener(x -> step((float) x.getAnimatedValue()));
        a.addListener(new AnimatorListenerAdapter() {
            @Override public void onAnimationEnd(Animator x) { finish(); }
        });
        a.start();
    }

    private void locate(View v) {
        int[] me = new int[2];
        getLocationInWindow(me);
        v.getLocationInWindow(xy);
        xy[0] -= me[0];
        xy[1] -= me[1];
    }

    private void step(float ms) {
        t = ms;
        for (int i = 0; i < content.size(); i++) {
            float p = OUT.getInterpolation(part(620 + i * 60, 560));
            View v = content.get(i);
            v.setAlpha(p);
            v.setTranslationY((1 - p) * 36 * dp);
        }
        if (!barsDone && ms >= BARS_AT) { barsDone = true; onBars.run(); }
        invalidate();
    }

    private void finish() {
        for (View v : content) { v.setAlpha(1); v.setTranslationY(0); }
        for (View v : tiles) v.setAlpha(1);
        logo.setAlpha(1);
        if (!barsDone) onBars.run();
        onEnd.run();
    }

    private float part(float from, float dur) { return Math.max(0, Math.min(1, (t - from) / dur)); }
    private static float mix(float a, float b, float p) { return a + (b - a) * p; }

    @Override protected void onDraw(Canvas c) {
        float w = getWidth(), h = getHeight();
        // Laal screen: neeche ka kinara pehle simatta hai, phir daayan, isliye liquid lagta hai.
        float bottom = mix(h, ly + ls, MOVE.getInterpolation(part(430, 600)));
        float right = mix(w, lx + ls, MOVE.getInterpolation(part(500, 640)));
        float p = MOVE.getInterpolation(part(500, 640));
        float left = mix(0, lx, p), top = mix(0, ly, p);
        float min = Math.min(right - left, bottom - top);
        float r = Math.min(min / 2, mix(0, Math.max(ls * CORNER, min * .34f * (1 - p) + ls * CORNER * p), part(430, 160)));
        c.drawRoundRect(left, top, right, bottom, r, r, red);

        // Bag: dabna, uchhalna, thamna.
        float press = (float) Math.sin(Math.PI / 2 * part(0, 240)) * (1 - part(240, 90));
        float s = part(300, 620);
        float spring = s > 0 && s < 1 ? (float) (Math.exp(-5 * s) * Math.sin(s * 15)) : 0;
        float sy = 1 - .16f * press + .2f * spring, sx = 1 + .1f * press - .1f * spring;
        float size = Math.min(mix(box, ls * 1.5f, p), min * 1.5f);

        for (int i = tiles.size() - 1; i >= 0; i--) tile(c, i, w / 2, h / 2);
        if (started && t < 120) made.draw(c, w / 2, h - bottomEdge - 28 * dp, OUT.getInterpolation(part(-HELLO, 650)), MOVE.getInterpolation(part(-HELLO + 560, 620)), (t + HELLO) / 1000, 1 - part(-160, 260));
        bag.draw(c, (left + right) / 2, (top + bottom) / 2, size, sx, sy, 9 * Math.max(0, spring) - 3 * press);
    }

    /** App bag ke munh se nikal kar golai me udti hui apni asli jagah par baithti hai. */
    private void tile(Canvas c, int i, float cx, float cy) {
        float q = part(310 + i * 75, 760);
        if (q <= 0) return;
        float e = OUT.getInterpolation(q);
        float[] to = spots.get(i);
        float half = to[2] / 2, x0 = cx, y0 = cy - box * .02f, x2 = to[0] + half, y2 = to[1] + half;
        float x1 = mix(x0, x2, .35f), y1 = Math.min(y0, y2) - box * .55f;
        float x = (1 - e) * (1 - e) * x0 + 2 * (1 - e) * e * x1 + e * e * x2;
        float y = (1 - e) * (1 - e) * y0 + 2 * (1 - e) * e * y1 + e * e * y2;
        float scale = mix(.22f, 1, e) + .07f * (float) Math.sin(Math.PI * q);
        c.save();
        c.translate(x, y);
        c.rotate((1 - e) * (i % 2 == 0 ? -38 : 30));
        c.scale(scale, scale);
        c.translate(-half, -half);
        clip.rewind();
        clip.addRoundRect(0, 0, to[2], to[2], to[2] / 5, to[2] / 5, Path.Direction.CW);
        c.clipPath(clip);
        tiles.get(i).draw(c);
        c.restore();
    }
}
