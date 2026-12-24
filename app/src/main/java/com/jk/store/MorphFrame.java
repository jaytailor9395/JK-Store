package com.jk.store;

import android.animation.Animator;
import android.animation.AnimatorListenerAdapter;
import android.animation.ValueAnimator;
import android.annotation.SuppressLint;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.view.View;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;

/**
 * Jis card ko dabaya wahi khul kar poora page banta hai, aur icon udkar page ke header me baithta hai.
 * Back par ulta: page simat kar wahi card ban jaata hai. Page ki window paar-darshi hai, isliye peeche asli list dikhti hai.
 */
@SuppressLint("ViewConstructor")
final class MorphFrame extends FrameLayout {
    private static final PathInterpolator OPEN = new PathInterpolator(.25f, .1f, .05f, 1), SHUT = new PathInterpolator(.4f, 0, .1f, 1);

    private final View page;
    private final int bg, tone;
    private final float d, corner, iconRound;
    private final int[] from, iconFrom;
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path shape = new Path(), iconShape = new Path();
    private final RectF box = new RectF();
    private View icon;
    private float p = 1;
    private boolean waiting, leaving, moving;

    MorphFrame(BaseActivity a, View page, Intent i) {
        super(a);
        this.page = page;
        d = getResources().getDisplayMetrics().density;
        bg = a.col(R.color.bg);
        int[] f = i.getIntArrayExtra("from");
        // Phone ghumane ke baad purani jagah kaam ki nahi.
        boolean same = f != null && i.getIntExtra("wide", 0) == getResources().getDisplayMetrics().widthPixels;
        from = same ? f : null;
        iconFrom = same ? i.getIntArrayExtra("icon") : null;
        iconRound = i.getFloatExtra("round", .2f);
        corner = i.getFloatExtra("corner", 0) * d;
        tone = i.getIntExtra("tone", bg);
        addView(page, BaseActivity.MATCH, BaseActivity.MATCH);
        setBackgroundColor(bg);
    }

    boolean leaving() { return leaving; }

    /** Page ka wo icon jahan udta hua icon baithega. */
    void icon(View v) {
        icon = v;
        if (v != null && iconFrom != null && p < 1) v.setAlpha(0);
    }

    void enter() {
        if (from == null) return; // notification se khula: seedha poora page
        p = 0;
        waiting = true;
        apply();
    }

    @Override protected void onLayout(boolean changed, int l, int t, int r, int b) {
        super.onLayout(changed, l, t, r, b);
        if (waiting) {
            waiting = false;
            post(() -> run(0, 1, 460, null));
            postDelayed(() -> { if (!leaving && p < 1 && !moving) { p = 1; apply(); } }, 900); // kuch bhi ho, page chhupa na rahe
        }
    }

    void leave(Runnable end) {
        if (leaving) return;
        leaving = true;
        run(p, 0, 340, end);
    }

    private void run(float a, float b, int ms, Runnable end) {
        moving = false;
        page.setLayerType(LAYER_TYPE_HARDWARE, null);
        ValueAnimator v = ValueAnimator.ofFloat(a, b).setDuration(ms);
        v.setInterpolator(b == 1 ? OPEN : SHUT);
        v.addUpdateListener(x -> {
            p = (float) x.getAnimatedValue();
            moving = p != a && p != b;
            apply();
        });
        v.addListener(new AnimatorListenerAdapter() {
            @Override public void onAnimationEnd(Animator x) {
                page.setLayerType(LAYER_TYPE_NONE, null);
                if (end != null) end.run();
            }
        });
        v.start();
    }

    private static float clamp(float v) { return Math.max(0, Math.min(1, v)); }
    private static float mix(float a, float b, float p) { return a + (b - a) * p; }

    private void apply() {
        if (p >= 1) setBackgroundColor(bg); else setBackground(null);
        page.setAlpha(p >= 1 ? 1 : clamp((p - .18f) / .5f));
        if (icon != null && iconFrom != null) icon.setAlpha(p >= 1 ? 1 : 0);
        invalidate();
    }

    @Override protected void dispatchDraw(Canvas c) {
        if (p >= 1) { super.dispatchDraw(c); return; }
        if (waiting) return;
        float w = getWidth(), h = getHeight();
        int[] me = new int[2];
        getLocationOnScreen(me);
        c.drawColor((int) (96 * p) << 24);

        if (from != null) box.set(from[0] - me[0], from[1] - me[1], from[2] - me[0], from[3] - me[1]);
        else box.set(w * .08f, h * .1f, w * .92f, h * .94f);
        float side = p, tall = clamp(p * 1.04f);
        box.set(mix(box.left, 0, side), mix(box.top, 0, tall), mix(box.right, w, side), mix(box.bottom, h, tall));
        float r = mix(corner, 0, p) + 26 * d * (float) Math.sin(Math.PI * Math.min(1, p));
        r = Math.min(r, Math.min(box.width(), box.height()) / 2);
        shape.rewind();
        shape.addRoundRect(box, r, r, Path.Direction.CW);
        paint.setColor(ActionButton.blend(tone, bg, clamp(p * 1.7f)));
        paint.setAlpha((int) (255 * clamp(p / .16f)));
        c.drawPath(shape, paint);
        c.save();
        c.clipPath(shape);
        c.translate(box.left, box.top);
        float s = box.width() / w;
        c.scale(s, s);
        super.dispatchDraw(c);
        c.restore();

        if (icon != null && iconFrom != null && icon.getWidth() > 0) {
            int[] to = new int[2];
            icon.getLocationInWindow(to);
            int[] win = new int[2];
            getLocationInWindow(win);
            float z0 = iconFrom[2] - iconFrom[0], z1 = icon.getWidth(), z = mix(z0, z1, p);
            float x = mix(iconFrom[0] - me[0], to[0] - win[0], p), y = mix(iconFrom[1] - me[1], to[1] - win[1], p);
            c.save();
            c.translate(x, y);
            c.scale(z / z1, z / z1);
            iconShape.rewind();
            iconShape.addRoundRect(0, 0, z1, z1, z1 * iconRound, z1 * iconRound, Path.Direction.CW);
            c.clipPath(iconShape);
            icon.draw(c);
            c.restore();
        }
    }

    @Override public boolean dispatchTouchEvent(android.view.MotionEvent e) { return p < 1 || super.dispatchTouchEvent(e); }
}
