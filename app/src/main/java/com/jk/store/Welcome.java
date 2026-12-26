package com.jk.store;

import android.animation.Animator;
import android.animation.AnimatorListenerAdapter;
import android.animation.ObjectAnimator;
import android.animation.ValueAnimator;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewConfiguration;
import android.view.animation.LinearInterpolator;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

/**
 * Pehli baar ka safar, splash par Continue ke baad: splash ka bag (0) -> 3 onboarding page (1..3) -> phir se khaali splash -> home.
 * Sab kuch ek number "pos" se chalta hai, isliye ungli se kheencho ya Next dabao, morph kabhi tootta nahi.
 */
final class Welcome extends FrameLayout {
    /** Terms badlo to ise 1 badha do; tab sabse ek baar dobara poocha jayega. */
    static final int TERMS_VERSION = 3;

    interface Host {
        void done(int iconPx);
    }

    private static final int LAST = 3;
    private static final PathInterpolator MOVE = new PathInterpolator(.45f, 0, .1f, 1);
    private static final String[][] PAGES = {
        {"Saari JK apps, ek jagah", "Har app isi bag me milegi. Dhoondho, dekho aur pasand aaye to le lo."},
        {"Ek tap me install", "Install dabao. Download ke baad file ki jaanch hoti hai, phir app phone me aa jaati hai."},
        {"Hamesha naya version", "Naya version aane par notification milegi. Wi-Fi par apps khud bhi update ho sakti hain."},
    };

    private final BaseActivity a;
    private final Host host;
    private final Bag bag;
    private final int brand, soft, muted, onAccent;
    private final float d;
    private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path path = new Path();
    private final View[] pages = new View[LAST + 1];
    private final TextView skip, next;
    private final ValueAnimator clock;
    private ValueAnimator mover;
    private float pos, fillUp, time = 1.5f, box0, top, bottom, ml, mr, skipX;
    private boolean entered, leaving;
    private float downX, downY, downPos;
    private final boolean night;

    Welcome(BaseActivity a, Host host) {
        super(a);
        this.a = a;
        this.host = host;
        d = getResources().getDisplayMetrics().density;
        box0 = 240 * d;
        night = Intro.night(a);
        brand = a.getColor(R.color.brand);
        soft = night ? 0xFFFBE6E0 : 0xFFFFFFFF;
        muted = a.col(R.color.line);
        onAccent = a.col(R.color.on_accent);
        bag = new Bag();
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
        setBackgroundColor(a.col(R.color.bg));
        setClickable(true);

        for (int i = 0; i < PAGES.length; i++) {
            LinearLayout c = a.column();
            TextView t = a.text(PAGES[i][0], 28, R.color.ink, true);
            c.addView(t);
            TextView s = a.text(PAGES[i][1], 16, R.color.muted, false);
            s.setLineSpacing(0, 1.25f);
            c.addView(s, a.lp(MATCH, WRAP, 0, 0, 10, 0, 0));
            ScrollView sc = new ScrollView(a);
            sc.addView(c);
            addView(pages[i + 1] = sc, new LayoutParams(MATCH, MATCH));
        }

        skip = a.text("Skip", 15, R.color.muted, true);
        skip.setGravity(Gravity.CENTER);
        skip.setOnClickListener(v -> go(LAST));
        addView(skip, new LayoutParams(a.dp(72), a.dp(52), Gravity.BOTTOM | Gravity.START));
        next = a.text("Next", 16, R.color.on_accent, true);
        next.setGravity(Gravity.CENTER);
        next.setSingleLine(true);
        next.setOnClickListener(v -> tapNext());
        addView(next, new LayoutParams(a.dp(116), a.dp(52), Gravity.BOTTOM | Gravity.END));

        clock = ValueAnimator.ofFloat(0, 3600).setDuration(3600000);
        clock.setInterpolator(new LinearInterpolator());
        clock.addUpdateListener(x -> {
            time = (float) x.getAnimatedValue();
            if (pos > 0) invalidate();
        });
        apply();
    }

    private static final int MATCH = BaseActivity.MATCH, WRAP = BaseActivity.WRAP;

    @Override protected void onAttachedToWindow() {
        super.onAttachedToWindow();
        if (Compat.animationsOn()) clock.start();
    }

    @Override protected void onDetachedFromWindow() {
        clock.cancel();
        super.onDetachedFromWindow();
    }

    /** Status/nav bar ki jagah chhod kar sab views apni jagah. */
    @Override protected void onLayout(boolean changed, int l, int t, int r, int b) {
        super.onLayout(changed, l, t, r, b);
        if (changed) post(this::place);
    }

