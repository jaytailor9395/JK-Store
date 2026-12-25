package com.jk.store;

import android.animation.ValueAnimator;
import android.annotation.SuppressLint;
import android.content.res.ColorStateList;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.view.Gravity;
import android.view.animation.PathInterpolator;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.function.IntConsumer;

/** Neeche ka navigation: chuna hua nishan khinch kar agle icon tak behta hai. */
@SuppressLint("ViewConstructor")
final class NavBar extends LinearLayout {
    private static final PathInterpolator FAST = new PathInterpolator(.2f, .7f, .2f, 1), SLOW = new PathInterpolator(.6f, 0, .3f, 1);
    private final BaseActivity a;
    private final TextView[] tabs;
    private final Paint pill = new Paint(Paint.ANTI_ALIAS_FLAG), badge = new Paint(Paint.ANTI_ALIAS_FLAG), num = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final float d;
    private final int top;
    private float left, right; // tab ki ginti me
    private int now = -1, badgeAt = -1, badgeCount;
    private ValueAnimator mover;
    private final Live[] art;

    NavBar(BaseActivity a, String[] names, int[] icons, boolean low, IntConsumer pick) {
        super(a);
        this.a = a;
        d = getResources().getDisplayMetrics().density;
        top = a.dp(low ? 2 : 8);
        pill.setColor(a.col(R.color.accent_soft));
        badge.setColor(a.col(R.color.accent));
        num.setColor(a.col(R.color.on_accent));
        num.setTypeface(BaseActivity.BOLD);
        num.setTextSize(10 * d);
        num.setTextAlign(Paint.Align.CENTER);
        tabs = new TextView[names.length];
        art = new Live[names.length];
        boolean easy = a.prefs().getBoolean("easy", false);
        for (int i = 0; i < names.length; i++) {
            int n = i;
            TextView t = a.oneLine(a.text(names[i], 12, R.color.muted, true));
            t.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, easy ? 14 : 12); // bada font hone par bhi nav na toote
            t.setGravity(Gravity.CENTER_HORIZONTAL);
            t.setPadding(0, top + a.dp(4), 0, 0);
            t.setCompoundDrawablePadding(a.dp(low ? 3 : 6));
            art[i] = new Live(a.getDrawable(icons[i]).mutate(), i);
            t.setCompoundDrawablesWithIntrinsicBounds(null, art[i], null, null);
            t.setOnClickListener(v -> { a.buzz(v); pick.accept(n); });
            addView(tabs[i] = t, new LayoutParams(0, a.dp(low ? 50 : 64), 1));
        }
    }

    TextView tab(int i) { return tabs[i]; }

    void badge(int at, int count) {
        badgeAt = at;
        badgeCount = count;
        tabs[at].setContentDescription(count > 0 ? tabs[at].getText() + ", " + count + " updates" : null);
        invalidate();
    }

    void select(int i) {
        if (i == now) return;
        boolean first = now < 0;
        int from = now;
        now = i;
        for (int k = 0; k < tabs.length; k++) {
            int c = a.col(k == i ? R.color.accent : R.color.muted);
            tabs[k].setTextColor(c);
            tabs[k].setCompoundDrawableTintList(ColorStateList.valueOf(c));
            tabs[k].setSelected(k == i);
        }
        if (mover != null) mover.cancel();
        if (first || !Compat.animationsOn()) { left = right = i; invalidate(); return; }
        art[i].play();
        float l0 = left, r0 = right;
        boolean ahead = i > from;
        mover = ValueAnimator.ofFloat(0, 1).setDuration(380);
        mover.setInterpolator(null);
        mover.addUpdateListener(v -> { // aage wala kinara pehle pahunchta hai, peeche wala baad me
            float q = v.getAnimatedFraction();
            left = l0 + (i - l0) * (ahead ? SLOW : FAST).getInterpolation(q);
            right = r0 + (i - r0) * (ahead ? FAST : SLOW).getInterpolation(q);
            invalidate();
        });
        mover.start();
    }

    /** Chunte hi har icon apni harkat karta hai: ghar uchhalta, category palat-ti, search jhoomta, My apps dabta, Settings ghoomta. */
    private static final class Live extends android.graphics.drawable.Drawable {
        private final android.graphics.drawable.Drawable in;
        private final int kind;
        private float t = 1;

        Live(android.graphics.drawable.Drawable in, int kind) { this.in = in; this.kind = kind; }

        void play() {
            ValueAnimator v = ValueAnimator.ofFloat(0, 1).setDuration(520);
            v.addUpdateListener(q -> { t = q.getAnimatedFraction(); invalidateSelf(); });
            v.start();
        }

        @Override public void draw(Canvas c) {
            android.graphics.Rect b = getBounds();
            float x = b.exactCenterX(), y = b.exactCenterY(), s = (float) Math.sin(Math.PI * t), w = (float) (Math.sin(Math.PI * 4 * t) * (1 - t));
            c.save();
            if (kind == 0) { c.translate(0, -b.height() * .22f * s); c.scale(1 - .08f * s, 1 + .1f * s, x, b.bottom); }
            else if (kind == 1) c.rotate(90 * t, x, y);
            else if (kind == 2) { c.rotate(26 * w, x, y); c.scale(1 + .16f * s, 1 + .16f * s, x, y); }
            else if (kind == 3) c.scale(1 + .2f * w, 1 - .2f * w, x, b.bottom);
            else c.rotate(180 * t, x, y);
            in.setBounds(b);
            in.draw(c);
            c.restore();
        }

        @Override public int getIntrinsicWidth() { return in.getIntrinsicWidth(); }
        @Override public int getIntrinsicHeight() { return in.getIntrinsicHeight(); }
        @Override public void setAlpha(int a) { in.setAlpha(a); }
        @Override public void setColorFilter(android.graphics.ColorFilter f) { in.setColorFilter(f); }
        @Override public void setTintList(ColorStateList l) { in.setTintList(l); invalidateSelf(); }
        @Override public int getOpacity() { return android.graphics.PixelFormat.TRANSLUCENT; }
    }

    @Override protected void dispatchDraw(Canvas c) {
        float w = getWidth() / (float) tabs.length, h = 32 * d;
        c.drawRoundRect((left + .5f) * w - 30 * d, top, (right + .5f) * w + 30 * d, top + h, h / 2, h / 2, pill);
        super.dispatchDraw(c);
        if (badgeAt >= 0 && badgeCount > 0) {
            float x = (badgeAt + .5f) * w + 13 * d, y = top + 6 * d;
            c.drawCircle(x, y, 8 * d, badge);
            c.drawText(badgeCount > 9 ? "9+" : String.valueOf(badgeCount), x, y + 3.6f * d, num);
        }
    }
}
