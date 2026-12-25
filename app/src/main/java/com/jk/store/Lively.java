package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.SweepGradient;
import android.os.SystemClock;
import android.view.View;
import android.widget.FrameLayout;

/** My apps ke chhote jeevant hisse: version ka safar, icon ke gird ghoomti roshni, aur tick wala dabba. */
final class Lively {
    private static float mix(float a, float b, float p) { return a + (b - a) * p; }
    private static float clamp(float v) { return Math.max(0, Math.min(1, v)); }

    /** 1.0 ··· 2.0: bindiyan purane se naye tak behti hain aur naya version chamakta hai. done = update ho chuka. */
    @SuppressLint("ViewConstructor")
    static final class VersionFlow extends View {
        private final String old, now;
        private final boolean done;
        private final float d, gap, w0, w1;
        private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG), text = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path tick = new Path();
        private final int accent, soft, on, muted, dull;

        VersionFlow(BaseActivity a, String old, String now, boolean done) {
            super(a);
            this.old = old;
            this.now = now;
            this.done = done;
            d = getResources().getDisplayMetrics().density;
            accent = a.col(R.color.accent);
            soft = a.col(R.color.accent_soft);
            on = a.col(R.color.on_accent);
            muted = a.col(R.color.muted);
            dull = a.col(R.color.line);
            text.setTypeface(BaseActivity.BOLD);
            text.setTextSize(13 * getResources().getDisplayMetrics().scaledDensity);
            text.setTextAlign(Paint.Align.CENTER);
            line.setStyle(Paint.Style.STROKE);
            line.setStrokeWidth(2 * d);
            line.setStrokeCap(Paint.Cap.ROUND);
            line.setStrokeJoin(Paint.Join.ROUND);
            gap = 46 * d;
            w0 = text.measureText(old) + 22 * d;
            w1 = text.measureText(now) + (done ? 40 : 22) * d;
            setContentDescription(Lang.f(done ? "Version %s se %s ho gaya" : "Version %s se %s", old, now));
        }

        @Override protected void onMeasure(int w, int h) {
            setMeasuredDimension(resolveSize((int) (w0 + gap + w1 + 4 * d), w), (int) (text.getTextSize() + 18 * d));
        }

