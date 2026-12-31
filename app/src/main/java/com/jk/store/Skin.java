package com.jk.store;

import android.annotation.SuppressLint;
import android.content.res.ColorStateList;
import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PixelFormat;
import android.graphics.Rect;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Rangin card, turant on/off button aur lehrati line. Peeche JK bag ki parchhai: yahi JK Store ki apni pehchaan. */
final class Skin {
    static final int[] ON = {R.color.on_accent, R.color.on_1, R.color.on_2, R.color.on_3, R.color.on_4, R.color.on_5};

    /** Gol kone wala rang, kone me bag ki parchhai. */
    static final class Back extends Drawable {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), ink = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path clip = new Path();
        private final float corner, size, right, down;
        private int alpha = 255;

        /** size = bag ki chaudai; right/down = kinare se kitna bahar. Sab px. */
        Back(int tint, int tone, float strength, float corner, float size, float right, float down) {
            p.setColor(tint);
            ink.setColor(ActionButton.blend(tint, tone, strength));
            this.corner = corner;
            this.size = size;
            this.right = right;
            this.down = down;
        }

        @Override public void draw(Canvas c) {
            Rect b = getBounds();
            p.setAlpha(alpha);
            c.drawRoundRect(b.left, b.top, b.right, b.bottom, corner, corner, p);
            clip.rewind();
            clip.addRoundRect(b.left, b.top, b.right, b.bottom, corner, corner, Path.Direction.CW);
            c.save();
            c.clipPath(clip);
            ink.setAlpha(alpha);
            shade(c, b.right - size + right, b.bottom - size + down, size, ink);
            c.restore();
        }

