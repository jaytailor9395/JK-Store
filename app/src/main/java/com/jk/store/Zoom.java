package com.jk.store;

import android.animation.ValueAnimator;
import android.annotation.SuppressLint;
import android.content.Context;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.view.ScaleGestureDetector;
import android.widget.ImageView;

/** Ungli se bada karo, do baar dabao, idhar-udhar khiskao; chhota ho to baaju khiskane par agli photo. */
@SuppressLint("ViewConstructor")
final class Zoom extends ImageView {
    private final ScaleGestureDetector pinch;
    private final GestureDetector tap;
    float z = 1;
    private float x, y, x0, y0;
    private boolean one; // ek hi ungli, aur abhi photo nahi badli
    private final java.util.function.IntConsumer turn;

    Zoom(Context c, java.util.function.IntConsumer turn, Runnable once) {
        super(c);
        this.turn = turn;
        setScaleType(ScaleType.FIT_CENTER);
        pinch = new ScaleGestureDetector(c, new ScaleGestureDetector.SimpleOnScaleGestureListener() {
            @Override public boolean onScale(ScaleGestureDetector g) {
                set(z * g.getScaleFactor(), g.getFocusX(), g.getFocusY());
                return true;
            }
        });
        tap = new GestureDetector(c, new GestureDetector.SimpleOnGestureListener() {
            @Override public boolean onDown(MotionEvent e) { return true; }
            @Override public boolean onSingleTapConfirmed(MotionEvent e) { once.run(); return true; }
            @Override public boolean onDoubleTap(MotionEvent e) {
                float to = z > 1.2f ? 1 : 2.6f, from = z;
                ValueAnimator a = ValueAnimator.ofFloat(0, 1).setDuration(Compat.animationsOn() ? 240 : 0);
                a.addUpdateListener(v -> set(from + (to - from) * v.getAnimatedFraction(), e.getX(), e.getY()));
                a.start();
                return true;
            }
            @Override public boolean onScroll(MotionEvent a, MotionEvent b, float dx, float dy) {
                if (z <= 1) return false;
                x -= dx;
                y -= dy;
                place();
                return true;
            }
            @Override public boolean onFling(MotionEvent a, MotionEvent b, float vx, float vy) {
                if (z > 1.05f || Math.abs(vx) < Math.abs(vy)) return false;
                if (one) turn.accept(vx < 0 ? 1 : -1);
                one = false;
                return true;
            }
        });
    }

    private void set(float to, float px, float py) {
        to = Math.max(1, Math.min(5, to));
        float cx = getWidth() / 2f, cy = getHeight() / 2f, k = to / z;
        x = (px - cx) * (1 - k) + x * k;
        y = (py - cy) * (1 - k) + y * k;
        z = to;
        place();
    }

    private void place() {
        float mx = getWidth() * (z - 1) / 2, my = getHeight() * (z - 1) / 2;
        x = Math.max(-mx, Math.min(mx, x));
        y = Math.max(-my, Math.min(my, y));
        invalidate();
    }

    void reset() { z = 1; x = y = 0; invalidate(); }

    @Override protected void onDraw(android.graphics.Canvas c) {
        c.translate(x, y);
        c.scale(z, z, getWidth() / 2f, getHeight() / 2f);
        super.onDraw(c);
    }

    @SuppressLint("ClickableViewAccessibility")
    @Override public boolean onTouchEvent(MotionEvent e) {
        int act = e.getActionMasked();
        if (act == MotionEvent.ACTION_DOWN) { x0 = e.getX(); y0 = e.getY(); one = true; }
        if (e.getPointerCount() > 1) one = false;
        pinch.onTouchEvent(e);
        if (!pinch.isInProgress()) tap.onTouchEvent(e);
        float dx = e.getX() - x0, dy = e.getY() - y0;
        if (act == MotionEvent.ACTION_UP && one && z <= 1.05f && Math.abs(dx) > getWidth() * .16f && Math.abs(dx) > Math.abs(dy) * 1.4f) { // dheere khiskaya ho tab bhi
            one = false;
            turn.accept(dx < 0 ? 1 : -1);
        }
        return true;
    }
}
