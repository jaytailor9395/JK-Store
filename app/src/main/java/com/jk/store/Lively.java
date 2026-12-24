package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.SweepGradient;
import android.os.SystemClock;
import android.view.View;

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

    private Lively() {}
}
