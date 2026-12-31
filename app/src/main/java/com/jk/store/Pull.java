package com.jk.store;

import android.animation.Animator;
import android.animation.AnimatorListenerAdapter;
import android.animation.ValueAnimator;
import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.os.SystemClock;
import android.view.MotionEvent;
import android.view.VelocityTracker;
import android.view.View;
import android.view.ViewConfiguration;
import android.view.animation.PathInterpolator;
import android.widget.ScrollView;

/** Neeche khincho to JK bag khinch kar uchhalta hai aur list nayi hoti hai. Daayein-baayein khisko to agla page. */
@SuppressLint("ViewConstructor")
final class Pull extends ScrollView {
    interface Side { boolean can(int dir); void go(int dir); }

    private static final PathInterpolator EASE = new PathInterpolator(.2f, .7f, .2f, 1);
    private final BaseActivity a;
    private final Bag bag;
    private final Scenery art;
    private final Puller toy;
    private final Paint red = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final float d, slop, need;
    Runnable refresh, moved;
    Side side;
    boolean canPull;
    private float x0, y0, pull;
    private int drag; // 0 kuch nahi, 1 neeche, 2 baaju
    private boolean busy, ready, sliding;
    private long since;
    private VelocityTracker speed;
    private ValueAnimator mover;

    Pull(BaseActivity a) {
        super(a);
        Compat.noShade(this);
        this.a = a;
        d = getResources().getDisplayMetrics().density;
        slop = ViewConfiguration.get(a).getScaledTouchSlop();
        need = 76 * d;
        int brand = a.fest >= 0 ? a.col(R.color.brand) : a.getColor(R.color.brand);
        art = new Scenery(d);
        bag = new Bag();
        red.setColor(brand);
        toy = new Puller(64 * d);
    }

    /** Android poori unchai ginta hai, nav bar wali jagah bhi; tab aakhri patti chhupi reh jaati aur page nahi khisakta. */
    @Override protected int computeVerticalScrollExtent() { return Math.max(1, getHeight() - getPaddingTop() - getPaddingBottom()); }

    float pulled() { return pull; }

    private void pull(float v) {
        pull = v;
        getChildAt(0).setTranslationY(v);
        if (moved != null) moved.run();
        invalidate();
    }

    @Override protected void onScrollChanged(int l, int t, int ol, int ot) {
        super.onScrollChanged(l, t, ol, ot);
        if (moved != null) moved.run();
    }

    private boolean grab(MotionEvent e) {
        float dx = e.getX() - x0, dy = e.getY() - y0;
        if (sliding || e.getPointerCount() > 1) return false;
        if (side != null && Math.abs(dx) > slop * 1.4f && Math.abs(dx) > Math.abs(dy) * 1.7f && side.can(dx < 0 ? 1 : -1)) drag = 2;
        else if (canPull && !busy && getScrollY() == 0 && dy > slop && dy > Math.abs(dx) * 1.3f) drag = 1;
        else return false;
        x0 = e.getX();
        y0 = e.getY();
        ready = false;
        if (mover != null) mover.cancel();
        speed = VelocityTracker.obtain();
        if (getParent() != null) getParent().requestDisallowInterceptTouchEvent(true);
        return true;
    }

    @Override public boolean onInterceptTouchEvent(MotionEvent e) {
        int act = e.getActionMasked();
        if (act == MotionEvent.ACTION_DOWN) { x0 = e.getX(); y0 = e.getY(); drag = 0; }
        if (act == MotionEvent.ACTION_MOVE && drag == 0 && grab(e)) return true;
        return super.onInterceptTouchEvent(e);
    }

    @SuppressLint("ClickableViewAccessibility")
    @Override public boolean onTouchEvent(MotionEvent e) {
        int act = e.getActionMasked();
        if (act == MotionEvent.ACTION_DOWN) { x0 = e.getX(); y0 = e.getY(); drag = 0; }
        if (act == MotionEvent.ACTION_MOVE && drag == 0 && grab(e)) {
            MotionEvent stop = MotionEvent.obtain(e);
            stop.setAction(MotionEvent.ACTION_CANCEL);
            super.onTouchEvent(stop);
            stop.recycle();
        }
        if (drag == 0) return super.onTouchEvent(e);
        speed.addMovement(e);
        boolean end = act == MotionEvent.ACTION_UP || act == MotionEvent.ACTION_CANCEL;
        View page = getChildAt(0);
        if (drag == 1) {
            float raw = Math.max(0, e.getY() - y0);
            if (!end) {
                pull(150 * d * (1 - (float) Math.exp(-raw / (260 * d)))); // jitna khincho utna bhaari
                boolean now = pull > need;
                if (now && !ready) a.buzz(this);
                ready = now;
            } else if (ready && act == MotionEvent.ACTION_UP) {
                busy = true;
                since = SystemClock.uptimeMillis();
                glide(pull, 72 * d, null);
                if (refresh != null) refresh.run();
                postDelayed(this::done, 20000); // jawab na aaye to bhi atka na rahe
            } else glide(pull, 0, null);
        } else {
            float dx = e.getX() - x0;
            if (!end) {
                page.setTranslationX(dx);
                page.setAlpha(1 - Math.min(.5f, Math.abs(dx) / getWidth()));
            } else {
                speed.computeCurrentVelocity(1000);
                float v = speed.getXVelocity();
                int dir = dx < 0 ? 1 : -1;
                boolean go = act == MotionEvent.ACTION_UP && side.can(dir) && (Math.abs(dx) > getWidth() * .24f || v * dx > 0 && Math.abs(v) > 900 * d);
                if (go) turn(dir);
                else page.animate().translationX(0).alpha(1).setDuration(220).setInterpolator(EASE).start();
            }
        }
        if (end) { drag = 0; speed.recycle(); speed = null; }
        return true;
    }