    /** Aada rakha ho to laal hissa baayen, text daayen; warna upar-neeche. */
    private boolean wide() { return getWidth() > getHeight(); }

    void place() {
        if (getWidth() == 0) return;
        top = a.edge[1];
        bottom = a.edge[3];
        float spare = (getWidth() - 640 * d) / 2; // tablet par text beech me
        ml = Math.max(24 * d + a.edge[0], spare);
        mr = Math.max(24 * d + a.edge[2], spare);
        int under = (int) bottom + a.dp(92);
        float textLeft = wide() ? panelRight() + 32 * d : ml, textRight = wide() ? 24 * d + a.edge[2] : mr;
        for (int i = 1; i <= LAST; i++) {
            LayoutParams p = (LayoutParams) pages[i].getLayoutParams();
            p.setMargins((int) textLeft, (int) (wide() ? top + 40 * d : panel() + 32 * d), (int) textRight, under);
            pages[i].setLayoutParams(p);
        }
        skipX = textLeft - 16 * d;
        ((LayoutParams) skip.getLayoutParams()).setMargins((int) skipX, 0, 0, (int) bottom + a.dp(24));
        ((LayoutParams) next.getLayoutParams()).setMargins(0, 0, (int) mr, (int) bottom + a.dp(24));
        requestLayout();
        apply();
    }

    float position() { return Math.round(pos); }

    /** Splash gaya: yahan se shuru. */
    void enter(int iconPx) {
        if (entered) return;
        entered = true;
        if (iconPx > 0) box0 = iconPx;
        go(1);
    }

    boolean entered() { return entered; }

    void jump(float p) { entered = true; pos = p; apply(); }

    /** true = back yahin handle ho gaya. */
    boolean back() {
        if (leaving || pos <= 1.01f) return leaving;
        go(Math.max(1, Math.round(pos) - 1));
        return true;
    }

    private void go(int target) {
        if (leaving) return;
        if (mover != null) mover.cancel();
        mover = ValueAnimator.ofFloat(pos, target).setDuration(pos < 1 ? 900 : Math.abs(target - pos) > 1.2f ? 1100 : 620);
        mover.setInterpolator(MOVE);
        mover.addUpdateListener(x -> { pos = (float) x.getAnimatedValue(); apply(); });
        mover.start();
    }

    private void tapNext() {
        if (leaving) return;
        int now = Math.round(pos);
        if (now < LAST) { go(now + 1); return; }
        leaving = true;
        if (mover != null) mover.cancel();
        pos = LAST;
        ValueAnimator v = ValueAnimator.ofFloat(0, 1).setDuration(520);
        v.setInterpolator(MOVE);
        v.addUpdateListener(x -> { fillUp = (float) x.getAnimatedValue(); apply(); });
        v.addListener(new AnimatorListenerAdapter() {
            @Override public void onAnimationEnd(Animator x) { host.done((int) box0); }
        });
        v.start();
    }

    private static float clamp(float v) { return Math.max(0, Math.min(1, v)); }
    private static float mix(float a, float b, float p) { return a + (b - a) * p; }

    /** pos ke hisaab se text aur button. */
    private void apply() {
        for (int i = 1; i <= LAST; i++) {
            float al = clamp(1 - 2 * Math.abs(pos - i)) * clamp(1 - 2.5f * fillUp);
            pages[i].setAlpha(al);
            pages[i].setVisibility(al == 0 ? INVISIBLE : VISIBLE);
            pages[i].setTranslationX((i - pos) * getWidth() * .35f);
        }
        float in = clamp((pos - .5f) * 2) * clamp(1 - 2.5f * fillUp), q = clamp(pos - 2);
        skip.setAlpha(in * clamp(1 - 2 * q));
        skip.setVisibility(skip.getAlpha() == 0 ? INVISIBLE : VISIBLE);
        next.setAlpha(in);
        next.setTranslationY((1 - in) * 40 * d);
        next.setText(Lang.t(q > .5f ? "Shuru karo" : "Next"));
        next.setTextColor(onAccent & 0xFFFFFF | (int) (255 * Math.abs(2 * q - 1)) << 24);
        next.setBackground(a.box(R.color.accent, 14));
        int w = getWidth() == 0 ? a.dp(116) : (int) mix(a.dp(116), getWidth() - ml - mr, q);
        if (next.getLayoutParams().width != w) {
            next.getLayoutParams().width = w;
            next.requestLayout();
        }
        invalidate();
    }

    // ---------------------------------------------------------------- drawing

    private float panel() { return wide() ? getHeight() - bottom - 12 * d : getHeight() * .54f; }
    private float panelRight() { return wide() ? getWidth() * .46f : getWidth(); }