        @Override public void setAlpha(int a) { alpha = a; invalidateSelf(); }
        @Override public void setColorFilter(ColorFilter f) {}
        @Override public int getOpacity() { return PixelFormat.TRANSLUCENT; }
    }

    private static final Path bag = new Path();

    /** Bag ki parchhai s x s ke dabbe me. Sirf UI thread se. */
    static void shade(Canvas c, float x, float y, float s, Paint p) {
        float u = s / 100;
        bag.rewind();
        bag.moveTo(x + 17 * u, y + 35 * u);
        bag.lineTo(x + 83 * u, y + 35 * u);
        bag.lineTo(x + 91 * u, y + 91 * u);
        bag.quadTo(x + 91 * u, y + 98 * u, x + 84 * u, y + 98 * u);
        bag.lineTo(x + 16 * u, y + 98 * u);
        bag.quadTo(x + 9 * u, y + 98 * u, x + 9 * u, y + 91 * u);
        bag.close();
        p.setStyle(Paint.Style.FILL);
        c.drawPath(bag, p);
        bag.rewind(); // handle, thaile ke upar tak: dono ek doosre par na chadhein
        bag.moveTo(x + 33 * u, y + 34 * u);
        bag.lineTo(x + 33 * u, y + 22 * u);
        bag.arcTo(x + 33 * u, y + 5 * u, x + 67 * u, y + 39 * u, 180, 180, false);
        bag.lineTo(x + 67 * u, y + 34 * u);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(9 * u);
        c.drawPath(bag, p);
        p.setStyle(Paint.Style.FILL);
    }

    static RippleDrawable back(BaseActivity a, int tint, int tone, int corner, int bag) {
        GradientDrawable mask = new GradientDrawable();
        mask.setColor(-1);
        mask.setCornerRadius(a.dp(corner));
        boolean night = a.night();
        return new RippleDrawable(ColorStateList.valueOf(0x22808080), new Back(tint, tone, night ? .16f : .13f, a.dp(corner), a.dp(bag), a.dp(bag * .16f), a.dp(bag * .2f)), mask);
    }

    /** Nishan wala chhota chaukor. */
    static View badge(BaseActivity a, int icon, int bg, int fg, int size) {
        ImageView i = new ImageView(a);
        i.setImageResource(icon);
        i.setImageTintList(ColorStateList.valueOf(fg));
        int p = a.dp(size * .25f);
        i.setPadding(p, p, p, p);
        GradientDrawable g = new GradientDrawable();
        g.setColor(bg);
        g.setCornerRadius(a.dp(size * .33f));
        i.setBackground(g);
        return i;
    }

    /** Settings ka ek rangin card. wide: nishan baaju me; tall: beech me khali jagah. Nishan "icon" tag se milta hai. */
    static LinearLayout card(BaseActivity a, int icon, String title, String sub, int tone, boolean wide, int high) {
        int n = tone % BaseActivity.TINT.length, tint = a.getColor(BaseActivity.TINT[n]), ink = a.getColor(BaseActivity.INK[n]);
        LinearLayout c = wide ? a.row() : a.column(), t = a.column();
        c.setBackground(back(a, tint, ink, 26, wide ? 132 : high > 150 ? 150 : 92));
        c.setPadding(a.dp(16), a.dp(16), a.dp(16), a.dp(16));
        c.setMinimumHeight(a.dp(high));
        View b = badge(a, icon, ink, a.getColor(ON[n]), 42);
        b.setTag("icon");
        c.addView(b, a.dp(42), a.dp(42));
        if (!wide) c.addView(new View(a), new LinearLayout.LayoutParams(1, 0, 1));
        TextView h = a.text(title, 17, R.color.ink, true);
        h.setTextColor(ActionButton.blend(ink, a.col(R.color.ink), .3f));
        t.addView(h);
        if (sub != null && !sub.isEmpty()) t.addView(a.text(sub, 13, R.color.ink, false), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 2, 0, 0));
        c.addView(t, wide ? a.lp(0, BaseActivity.WRAP, 1, 14, 0, 30, 0) : a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 12, 0, 0));
        return c;
    }

    /** Ek tap me on/off: on hote hi laal goli, off par naram chaukor. */
    @SuppressLint("ViewConstructor")
    static final class Quick extends LinearLayout {
        private final BaseActivity a;
        private final GradientDrawable g = new GradientDrawable();
        private final ImageView i;
        private final TextView name, state;
        private final String title;
        boolean on;
        private float k;

        Quick(BaseActivity a, int icon, String title, boolean on) {
            super(a);
            this.a = a;
            this.on = on;
            this.title = title;
            k = on ? 1 : 0;
            setGravity(Gravity.CENTER_VERTICAL);
            setMinimumHeight(a.dp(62));
            setPadding(a.dp(16), a.dp(8), a.dp(12), a.dp(8));
            setBackground(new RippleDrawable(ColorStateList.valueOf(0x22808080), g, g));
            i = new ImageView(a);
            i.setImageResource(icon);
            addView(i, a.dp(24), a.dp(24));
            LinearLayout m = a.column();
            m.addView(name = a.text(title, 15, R.color.ink, true));
            m.addView(state = a.text("", 13, R.color.ink, false));
            addView(m, a.lp(0, BaseActivity.WRAP, 1, 12, 0, 0, 0));
            look();
        }

        void set(boolean v) {
            on = v;
            if (!Compat.animationsOn()) { k = v ? 1 : 0; look(); return; }
            android.animation.ValueAnimator x = android.animation.ValueAnimator.ofFloat(k, v ? 1 : 0).setDuration(240);
            x.addUpdateListener(q -> { k = (float) q.getAnimatedValue(); look(); });
            x.start();
        }

        private void look() {
            g.setColor(ActionButton.blend(a.col(R.color.surface), a.col(R.color.accent), k));
            g.setCornerRadius(a.dp(20 + 11 * k));
            int ink = ActionButton.blend(a.col(R.color.ink), a.col(R.color.on_accent), k);
            i.setImageTintList(ColorStateList.valueOf(ink));
            name.setTextColor(ink);
            state.setTextColor(ink);
            state.setText(Lang.t(on ? "On" : "Off"));
            setContentDescription(Lang.t(title) + ", " + Lang.t(on ? "On" : "Off"));
        }

        @Override public void onInitializeAccessibilityNodeInfo(android.view.accessibility.AccessibilityNodeInfo n) {
            super.onInitializeAccessibilityNodeInfo(n);
            n.setClassName("android.widget.Switch");
            n.setCheckable(true);
            n.setChecked(on);
        }
    }

    /** Lehrati line: jitna hua utni lehar, baaki seedhi. Ruka ho to lehar baith jaati hai. */
    @SuppressLint("ViewConstructor")
    static final class Wave extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path w = new Path();
        private final int tone, rest;
        private final float d;
        private float part, shown = -1, swing;
        private boolean run;
        private long last;

        Wave(BaseActivity a, int tone) {
            super(a);
            d = getResources().getDisplayMetrics().density;
            this.tone = tone;
            rest = a.col(R.color.line);
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setStrokeJoin(Paint.Join.ROUND);
            p.setStrokeWidth(4 * d);
        }

        /** part 0..1; run = lehar chalti rahe. */
        void set(float part, boolean run) {
            this.part = Math.max(0, Math.min(1, part));
            this.run = run;
            if (shown < 0) { shown = this.part; swing = 1; }
            last = 0;
            invalidate();
        }

        @Override protected void onMeasure(int a, int b) { setMeasuredDimension(getDefaultSize(0, a), Math.round(16 * d)); }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            boolean move = Compat.animationsOn();
            float dt = last == 0 ? .016f : Math.min(.05f, (now - last) / 1000f), calm = run || part < 1 && part > 0 ? 1 : .0f;
            last = now;
            shown = move ? part + (shown - part) * (float) Math.exp(-dt * 7) : part;
            swing = move ? calm + (swing - calm) * (float) Math.exp(-dt * 5) : calm;
            float l = 3 * d, r = getWidth() - 3 * d, y = getHeight() / 2f, x1 = l + (r - l) * shown, turn = run && move ? now % 100000 / 1000f * 7 : 0;
            p.setColor(rest);
            if (x1 + 9 * d < r) c.drawLine(x1 + 9 * d, y, r, y, p);
            p.setColor(tone);
            w.rewind();
            for (float x = l; ; x += 2 * d) {
                boolean end = x >= x1;
                float q = Math.min(x, x1), edge = Math.min(1, Math.min(q - l, x1 - q) / (10 * d));
                float h = y + (float) Math.sin(q / (4.6f * d) - turn) * 4 * d * swing * Math.max(0, edge);
                if (x == l) w.moveTo(q, h); else w.lineTo(q, h);
                if (end) break;
            }
            if (shown > .004f) c.drawPath(w, p);
            if (move && isShown() && (run || Math.abs(shown - part) > .002f || Math.abs(swing - calm) > .01f)) postInvalidateOnAnimation(); else last = 0;
        }
    }

    private Skin() {}
}