    /** Purana page ek taraf jaata hai, naya doosri taraf se aata hai. */
    void turn(int dir) {
        View page = getChildAt(0);
        if (sliding) return;
        a.buzz(this);
        if (!Compat.animationsOn()) { page.setTranslationX(0); page.setAlpha(1); side.go(dir); scrollTo(0, 0); return; }
        sliding = true;
        page.animate().translationX(-dir * getWidth()).alpha(.2f).setDuration(170).setInterpolator(EASE).withEndAction(() -> {
            side.go(dir);
            scrollTo(0, 0);
            page.setTranslationX(dir * getWidth() * .5f);
            page.setAlpha(0);
            sliding = false;
            page.animate().translationX(0).alpha(1).setDuration(280).setInterpolator(EASE).start();
        }).start();
    }

    void done() {
        if (!busy) return;
        long wait = 850 - (SystemClock.uptimeMillis() - since); // bag kam se kam ek baar to uchhle
        postDelayed(() -> { if (busy) { busy = false; if (drag == 0) glide(pull, 0, null); } }, Math.max(0, wait));
    }

    private void glide(float from, float to, Runnable end) {
        if (mover != null) mover.cancel();
        if (!Compat.animationsOn()) { pull(to); return; }
        mover = ValueAnimator.ofFloat(from, to).setDuration(300);
        mover.setInterpolator(EASE);
        mover.addUpdateListener(v -> pull((float) v.getAnimatedValue()));
        if (end != null) mover.addListener(new AnimatorListenerAdapter() { @Override public void onAnimationEnd(Animator x) { end.run(); } });
        mover.start();
    }

    @Override protected void dispatchDraw(Canvas c) {
        if (pull > d) {
            float k = Math.min(1, pull / need), cx = getWidth() / 2f, s = 46 * d * k, hop = 0, sx = 1, sy = 1 + .14f * Math.max(0, pull / need - .8f), lift = 7 * k;
            if (busy && Compat.animationsOn()) {
                float q = (SystemClock.uptimeMillis() - since) % 620 / 620f, up = (float) Math.sin(Math.PI * q);
                hop = -10 * d * up;
                float flat = (float) Math.pow(1 - up, 4);
                sx = 1 + .12f * flat;
                sy = 1 - .16f * flat;
                lift = 8 * up;
                postInvalidateOnAnimation();
            }
            float cy = getPaddingTop() + pull / 2 + hop;
            int kind = Math.max(0, Math.min(Puller.NAMES.length - 1, a.prefs().getInt("puller", 0)));
            if (kind > 0) { // rickshaw baayein se chalkar aata hai, patang hawa me, ball ghoomti hui
                boolean go = busy && Compat.animationsOn();
                float t = go ? (SystemClock.uptimeMillis() - since) / 1000f : 0;
                toy.draw(c, kind, kind == 1 ? cx - (1 - k) * getWidth() * .4f : cx, getPaddingTop() + pull / 2 + (kind == 1 ? 0 : hop), k * (kind == 3 ? .8f : 1), go ? t : pull / (60 * d), go || kind != 1 ? 1 : k);
                super.dispatchDraw(c);
                return;
            }
            c.save();
            c.rotate((1 - k) * -50, cx, cy);
            float w = s / 2 * sx, h = s / 2 * sy, foot = cy + s / 2;
            Bag.tile(c, red, cx - w, foot - 2 * h, cx + w, foot, getResources().getDisplayMetrics().density);
            bag.draw(c, cx, cy, s * 1.5f, sx, sy, lift - 3);
            if (a.fest >= 0) art.mark(a.fest, c, cx - s / 2, foot - 2 * h, s, SystemClock.uptimeMillis() % 60000 / 1000f);
            c.restore();
        }
        super.dispatchDraw(c);
    }
}