    /** Ek padaav ki poori tasveer: [l,t,r,b,corner, bagX,bagY,bagBox, ringX,ringY,ringR, (x,y,size,angle) x3]. */
    private float[] state(int i) {
        float w = getWidth(), h = getHeight(), pb = panel(), pr = panelRight(), pl = wide() ? a.edge[0] : 0;
        float cx = (pl + pr) / 2, mid = (top + pb) / 2;
        // Chhoti screen par chitra chhota, tablet par bada.
        float u = d * Math.max(.55f, Math.min(1.5f, Math.min((pb - top) / d / 300, (pr - pl) / d / 320)));
        float[] s;
        switch (i) {
            case 0: {
                float y = h / 2;
                cx = w / 2;
                return new float[] {0, 0, w, h, 0, cx, y, box0, cx, y, 40 * d,
                        cx, y, 0, -70, cx, y, 0, 50, cx, y, 0, 80};
            }
            case 1: {
                float y = mid + 28 * u, out = 60 * d;
                return new float[] {wide() ? -out : 0, -out, pr, wide() ? h + out : pb, 44 * d, cx, y, 250 * u, cx, y, 50 * u,
                        cx - 104 * u, y - 62 * u, 66 * u, -13, cx + 88 * u, y - 100 * u, 58 * u, 11, cx + 116 * u, y + 16 * u, 48 * u, -9};
            }
            case 2: {
                float y = pb - 66 * u, ty = mid - 34 * u;
                return new float[] {pl + 24 * d, top + 12 * d, pr - 24 * d, pb, 56 * d, cx, y, 150 * u, cx, ty, 66 * u,
                        cx, ty, 84 * u, 0, cx, y, 0, 60, cx, y, 0, -60};
            }
            default: {
                float D = Math.min(Math.min(pr - pl - 72 * d, pb - top - 12 * d), 440 * d), y = mid + 6 * d, R = D * .35f;
                s = new float[] {cx - D / 2, y - D / 2, cx + D / 2, y + D / 2, D / 2, cx, y, D * .56f, cx, y, R,
                        0, 0, 46 * u, 0, 0, 0, 46 * u, 0, 0, 0, 46 * u, 0};
                for (int k = 0; k < 3; k++) {
                    double g = Math.toRadians(-90 + k * 120 + time * 24);
                    s[11 + k * 4] = cx + R * (float) Math.cos(g);
                    s[12 + k * 4] = y + R * (float) Math.sin(g);
                }
                return s;
            }
        }
    }

    private float[] now() {
        int i = leaving ? LAST : (int) Math.min(LAST - 1, Math.floor(pos));
        float[] x = state(i), y = state(leaving ? 0 : i + 1);
        float p = leaving ? fillUp : pos - i;
        for (int k = 0; k < x.length; k++) x[k] = mix(x[k], y[k], p);
        return x;
    }

    @Override protected void dispatchDraw(Canvas c) {
        float[] s = now();
        stage(c, s); // jaate waqt yahi manch phail kar poori screen ban jaata hai
        dots(c);
        super.dispatchDraw(c);
    }

    private void stage(Canvas c, float[] s) {
        float on = Math.min(1, pos) * (1 - fillUp); // 0 = splash ka rang
        fill.setColor(ActionButton.blend(night ? 0xFF1F1411 : 0xFFFBE6E0, night ? 0xFF3A221B : 0xFFFBE6E0, on));
        c.drawRoundRect(s[0], s[1], s[2], s[3], s[4], s[4], fill);
        float w1 = clamp(1 - Math.abs(pos - 1)), w2 = clamp(1 - 1.6f * Math.abs(pos - 2)) * (1 - fillUp), w3 = clamp(1 - 1.6f * Math.abs(pos - 3)) * (1 - fillUp);
        float turn = time % 2.8f, done = clamp(turn / 1.7f);

        line.setStrokeWidth(5 * d);
        int ring = night ? 0xF5A524 : 0xC8321A;
        float x = s[8], y = s[9], r = s[10];
        if (w2 > 0) { // download ring
            line.setColor(ring | (int) (70 * w2) << 24);
            c.drawCircle(x, y, r, line);
            line.setColor(ring | (int) (255 * w2) << 24);
            c.drawArc(x - r, y - r, x + r, y + r, -90, 360 * done, false, line);
        }
        if (w3 > 0) { // update ke ghoomte teer
            line.setColor(ring | (int) (120 * w3) << 24);
            for (int k = 0; k < 3; k++) c.drawArc(x - r, y - r, x + r, y + r, -90 + k * 120 + time * 24 + 26, 68, false, line);
        }
        for (int k = 2; k >= 0; k--) {
            int o = 11 + k * 4;
            tile(c, k, s[o], s[o + 1] + w1 * 5 * d * (float) Math.sin(time * 1.7f + k * 2), s[o + 2], s[o + 3]);
        }
        float ok = w2 * clamp((turn - 1.7f) / .2f) * clamp((2.8f - turn) / .15f);
        if (ok > 0) {
            float bx = x + r * .7f, by = y + r * .7f, z = 17 * d * ok;
            fill.setColor(0xFF0E7C86);
            c.drawCircle(bx, by, z, fill);
            line.setColor(0xFFFFFFFF);
            line.setStrokeWidth(3.5f * d * ok);
            path.rewind();
            path.moveTo(bx - z * .4f, by);
            path.lineTo(bx - z * .1f, by + z * .32f);
            path.lineTo(bx + z * .42f, by - z * .3f);
            c.drawPath(path, line);
        }
        bag.draw(c, s[5], s[6], s[7], 1, 1, 0);
    }

