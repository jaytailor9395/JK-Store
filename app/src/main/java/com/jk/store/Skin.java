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

    // ---------------------------------------------------------------- on/off

    /** Chaudi goli; on = bhari hui. */
    static Drawable track(BaseActivity a) {
        android.graphics.drawable.StateListDrawable l = new android.graphics.drawable.StateListDrawable();
        GradientDrawable on = new GradientDrawable(), off = new GradientDrawable();
        on.setColor(a.col(R.color.accent));
        off.setColor(a.col(R.color.bg));
        off.setStroke(a.dp(2), a.col(R.color.muted));
        for (GradientDrawable g : new GradientDrawable[] {on, off}) { g.setCornerRadius(a.dp(16)); g.setSize(a.dp(54), a.dp(32)); }
        l.addState(new int[] {android.R.attr.state_checked}, on);
        l.addState(new int[0], off);
        l.setEnterFadeDuration(160);
        l.setExitFadeDuration(160);
        return l;
    }

    static Drawable thumb(BaseActivity a) { return new Thumb(a); }

    /** Off me chhoti bindi, on me badi, sahi ke nishan ke saath. */
    private static final class Thumb extends Drawable {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), t = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path tick = new Path();
        private final int on, off;
        private final float d;
        private boolean checked;
        private int alpha = 255;

        Thumb(BaseActivity a) {
            d = a.getResources().getDisplayMetrics().density;
            on = a.col(R.color.on_accent);
            off = a.col(R.color.muted);
            t.setColor(a.col(R.color.accent));
            t.setStyle(Paint.Style.STROKE);
            t.setStrokeWidth(2.2f * d);
            t.setStrokeCap(Paint.Cap.ROUND);
            t.setStrokeJoin(Paint.Join.ROUND);
        }

        @Override public int getIntrinsicWidth() { return Math.round(27 * d); } // do guna = patti ki chaudai
        @Override public int getIntrinsicHeight() { return Math.round(32 * d); }
        @Override public boolean isStateful() { return true; }

        @Override protected boolean onStateChange(int[] s) {
            boolean c = false, e = false;
            for (int x : s) { if (x == android.R.attr.state_checked) c = true; if (x == android.R.attr.state_enabled) e = true; }
            alpha = e ? 255 : 110;
            checked = c;
            invalidateSelf();
            return true;
        }

        @Override public void draw(Canvas c) {
            float x = getBounds().exactCenterX(), y = getBounds().exactCenterY();
            p.setColor(checked ? on : off);
            p.setAlpha(alpha);
            c.drawCircle(x, y, (checked ? 12 : 8) * d, p);
            if (!checked) return;
            tick.rewind();
            tick.moveTo(x - 4.6f * d, y + .2f * d);
            tick.lineTo(x - 1.4f * d, y + 3.4f * d);
            tick.lineTo(x + 4.8f * d, y - 3.4f * d);
            c.drawPath(tick, t);
        }

        @Override public void setAlpha(int a) {}
        @Override public void setColorFilter(ColorFilter f) {}
        @Override public int getOpacity() { return PixelFormat.TRANSLUCENT; }
    }

    // ---------------------------------------------------------------- judi hui goliyan

    /** Ek samooh ki linein: aapas me patli jagah, sirf pehli ke upar aur aakhri ke neeche bade kone. */
    static void seal(BaseActivity a, LinearLayout g) {
        int n = g.getChildCount();
        for (int i = 0; i < n; i++) {
            View v = g.getChildAt(i);
            float t = a.dp(i == 0 ? 26 : 7), b = a.dp(i == n - 1 ? 26 : 7);
            GradientDrawable s = new GradientDrawable();
            s.setColor(a.col(R.color.surface));
            s.setCornerRadii(new float[] {t, t, t, t, b, b, b, b});
            v.setBackground(v.isClickable() ? new RippleDrawable(ColorStateList.valueOf(0x22808080), s, s) : s);
            LinearLayout.LayoutParams p = (LinearLayout.LayoutParams) v.getLayoutParams();
            p.width = BaseActivity.MATCH;
            p.setMargins(0, i == 0 ? 0 : a.dp(3), 0, 0);
            v.setLayoutParams(p);
        }
    }

    /** 2-3 vikalp saamne hi: chuna hua bhari goli. */
    static View options(BaseActivity a, String[] names, int now, java.util.function.IntConsumer pick) {
        LinearLayout r = a.row();
        for (int i = 0; i < names.length; i++) {
            int n = i;
            boolean on = i == now;
            TextView t = a.text(names[i], 14, on ? R.color.on_accent : R.color.ink, true);
            t.setGravity(Gravity.CENTER);
            t.setMaxLines(2);
            t.setPadding(a.dp(6), a.dp(6), a.dp(6), a.dp(6));
            t.setMinHeight(a.dp(46));
            float l = a.dp(on || i == 0 ? 23 : 8), e = a.dp(on || i == names.length - 1 ? 23 : 8);
            GradientDrawable g = new GradientDrawable();
            g.setColor(a.col(on ? R.color.accent : R.color.bg));
            g.setCornerRadii(new float[] {l, l, e, e, e, e, l, l});
            t.setBackground(new RippleDrawable(ColorStateList.valueOf(0x22808080), g, g));
            t.setSelected(on);
            t.setOnClickListener(v -> { if (!on) { a.buzz(v); pick.accept(n); } });
            r.addView(t, a.lp(0, BaseActivity.MATCH, 1, i == 0 ? 0 : 2, 0, i == names.length - 1 ? 0 : 2, 0));
        }
        return r;
    }

    /** Zyada vikalp: neeche se uthta panna. */
    static void sheet(BaseActivity a, String title, String[] names, int now, java.util.function.IntConsumer pick) {
        android.app.Dialog d = new android.app.Dialog(a, android.R.style.Theme_Translucent_NoTitleBar);
        LinearLayout c = a.column();
        GradientDrawable g = new GradientDrawable();
        g.setColor(a.col(R.color.bg));
        float k = a.dp(30);
        g.setCornerRadii(new float[] {k, k, k, k, 0, 0, 0, 0});
        c.setBackground(g);
        c.setClickable(true);
        c.setPadding(a.dp(18), a.dp(10), a.dp(18), a.edge[3] + a.dp(18));
        View grip = new View(a);
        GradientDrawable q = new GradientDrawable();
        q.setColor(a.col(R.color.line));
        q.setCornerRadius(a.dp(3));
        grip.setBackground(q);
        LinearLayout.LayoutParams gp = a.lp(a.dp(40), a.dp(5), 0, 0, 0, 0, 14);
        gp.gravity = Gravity.CENTER_HORIZONTAL;
        c.addView(grip, gp);
        c.addView(a.text(title, 21, R.color.ink, true), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 6, 0, 6, 12));
        LinearLayout all = a.column();
        for (int i = 0; i < names.length; i++) {
            int n = i;
            boolean on = i == now;
            LinearLayout r = a.row();
            r.setMinimumHeight(a.dp(56));
            r.setPadding(a.dp(18), a.dp(8), a.dp(16), a.dp(8));
            r.addView(a.text(names[i], 16, on ? R.color.accent : R.color.ink, true), new LinearLayout.LayoutParams(0, BaseActivity.WRAP, 1));
            if (on) r.addView(badge(a, R.drawable.ic_check, a.col(R.color.accent), a.col(R.color.on_accent), 28), a.dp(28), a.dp(28));
            r.setSelected(on);
            r.setBackground(a.box(on ? R.color.accent_soft : R.color.surface, on ? 28 : 14));
            r.setOnClickListener(v -> { a.buzz(v); d.dismiss(); if (!on) pick.accept(n); });
            all.addView(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 0, 0, 4));
        }
        android.widget.ScrollView s = new android.widget.ScrollView(a);
        s.addView(all);
        c.addView(s, new LinearLayout.LayoutParams(BaseActivity.MATCH, BaseActivity.WRAP, 1));
        android.widget.FrameLayout root = new android.widget.FrameLayout(a);
        root.setPadding(0, a.edge[1] + a.dp(24), 0, 0);
        root.setOnClickListener(v -> d.dismiss());
        int wide = a.getResources().getDisplayMetrics().widthPixels;
        root.addView(c, new android.widget.FrameLayout.LayoutParams(Math.min(wide, a.dp(560)), BaseActivity.WRAP, Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL));
        d.setContentView(root, new android.view.ViewGroup.LayoutParams(BaseActivity.MATCH, BaseActivity.MATCH));
        android.view.Window w = d.getWindow();
        w.setLayout(BaseActivity.MATCH, BaseActivity.MATCH);
        w.addFlags(android.view.WindowManager.LayoutParams.FLAG_DIM_BEHIND | android.view.WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS);
        w.setDimAmount(.5f);
        w.setStatusBarColor(0);
        Compat.noNavScrim(w);
        w.setNavigationBarColor(android.os.Build.VERSION.SDK_INT < 27 ? 0xFF000000 : 0); // purane Android me button hamesha safed
        w.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                | (a.night() || android.os.Build.VERSION.SDK_INT < 27 ? 0 : View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR));
        d.show();
        if (Compat.animationsOn()) {
            c.setTranslationY(a.dp(320));
            c.animate().translationY(0).setDuration(320).setInterpolator(new android.view.animation.PathInterpolator(.2f, .9f, .2f, 1)).start();
        }
    }

    /** Theme ka chhota phone: 0 aadha-aadha, 1 ujala, 2 raat, 3 poora kaala. */
    @SuppressLint("ViewConstructor")
    static final class Mini extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path clip = new Path();
        private final int kind, tone, line;
        private final float d;

        Mini(BaseActivity a, int kind) { super(a); this.kind = kind; tone = a.col(R.color.accent); line = a.col(R.color.muted); d = getResources().getDisplayMetrics().density; }

        private void page(Canvas c, int bg, int card, int ink) {
            float w = getWidth(), h = getHeight();
            p.setStyle(Paint.Style.FILL);
            p.setColor(bg);
            c.drawRect(0, 0, w, h, p);
            p.setColor(ink);
            c.drawRoundRect(w * .14f, h * .11f, w * .56f, h * .16f, 3 * d, 3 * d, p);
            p.setColor(tone);
            c.drawRoundRect(w * .14f, h * .24f, w * .86f, h * .46f, 5 * d, 5 * d, p);
            p.setColor(card);
            c.drawRoundRect(w * .14f, h * .52f, w * .47f, h * .72f, 5 * d, 5 * d, p);
            c.drawRoundRect(w * .53f, h * .52f, w * .86f, h * .72f, 5 * d, 5 * d, p);
            c.drawRoundRect(w * .14f, h * .78f, w * .86f, h * .89f, 5 * d, 5 * d, p);
        }

        @Override protected void onDraw(Canvas c) {
            float w = getWidth(), h = getHeight();
            clip.rewind();
            clip.addRoundRect(0, 0, w, h, 12 * d, 12 * d, Path.Direction.CW);
            c.save();
            c.clipPath(clip);
            if (kind <= 1) page(c, 0xFFFFFFFF, 0xFFEDE6E1, 0xFF3A322D); else page(c, kind == 3 ? 0xFF000000 : 0xFF241E1B, kind == 3 ? 0xFF1C1917 : 0xFF3B322D, 0xFFF1E8E3);
            if (kind == 0) { // phone ke hisaab se: tirchha aadha
                clip.rewind();
                clip.moveTo(w, 0);
                clip.lineTo(w, h);
                clip.lineTo(0, h);
                clip.close();
                c.clipPath(clip);
                page(c, 0xFF241E1B, 0xFF3B322D, 0xFFF1E8E3);
            }
            c.restore();
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(d);
            p.setColor(line);
            p.setAlpha(110);
            c.drawRoundRect(d / 2, d / 2, w - d / 2, h - d / 2, 12 * d, 12 * d, p);
            p.setAlpha(255);
        }
    }

    // ---------------------------------------------------------------- har line ka nishan

    private static final java.util.Map<String, Integer> ICON = new java.util.HashMap<>();
    private static void icons(int icon, String... titles) { for (String t : titles) ICON.put(t, icon); }

    static {
        icons(R.drawable.ic_update, "Auto update", "Naya version aane par", "Automatic par wapas jao");
        icons(R.drawable.ic_moon, "Auto update ka samay", "Shaant samay");
        icons(R.drawable.ic_clock, "Naya version kab dekhe", "Na chali apps ki yaad", "India ka samay (server se)", "Aaram ki yaad");
        icons(R.drawable.ic_test, "Beta tester club", "Tareekh daal kar dekho");
        icons(R.drawable.ic_search, "Abhi naya version dekho");
        icons(R.drawable.ic_info, "Version", InfoActivity.ABOUT);
        icons(R.drawable.ic_patch, "Patch");
        icons(R.drawable.ic_down, "Saare download", "Neeche khinchne par kya aaye", "Dost se aayi app lagao");
        icons(R.drawable.ic_list, "Ek saath kitne download", "2031 tak ki saari tareekhein");
        icons(R.drawable.ic_c_game, "Game mode ki jaanch", "Game Zone");
        icons(R.drawable.ic_leaf, "Data saver");
        icons(R.drawable.ic_wifi, "Download sirf Wi-Fi par");
        icons(R.drawable.ic_clean, "Cache saaf karo", "Sab reset karo");
        icons(R.drawable.ic_bell, "Notifications");
        icons(R.drawable.ic_apps, "Nayi app aane par");
        icons(R.drawable.ic_check, "Update ho jaane par");
        icons(R.drawable.ic_channel, "JK Channel ka message", "JK Channel");
        icons(R.drawable.ic_sun, "Subah ek hi khabar", "Namaste card");
        icons(R.drawable.ic_globe, "Bhasha");
        icons(R.drawable.ic_text, "Akshar ka size", "Font");
        icons(R.drawable.ic_mic, "Bol kar search ki bhasha");
        icons(R.drawable.ic_person, "Aasan mode");
        icons(R.drawable.ic_star, "Upar ke gol nishan", "Rate us", InfoActivity.NEWS);
        icons(R.drawable.ic_reels, "Reels", "Chhota player");
        icons(R.drawable.ic_mood, "Mood", "Bachchon ka mode");
        icons(R.drawable.ic_pack, "App pack");
        icons(R.drawable.ic_trophy, "Meri top 5");
        icons(R.drawable.ic_shield, "APK check", InfoActivity.PRIVACY);
        icons(R.drawable.ic_soon, "Aane wali", "App ka tour", "Splash dobara dekho");
        icons(R.drawable.ic_cloud, "Mausam");
        icons(R.drawable.ic_cats, "Sheeshe jaisa header", "JK Store widget lagao");
        icons(R.drawable.ic_vibrate, "Jhukane par 3D banner", "Halka vibration");
        icons(R.drawable.ic_c_play, "Trailer khud chale");
        icons(R.drawable.ic_paint, "App ke rang ka page");
        icons(R.drawable.ic_loud, "Awaazein");
        icons(R.drawable.ic_heart, "Tumhare liye");
        icons(R.drawable.ic_pulse, "Animation kam karo", "Rozana nazar");
        icons(R.drawable.ic_lock, "App lock");
        icons(R.drawable.ic_poster, "Screenshot allow karo");
        icons(R.drawable.ic_finger, "Install se pehle fingerprint");
        icons(R.drawable.ic_hide, "Chhupi hui apps");
        icons(R.drawable.ic_help, InfoActivity.HELP);
        icons(R.drawable.ic_log, InfoActivity.REPORT, InfoActivity.TERMS, "Log rakho", "Score ke niyam");
        icons(R.drawable.ic_c_chat, InfoActivity.COMMUNITY);
        icons(R.drawable.ic_share, "JK Store share karo");
        icons(R.drawable.ic_fest, "Tahevar ki design");
        icons(R.drawable.ic_patch, "Safe cheezein khud theek karo");
    }

    static int icon(String title) { Integer i = ICON.get(title); return i == null ? R.drawable.ic_settings : i; }

    private Skin() {}
}