        @Override protected void onDraw(Canvas c) {
            boolean live = !done && Compat.animationsOn();
            float t = live ? SystemClock.uptimeMillis() % 2400 / 2400f : 0, h = getHeight(), cy = h / 2, r = h / 2 - 2 * d;
            float base = cy - (text.ascent() + text.descent()) / 2;
            fill.setColor(dull);
            c.drawRoundRect(0, cy - r, w0, cy + r, r, r, fill);
            text.setColor(muted);
            c.drawText(old, w0 / 2, base, text);

            float a = w0 + 8 * d, b = w0 + gap - 8 * d;
            for (int i = 0; i < 3; i++) {
                float q = live ? t * 1.7f - i * .16f : .5f + (i - 1) * .32f;
                if (q <= 0 || q >= 1) continue;
                fill.setColor(accent);
                fill.setAlpha((int) (255 * (live ? Math.sin(Math.PI * q) : done ? .5f : .8f)));
                c.drawCircle(mix(a, b, q), cy, (2.2f + (live ? 1.2f * q : 0)) * d, fill);
            }
            float hit = live ? (float) Math.sin(Math.PI * clamp((t - .52f) / .4f)) : done ? 1 : 0;
            float x = w0 + gap, s = 1 + (live ? .07f * hit : 0);
            c.save();
            c.scale(s, s, x + w1 / 2, cy);
            fill.setColor(ActionButton.blend(soft, accent, hit));
            c.drawRoundRect(x, cy - r, x + w1, cy + r, r, r, fill);
            text.setColor(ActionButton.blend(accent, on, hit));
            c.drawText(now, x + w1 / 2 + (done ? 9 * d : 0), base, text);
            if (done) {
                line.setColor(on);
                tick.rewind();
                tick.moveTo(x + 11 * d, cy);
                tick.lineTo(x + 14.5f * d, cy + 3.5f * d);
                tick.lineTo(x + 21 * d, cy - 4 * d);
                c.drawPath(tick, line);
            }
            c.restore();
            if (live && isShown()) postInvalidateOnAnimation();
        }
    }

    /** Update wali app ke icon ke gird ghoomti roshni. */
    @SuppressLint("ViewConstructor")
    static final class Halo extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Matrix turn = new Matrix();
        private final int accent, soft;
        private SweepGradient light;
        private final float d, round;

        Halo(BaseActivity a, float round) {
            super(a);
            this.round = round;
            d = getResources().getDisplayMetrics().density;
            accent = a.col(R.color.accent);
            soft = a.col(R.color.accent_soft);
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(3 * d);
        }

        @Override protected void onSizeChanged(int w, int h, int ow, int oh) {
            light = new SweepGradient(w / 2f, h / 2f, new int[] {soft, accent, soft, soft}, new float[] {0, .22f, .5f, 1});
        }

        @Override protected void onDraw(Canvas c) {
            boolean live = Compat.animationsOn();
            turn.setRotate(live ? SystemClock.uptimeMillis() % 2600 / 2600f * 360 : -90, getWidth() / 2f, getHeight() / 2f);
            light.setLocalMatrix(turn);
            p.setShader(light);
            float m = 2 * d, w = getWidth(), r = (w - 2 * m) * round;
            c.drawRoundRect(m, m, w - m, getHeight() - m, r, r, p);
            if (live && isShown()) postInvalidateOnAnimation();
        }
    }

    /** Tick apne aap likhta hua dabba. */
    @SuppressLint("ViewConstructor")
    static final class TickBox extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path path = new Path();
        private final float d;
        private final int accent, on, muted;
        private boolean checked;
        private float k;
        private long last;

        TickBox(BaseActivity a, boolean checked) {
            super(a);
            this.checked = checked;
            k = checked ? 1 : 0;
            d = getResources().getDisplayMetrics().density;
            accent = a.col(R.color.accent);
            on = a.col(R.color.on_accent);
            muted = a.col(R.color.muted);
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setStrokeJoin(Paint.Join.ROUND);
        }

        void set(boolean v) {
            checked = v;
            last = 0;
            invalidate();
        }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            float dt = last == 0 ? .016f : Math.min(.05f, (now - last) / 1000f), to = checked ? 1 : 0;
            last = now;
            k = Compat.animationsOn() ? to + (k - to) * (float) Math.exp(-dt * 14) : to;
            if (Math.abs(k - to) < .004f) k = to;
            float cx = getWidth() / 2f, cy = getHeight() / 2f, s = 11 * d * (1 + .12f * (float) Math.sin(Math.PI * k));
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(2 * d);
            p.setColor(ActionButton.blend(muted, accent, k));
            c.drawRoundRect(cx - s, cy - s, cx + s, cy + s, 7 * d, 7 * d, p);
            if (k > 0) {
                p.setStyle(Paint.Style.FILL);
                p.setAlpha((int) (255 * k));
                c.drawRoundRect(cx - s, cy - s, cx + s, cy + s, 7 * d, 7 * d, p);
                p.setStyle(Paint.Style.STROKE);
                p.setStrokeWidth(2.4f * d);
                p.setColor(on);
                float a = clamp(k / .4f), b = clamp((k - .4f) / .6f);
                path.rewind();
                path.moveTo(cx - 5 * d, cy + .5f * d);
                path.lineTo(cx + mix(-5, -1.3f, a) * d, cy + mix(.5f, 4.2f, a) * d);
                if (b > 0) path.lineTo(cx + mix(-1.3f, 5.5f, b) * d, cy + mix(4.2f, -4, b) * d);
                c.drawPath(path, p);
            }
            if (k != to) postInvalidateOnAnimation(); else last = 0;
        }
    }

    /** Andar ka icon halke se tairta hai, thodi der baad thehar jaata hai (battery bache). */
    @SuppressLint("ViewConstructor")
    static final class Bob extends FrameLayout {
        private long born;
        private final float d;
        Bob(BaseActivity a, View v) { super(a); d = getResources().getDisplayMetrics().density; addView(v, BaseActivity.MATCH, BaseActivity.MATCH); setClipChildren(false); }

        @Override protected void dispatchDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = (now - born) / 1000f, k = clamp((9 - t) / 3);
            if (!Compat.animationsOn() || k == 0) { super.dispatchDraw(c); return; }
            c.save();
            c.translate(0, (float) Math.sin(t * 2.1f) * 4 * d * k);
            c.rotate((float) Math.sin(t * 1.4f) * 2.2f * k, getWidth() / 2f, getHeight() / 2f);
            super.dispatchDraw(c);
            c.restore();
            if (isShown()) postInvalidateOnAnimation();
        }
    }

    /** Category card ka jeevant khaana: us category ki apps baari-baari palat kar aati hain. */
    @SuppressLint("ViewConstructor")
    static final class Flip extends FrameLayout {
        private static final int EVERY = 2600, TURN = 520;
        private final int shift;
        Flip(BaseActivity a, java.util.List<View> icons, int shift) {
            super(a);
            this.shift = shift;
            for (View v : icons) addView(v, BaseActivity.MATCH, BaseActivity.MATCH);
        }

        @Override protected void dispatchDraw(Canvas c) {
            int n = getChildCount();
            if (n == 0) return;
            long now = SystemClock.uptimeMillis() + shift;
            if (n == 1 || !Compat.animationsOn()) { drawChild(c, getChildAt(0), getDrawingTime()); return; }
            int k = (int) (now / EVERY % n), at = (int) (now % EVERY);
            float q = at < TURN ? at / (float) TURN : 1, w = getWidth(), h = getHeight();
            boolean old = q < .5f;
            float s = (float) Math.abs(Math.cos(Math.PI * q)), pop = 1 + .08f * (float) Math.sin(Math.PI * q);
            c.save();
            c.scale(q < 1 ? Math.max(.02f, s) : 1, pop, w / 2, h / 2);
            drawChild(c, getChildAt(old ? (k + n - 1) % n : k), getDrawingTime());
            c.restore();
            if (!isShown()) return;
            if (q < 1) postInvalidateOnAnimation(); else postInvalidateDelayed(EVERY - at);
        }
    }

    /** Save karne ka dil: dabate hi bharta aur dhadakta hai. */
    @SuppressLint("ViewConstructor")
    static final class Heart extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path path = new Path();
        private final float d;
        private final int accent, ink;
        private boolean on;
        private long hit;

        Heart(BaseActivity a, boolean on) {
            super(a);
            this.on = on;
            d = getResources().getDisplayMetrics().density;
            accent = a.col(R.color.accent);
            ink = a.col(R.color.ink);
            p.setStrokeJoin(Paint.Join.ROUND);
            p.setStrokeWidth(2 * d);
            path.moveTo(0, 9);
            path.cubicTo(-14, 0, -9, -11, 0, -4.5f);
            path.cubicTo(9, -11, 14, 0, 0, 9);
            path.close();
            say();
        }

        private void say() { setContentDescription(Lang.t(on ? "Save se hatao" : "Save karo")); }
        void set(boolean v) { on = v; hit = SystemClock.uptimeMillis(); say(); invalidate(); }

        @Override protected void onDraw(Canvas c) {
            float t = Compat.animationsOn() ? clamp((SystemClock.uptimeMillis() - hit) / 480f) : 1;
            float s = d * (1 + .38f * (float) (Math.sin(Math.PI * Math.min(1, t * 1.6f)) * (1 - t)));
            c.save();
            c.translate(getWidth() / 2f, getHeight() / 2f);
            c.scale(s, s);
            p.setStrokeWidth(2);
            p.setStyle(Paint.Style.STROKE);
            p.setColor(on ? accent : ink);
            c.drawPath(path, p);
            float k = on ? clamp(t * 1.8f) : 1 - clamp(t * 2);
            if (k > 0) {
                c.save();
                c.scale(k, k);
                p.setStyle(Paint.Style.FILL_AND_STROKE);
                p.setColor(accent);
                c.drawPath(path, p);
                c.restore();
            }
            if (on && t < 1) { // chhoti kiranein
                p.setStyle(Paint.Style.FILL);
                p.setAlpha((int) (255 * (1 - t)));
                for (int i = 0; i < 6; i++) {
                    double q = i * Math.PI / 3 + .5;
                    c.drawCircle((float) Math.cos(q) * (11 + 9 * t), (float) Math.sin(q) * (11 + 9 * t), 1.8f * (1 - t) + .4f, p);
                }
            }
            c.restore();
            if (t < 1) postInvalidateOnAnimation();
        }
    }

    /** Install poora: button se rang-birange tukde uchhalte hain. */
    @SuppressLint("ViewConstructor")
    static final class Party extends View {
        private static final int LONG = 1500, N = 46;
        private static final int[] C = {0xFFC8321A, 0xFFFF671F, 0xFF1B7447, 0xFF1F5FBF, 0xFFF2B705, 0xFF7A3B9E};
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final float x, y, d;
        private final float[] r = new float[N * 5];
        private long born;

        Party(BaseActivity a, float x, float y) {
            super(a);
            this.x = x;
            this.y = y;
            d = getResources().getDisplayMetrics().density;
            java.util.Random q = new java.util.Random();
            for (int i = 0; i < r.length; i++) r[i] = q.nextFloat();
            setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);
        }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = (now - born) / (float) LONG;
            if (t >= 1) { post(() -> { android.view.ViewGroup v = (android.view.ViewGroup) getParent(); if (v != null) v.removeView(this); }); return; }
            float s = t * LONG / 1000f;
            for (int i = 0; i < N; i++) {
                double q = -Math.PI / 2 + (r[i * 5] - .5) * 2.5;
                float v = (210 + 330 * r[i * 5 + 1]) * d, slow = (1 - (float) Math.exp(-2.2f * s)) / 2.2f;
                float px = x + (float) Math.cos(q) * v * slow, py = y + (float) Math.sin(q) * v * slow + 330 * d * s * s;
                p.setColor(C[i % C.length]);
                p.setAlpha((int) (255 * clamp((1 - t) * 3)));
                float z = (4 + 4 * r[i * 5 + 2]) * d;
                c.save();
                c.translate(px, py);
                c.rotate(r[i * 5 + 3] * 360 + s * (r[i * 5 + 4] - .5f) * 1100);
                c.scale(1, (float) Math.cos(s * (6 + 8 * r[i * 5 + 4])));
                if (i % 3 == 0) c.drawCircle(0, 0, z * .55f, p); else c.drawRect(-z / 2, -z * .32f, z / 2, z * .32f, p);
                c.restore();
            }
            postInvalidateOnAnimation();
        }
    }

    /** Top 10 ka bada khokhla number. */
    @SuppressLint("ViewConstructor")
    static final class Rank extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final String n;
        private final float d;
        private final int bg, ink;
        Rank(BaseActivity a, int n) {
            super(a);
            this.n = String.valueOf(n);
            d = getResources().getDisplayMetrics().density;
            bg = a.col(R.color.bg);
            ink = a.col(n <= 3 ? R.color.accent : R.color.muted);
            p.setTypeface(android.graphics.Typeface.create("sans-serif-black", android.graphics.Typeface.NORMAL));
            p.setTextSize(92 * d);
            p.setStrokeWidth(3 * d);
            p.setStrokeJoin(Paint.Join.ROUND);
            p.setLetterSpacing(-.08f);
        }
        int wide() { return (int) (p.measureText(n) + 4 * d); }
        @Override protected void onDraw(Canvas c) {
            float y = getHeight() - 3 * d;
            p.setStyle(Paint.Style.FILL_AND_STROKE);
            p.setColor(ink);
            c.drawText(n, 2 * d, y, p);
            p.setStyle(Paint.Style.FILL);
            p.setColor(bg);
            c.drawText(n, 2 * d, y, p);
        }
    }

    /** Kaun kitni jagah: ek hi patti me sab apps, khulte waqt bharti hui. */
    @SuppressLint("ViewConstructor")
    static final class Share extends View {
        private final long[] part;
        private final int[] tone;
        private long sum, born;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path clip = new Path();
        private final float d;
        Share(BaseActivity a, long[] part, int[] tone) {
            super(a);
            this.part = part;
            this.tone = tone;
            d = getResources().getDisplayMetrics().density;
            for (long v : part) sum += v;
        }
        void set(long[] v) {
            sum = 0;
            for (int i = 0; i < part.length; i++) sum += part[i] = v[i];
            invalidate();
        }
        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = Compat.animationsOn() ? clamp((now - born) / 800f) : 1, e = 1 - (1 - t) * (1 - t) * (1 - t), w = getWidth(), h = getHeight(), x = 0;
            clip.rewind();
            clip.addRoundRect(0, 0, w, h, h / 2, h / 2, Path.Direction.CW);
            c.clipPath(clip);
            p.setColor(0x22808080);
            c.drawRect(0, 0, w, h, p);
            for (int i = 0; i < part.length && sum > 0; i++) {
                float z = w * e * part[i] / sum;
                p.setColor(tone[i]);
                c.drawRect(x, 0, Math.max(x + 1, x + z - 2 * d), h, p);
                x += z;
            }
            if (t < 1) postInvalidateOnAnimation();
        }
    }

    /** Timeline ki khadi lakeer aur bindu. */
    @SuppressLint("ViewConstructor")
    static final class Rail extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final boolean first, end;
        private final int accent, line;
        private final float d;
        Rail(BaseActivity a, boolean first, boolean end) {
            super(a);
            this.first = first;
            this.end = end;
            accent = a.col(R.color.accent);
            line = a.col(R.color.line);
            d = getResources().getDisplayMetrics().density;
        }
        @Override protected void onDraw(Canvas c) {
            float x = getWidth() / 2f, y = 12 * d;
            p.setStrokeWidth(2 * d);
            p.setColor(line);
            if (!first) c.drawLine(x, 0, x, y, p);
            if (!end) c.drawLine(x, y, x, getHeight(), p);
            p.setColor(first ? accent : line);
            c.drawCircle(x, y, (first ? 6 : 5) * d, p);
        }
    }

    /** Kinare kate hue gole me tick, jo khud likha jaata hai: JK Verified. */
    @SuppressLint("ViewConstructor")
    static final class Seal extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path path = new Path();
        private final int tone;
        private long born;
        Seal(BaseActivity a) { super(a); tone = a.getColor(R.color.accent_1); p.setStrokeCap(Paint.Cap.ROUND); p.setStrokeJoin(Paint.Join.ROUND); setContentDescription("JK Verified"); }
        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = Compat.animationsOn() ? clamp((now - born - 350) / 520f) : 1, u = getWidth() / 24f;
            c.translate(getWidth() / 2f, getHeight() / 2f);
            path.rewind();
            for (int i = 0; i <= 96; i++) {
                double q = i * Math.PI / 48;
                float r = (10 + .9f * (float) Math.cos(8 * q)) * u;
                if (i == 0) path.moveTo(r, 0); else path.lineTo(r * (float) Math.cos(q), r * (float) Math.sin(q));
            }
            p.setStyle(Paint.Style.FILL);
            p.setColor(tone);
            c.drawPath(path, p);
            float a = clamp(t / .4f), b = clamp((t - .4f) / .6f);
            path.rewind();
            path.moveTo(-4.2f * u, .3f * u);
            path.lineTo(mix(-4.2f, -1.2f, a) * u, mix(.3f, 3.3f, a) * u);
            if (b > 0) path.lineTo(mix(-1.2f, 4.4f, b) * u, mix(3.3f, -3, b) * u);
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(2.2f * u);
            p.setColor(0xFFFFFFFF);
            if (t > 0) c.drawPath(path, p);
            if (t < 1) postInvalidateOnAnimation();
        }
    }

    /** QR: khaane beech se bahar ki taraf khilte hain. Hamesha safed par kaala, taaki har camera padh le. */
    @SuppressLint("ViewConstructor")
    static final class Code extends View {
        private final boolean[][] m;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private long born;
        Code(BaseActivity a, String link) { super(a); m = Qr.make(link); setContentDescription("QR code"); }
        @Override protected void onDraw(Canvas c) {
            p.setColor(0xFFFFFFFF);
            c.drawRect(0, 0, getWidth(), getHeight(), p);
            if (m == null) return;
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = Compat.animationsOn() ? (now - born - 220) / 700f : 1, n = m.length;
            int s = (int) (getWidth() / (n + 8)), o = (int) ((getWidth() - s * n) / 2);
            p.setColor(0xFF1D1917);
            p.setAntiAlias(false);
            for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
                if (!m[y][x]) continue;
                float far = (float) Math.hypot(x - n / 2, y - n / 2) / (n * .72f), k = t >= 1 ? 1 : clamp((t - far * .7f) / .3f);
                if (k <= 0) continue;
                float g = s * (1 - k) / 2;
                c.drawRect(o + x * s + g, o + y * s + g, o + (x + 1) * s - g, o + (y + 1) * s - g, p);
            }
            if (t < 1) postInvalidateOnAnimation();
        }
    }

    private Lively() {}
}