    /** Namoona app icons: play, chart, tara. */
    private void tile(Canvas c, int k, float x, float y, float z, float angle) {
        if (z < 1) return;
        c.save();
        c.translate(x, y);
        c.rotate(angle);
        c.scale(z / 100, z / 100);
        fill.setColor(soft);
        c.drawRoundRect(-50, -50, 50, 50, 22, 22, fill);
        fill.setColor(brand);
        path.rewind();
        if (k == 0) {
            path.moveTo(-14, -24); path.lineTo(26, 0); path.lineTo(-14, 24); path.close();
        } else if (k == 1) {
            path.addRoundRect(-26, 0, -12, 24, 4, 4, Path.Direction.CW);
            path.addRoundRect(-7, -24, 7, 24, 4, 4, Path.Direction.CW);
            path.addRoundRect(12, -10, 26, 24, 4, 4, Path.Direction.CW);
        } else {
            for (int i = 0; i < 10; i++) {
                double g = Math.PI * (i / 5.0 - .5);
                float q = i % 2 == 0 ? 30 : 13;
                if (i == 0) path.moveTo(q * (float) Math.cos(g), q * (float) Math.sin(g));
                else path.lineTo(q * (float) Math.cos(g), q * (float) Math.sin(g));
            }
            path.close();
        }
        c.drawPath(path, fill);
        c.restore();
    }

    /** Lamba dot ungli ke saath khisakta hai; terms par gayab. */
    private void dots(Canvas c) {
        float al = clamp((pos - .5f) * 2) * clamp(1 - 2 * (pos - 2)) * (1 - fillUp);
        if (al == 0) return;
        float gap = 16 * d, x = (skipX + 72 * d + getWidth() - mr - 116 * d) / 2 - 27 * d, // Skip aur Next ke beech
                 y = getHeight() - bottom - 50 * d, r = 4 * d;
        for (int i = 1; i <= 3; i++) {
            float on = clamp(1 - Math.abs(pos - i)), w = 14 * d * on;
            fill.setColor((on > .5f ? a.col(R.color.accent) : muted) & 0xFFFFFF | (int) (255 * al) << 24);
            c.drawRoundRect(x, y - r, x + 2 * r + w, y + r, r, r, fill);
            x += gap + w;
        }
    }

    // ---------------------------------------------------------------- swipe

    private boolean swiping(MotionEvent e) {
        float dx = e.getX() - downX, dy = e.getY() - downY;
        return !leaving && downPos >= 1 && Math.abs(dx) > ViewConfiguration.get(a).getScaledTouchSlop() && Math.abs(dx) > 1.5f * Math.abs(dy);
    }

    @Override public boolean onInterceptTouchEvent(MotionEvent e) {
        if (e.getActionMasked() == MotionEvent.ACTION_DOWN) { downX = e.getX(); downY = e.getY(); downPos = Math.round(pos); if (pos < 1) downPos = 0; }
        return e.getActionMasked() == MotionEvent.ACTION_MOVE && swiping(e);
    }

    @Override public boolean onTouchEvent(MotionEvent e) {
        if (leaving || downPos < 1) return true;
        float move = Math.max(-1, Math.min(1, (downX - e.getX()) / (getWidth() * .8f)));
        switch (e.getActionMasked()) {
            case MotionEvent.ACTION_MOVE:
                if (mover != null) mover.cancel();
                pos = Math.max(1, Math.min(LAST, downPos + move));
                apply();
                break;
            case MotionEvent.ACTION_UP:
            case MotionEvent.ACTION_CANCEL:
                int to = (int) downPos + (move > .15f ? 1 : move < -.15f ? -1 : 0);
                if (pos != to) go(Math.max(1, Math.min(LAST, to)));
                break;
            default:
        }
        return true;
    }
}
