package com.jk.store;

import android.animation.Animator;
import android.animation.AnimatorListenerAdapter;
import android.animation.ValueAnimator;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Rect;
import android.view.Gravity;
import android.view.View;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/** Home ka tour: ek hi roshni ka gola har cheez ka shape lete hue aage badhta hai. */
final class Tour extends FrameLayout {
    private static final PathInterpolator MOVE = new PathInterpolator(.45f, 0, .1f, 1);

    private final BaseActivity a;
    private final Runnable onEnd;
    private final float d;
    private final Paint dark = new Paint(Paint.ANTI_ALIAS_FLAG), ring = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path path = new Path();
    private final List<View> targets = new ArrayList<>();
    private final List<String[]> words = new ArrayList<>();
    private final LinearLayout card;
    private final TextView title, msg, count, next;
    private final float[] hole = new float[5]; // l,t,r,b,corner
    private float shade, cardAt;
    private int step = -1;
    private boolean ending;
    private ValueAnimator mover;

    Tour(BaseActivity a, Runnable onEnd) {
        super(a);
        this.a = a;
        this.onEnd = onEnd;
        d = getResources().getDisplayMetrics().density;
        ring.setStyle(Paint.Style.STROKE);
        ring.setStrokeWidth(2.5f * d);
        ring.setColor(0xFFFF8064);
        setClickable(true);

        card = a.column();
        card.setBackground(a.box(R.color.bg, 20));
        card.setPadding(a.dp(20), a.dp(18), a.dp(12), a.dp(8));
        card.setAlpha(0);
        card.setClickable(true);
        title = a.text("", 18, R.color.ink, true);
        msg = a.text("", 15, R.color.muted, false);
        msg.setLineSpacing(0, 1.2f);
        msg.setMinLines(2);
        card.addView(title);
        card.addView(msg, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 4, 8, 0));
        LinearLayout r = a.row();
        count = a.text("", 13, R.color.muted, false);
        r.addView(count, new LinearLayout.LayoutParams(0, BaseActivity.WRAP, 1));
        TextView skip = a.text("Skip", 14, R.color.muted, true);
        next = a.text("", 14, R.color.accent, true);
        for (TextView b : new TextView[] {skip, next}) {
            b.setGravity(Gravity.CENTER);
            b.setMinWidth(a.dp(64));
            r.addView(b, BaseActivity.WRAP, a.dp(48));
        }
        skip.setOnClickListener(v -> end());
        next.setOnClickListener(v -> go(step + 1));
        card.addView(r);
        LayoutParams p = new LayoutParams(BaseActivity.MATCH, BaseActivity.WRAP);
        p.setMargins(a.dp(20), 0, a.dp(20), 0);
        addView(card, p);
    }

    /** Jo view abhi poora dikh nahi raha uska step apne aap chhoot jaata hai. */
    void add(View v, String title, String msg) {
        Rect r = new Rect();
        if (v == null || !v.getGlobalVisibleRect(r) || r.height() < v.getHeight() || r.width() < v.getWidth()) return;
        targets.add(v);
        words.add(new String[] {title, msg});
    }

    void start() {
        if (targets.isEmpty()) { ending = true; onEnd.run(); return; }
        card.getLayoutParams().width = cardWidth();
        ((LayoutParams) card.getLayoutParams()).gravity = Gravity.TOP | Gravity.CENTER_HORIZONTAL;
        card.requestLayout();
        float[] f = full();
        System.arraycopy(f, 0, hole, 0, 5);
        go(0);
    }

    private float[] full() {
        float m = 40 * d;
        return new float[] {-m, -m, getWidth() + m, getHeight() + m, m};
    }

    private float[] around(View v) {
        int[] me = new int[2], xy = new int[2];
        getLocationInWindow(me);
        v.getLocationInWindow(xy);
        float x = xy[0] - me[0], y = xy[1] - me[1], m = 6 * d;
        return new float[] {Math.max(4 * d, x - m), y - m, Math.min(getWidth() - 4 * d, x + v.getWidth() + m), y + v.getHeight() + m, Math.min(20 * d, v.getHeight() / 2f + m)};
    }

    private void go(int i) {
        if (ending) return;
        if (i >= targets.size()) { end(); return; }
        boolean first = step < 0;
        step = i;
        float[] to = around(targets.get(i));
        if (first) words(i);
        measureCard();
        float gap = 16 * d, h = card.getMeasuredHeight();
        // Neeche jagah ho to neeche, warna upar.
        float y = to[3] + gap + h < getHeight() - a.edge[3] - 12 * d ? to[3] + gap : to[1] - gap - h;
        y = Math.max(a.edge[1] + 8 * d, Math.min(y, getHeight() - a.edge[3] - 8 * d - h));
        if (first) cardAt = y + 24 * d;
        move(to, 1, y, first, first ? 700 : 520, null, i);
    }

    private void words(int i) {
        title.setText(Lang.t(words.get(i)[0]));
        msg.setText(Lang.t(words.get(i)[1]));
        count.setText((i + 1) + " / " + targets.size());
        next.setText(Lang.t(i == targets.size() - 1 ? "Done" : "Next"));
        card.announceForAccessibility(title.getText() + ". " + msg.getText());
    }

    private int cardWidth() { return Math.min(getWidth() - a.dp(40) - a.edge[0] - a.edge[2], a.dp(420)); }

    private void measureCard() {
        card.measure(MeasureSpec.makeMeasureSpec(cardWidth(), MeasureSpec.EXACTLY),
                MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED));
    }

    void end() {
        if (ending) return;
        ending = true;
        move(full(), 0, cardAt + 16 * d, false, 520, onEnd, -1);
    }

    private void move(float[] to, float shadeTo, float yTo, boolean first, int ms, Runnable after, int text) {
        if (mover != null) mover.cancel();
        float[] from = hole.clone();
        float s0 = shade, y0 = cardAt;
        boolean[] swapped = {first || text < 0};
        mover = ValueAnimator.ofFloat(0, 1).setDuration(ms);
        mover.addUpdateListener(v -> {
            float q = (float) v.getAnimatedValue(); // seedha samay
            float p = MOVE.getInterpolation(q);
            for (int k = 0; k < 5; k++) hole[k] = from[k] + (to[k] - from[k]) * p;
            shade = s0 + (shadeTo - s0) * p;
            cardAt = y0 + (yTo - y0) * p;
            card.setTranslationY(cardAt);
            if (text < 0) card.setAlpha(Math.max(0, 1 - 2.5f * q));
            else if (first) card.setAlpha(Math.max(0, Math.min(1, (q - .45f) * 2.5f)));
            else {
                if (!swapped[0] && q >= .3f) { swapped[0] = true; words(text); }
                float al = Math.min(1, Math.abs(q - .3f) / .3f);
                title.setAlpha(al);
                msg.setAlpha(al);
            }
            invalidate();
        });
        mover.setInterpolator(new android.view.animation.LinearInterpolator());
        mover.addListener(new AnimatorListenerAdapter() {
            private boolean cancelled;
            @Override public void onAnimationCancel(Animator x) { cancelled = true; }
            @Override public void onAnimationEnd(Animator x) {
                if (!swapped[0]) words(text);
                title.setAlpha(1);
                msg.setAlpha(1);
                if (!cancelled && text >= 0) card.setAlpha(1);
                if (!cancelled && after != null) after.run();
            }
        });
        mover.start();
    }

    @Override protected void dispatchDraw(Canvas c) {
        if (step >= 0) {
            path.rewind();
            path.setFillType(Path.FillType.EVEN_ODD);
            path.addRect(0, 0, getWidth(), getHeight(), Path.Direction.CW);
            path.addRoundRect(hole[0], hole[1], hole[2], hole[3], hole[4], hole[4], Path.Direction.CW);
            dark.setColor((int) (190 * shade) << 24 | 0x120C0A);
            c.drawPath(path, dark);
            ring.setAlpha((int) (255 * shade));
            c.drawRoundRect(hole[0], hole[1], hole[2], hole[3], hole[4], hole[4], ring);
        }
        super.dispatchDraw(c);
    }
}
