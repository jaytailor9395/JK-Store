package com.jk.store;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Rect;
import android.os.SystemClock;
import android.view.View;

/**
 * Version + "Made in India": kolam (rangoli) ki do lakeerein khulti hain, phir wahi lakeerein tirange ke
 * upar aur neeche ke kinare ban jaati hain aur jhanda hawa me lehrata hai.
 */
final class MadeInIndia {
    private static final int LOOPS = 7, N = LOOPS * 12;
    private static final int SAFFRON = 0xFFFF671F, WHITE = 0xFFFFFFFF, GREEN = 0xFF046A38, NAVY = 0xFF06038D;
    private final Paint line = new Paint(Paint.ANTI_ALIAS_FLAG), fill = new Paint(Paint.ANTI_ALIAS_FLAG),
            text = new Paint(Paint.ANTI_ALIAS_FLAG), shade = new Paint();
    private final Path path = new Path();
    private final float d, sp, half, fw, fh;
    private final int ink, dotA, dotB;
    private final boolean onRed;

    MadeInIndia(Context c, int ink, boolean onRed) {
        this.ink = ink;
        this.onRed = onRed;
        dotA = onRed ? 0xFFFFC27A : 0xFFE8821E;
        dotB = onRed ? 0xFF9BE8A8 : 0xFF2E9B4B;
        d = c.getResources().getDisplayMetrics().density;
        sp = c.getResources().getDisplayMetrics().scaledDensity;
        half = LOOPS * 9 * d;
        fw = 78 * d; // 3:2
        fh = 52 * d;
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
        text.setTextAlign(Paint.Align.CENTER);
    }

    /** Beech me bada, kinaron par chhota. */
    private float swell(float x) { return (10 - 6 * Math.abs(x) / half) * d; }
    private static float clamp(float v) { return Math.max(0, Math.min(1, v)); }
    private static float mix(float a, float b, float p) { return a + (b - a) * p; }

    /** u = 0 dande par, 1 khule sire par; danda hilta nahi, sira sabse zyada. */
    private float wave(float u, float t) {
        return ((float) Math.sin(u * 7.2f - t * 4.6f) * 3.6f + (float) Math.sin(u * 12.5f - t * 7.1f + 1) * 1.1f) * d * (float) Math.pow(u, .7f);
    }

    float height() { return 98 * d + 28 * sp; }

    /** bottom = sabse neeche ki line; grow = kolam kitna khula; flag = kitna jhanda bana; t = second. */
    void draw(Canvas c, float cx, float bottom, float grow, float flag, float t, float alpha) {
        if (alpha <= 0 || grow <= 0) return;
        float words = clamp(grow * 2 - 1);
        text.setColor(ink);
        text.setTypeface(BaseActivity.BOLD);
        text.setTextSize(15 * sp);
        text.setLetterSpacing(.04f);
        text.setAlpha((int) (255 * alpha * words));
        c.drawText("Made in India", cx, bottom - 4 * d + (1 - words) * 8 * d, text);
        text.setTextSize(13 * sp);
        text.setLetterSpacing(0);
        text.setAlpha((int) (235 * alpha * words));
        float mid = bottom - 15 * sp - 14 * d - fh / 2 - 4 * d;
        c.drawText("Version " + BuildConfig.VERSION_NAME, cx, mid - mix(20 * d, fh / 2 + 14 * d, flag) - (1 - words) * 8 * d, text);

        c.save();
        c.translate(cx, mid);
        float open = half * (1 - (1 - grow) * (1 - grow));
        float solid = clamp((flag - .45f) / .45f);
        if (solid > 0) cloth(c, t, solid * alpha);
        c.save();
        if (flag == 0) c.clipRect(-open - d, -14 * d, open + d, 14 * d);
        line.setColor(ink);
        line.setStrokeWidth(mix(1.8f, onRed ? 1.2f : .7f, flag) * d);
        line.setAlpha((int) (255 * alpha * mix(1, onRed ? .9f : .35f, solid)));
        for (int side = -1; side <= 1; side += 2) { // do lakeerein: pehle phande, phir jhande ke kinare
            path.rewind();
            for (int i = 0; i <= N; i++) {
                float u = i / (float) N, x0 = -half + i * 1.5f * d;
                float x = mix(x0, (u - .5f) * fw, flag);
                float y = mix(side * swell(x0) * (float) Math.sin(Math.PI * i / 12), side * fh / 2 + wave(u, t), flag);
                if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
            }
            c.drawPath(path, line);
        }
        c.restore();
        for (int i = 0; i < LOOPS && solid < 1; i++) { // bindiyan beech me simat kar chakra ban jaati hain
            float x = -half + (i + .5f) * 18 * d, z = clamp((open - Math.abs(x)) / (12 * d));
            fill.setColor(i < 2 ? dotA : i > LOOPS - 3 ? dotB : ink);
            fill.setAlpha((int) (255 * alpha * (1 - solid)));
            c.drawCircle(mix(x, 0, flag), wave(.5f, t) * flag, z * Math.max(1.9f * d, swell(x) * .26f), fill);
        }
        if (flag > 0) { // danda neeche se upar uthta hai
            float px = -fw / 2 - 1.6f * d, top = -fh / 2 - 6 * d, low = fh / 2 + 10 * d;
            line.setStrokeWidth(2.4f * d);
            line.setAlpha((int) (255 * alpha * clamp(flag * 1.6f)));
            c.drawLine(px, low, px, mix(low, top, clamp(flag * 1.3f)), line);
            fill.setColor(ink);
            fill.setAlpha((int) (255 * alpha * solid));
            c.drawCircle(px, top - d, 2.4f * d, fill);
        }
        c.restore();
    }

    private void cloth(Canvas c, float t, float a) {
        int[] col = {SAFFRON, WHITE, GREEN};
        float third = fh / 3;
        for (int s = 0; s < 3; s++) {
            path.rewind();
            for (int i = 0; i <= 26; i++) {
                float u = i / 26f, y = -fh / 2 + s * third + wave(u, t);
                if (i == 0) path.moveTo(-fw / 2, y); else path.lineTo((u - .5f) * fw, y);
            }
            for (int i = 26; i >= 0; i--) path.lineTo((i / 26f - .5f) * fw, -fh / 2 + (s + 1) * third + wave(i / 26f, t) + (s < 2 ? .5f * d : 0));
            path.close();
            fill.setColor(col[s]);
            fill.setAlpha((int) (255 * a));
            c.drawPath(path, fill);
        }
        float cy = wave(.5f, t), tilt = (wave(.6f, t) - wave(.4f, t)) / (.2f * fw), r = third * .46f; // Ashok Chakra, 24 aare
        c.save();
        c.translate(0, cy);
        c.skew(0, tilt);
        line.setColor(NAVY);
        line.setAlpha((int) (255 * a));
        line.setStrokeWidth(1.1f * d);
        c.drawCircle(0, 0, r, line);
        line.setStrokeWidth(.42f * d);
        for (int i = 0; i < 24; i++) {
            double q = i * Math.PI / 12;
            c.drawLine(0, 0, (float) Math.cos(q) * r, (float) Math.sin(q) * r, line);
        }
        fill.setColor(NAVY);
        fill.setAlpha((int) (255 * a));
        c.drawCircle(0, 0, r * .2f, fill);
        c.restore();
        for (int i = 0; i < 39; i++) { // kapde ki tah: dhalaan ke hisaab se halki chhaya aur chamak
            float u = i / 39f, v = (i + 1) / 39f, y0 = wave(u, t), y1 = wave(v, t), slope = (y1 - y0) / (fw / 39);
            shade.setColor(slope > 0 ? 0xFF000000 : 0xFFFFFFFF);
            shade.setAlpha((int) (Math.min(.26f, Math.abs(slope) * (slope > 0 ? .5f : .38f)) * 255 * a));
            float x0 = Math.round((u - .5f) * fw), x1 = Math.round((v - .5f) * fw);
            path.rewind();
            path.moveTo(x0, y0 - fh / 2);
            path.lineTo(x1, y1 - fh / 2);
            path.lineTo(x1, y1 + fh / 2);
            path.lineTo(x0, y0 + fh / 2);
            path.close();
            c.drawPath(path, shade);
        }
    }

    /** Settings ke neeche wala: saamne aate hi kolam khulta hai aur jhanda ban kar lehrata rehta hai. */
    static final class Strip extends View {
        private final MadeInIndia art;
        private final Rect seen = new Rect();
        private long born;

        Strip(BaseActivity a) {
            super(a);
            art = new MadeInIndia(a, a.col(R.color.ink), false);
            setContentDescription("Version " + BuildConfig.VERSION_NAME + ", Made in India");
        }

        @Override protected void onMeasure(int w, int h) {
            setMeasuredDimension(MeasureSpec.getSize(w), (int) art.height());
        }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            boolean live = Compat.animationsOn(), here = getLocalVisibleRect(seen) && seen.height() > getHeight() / 3;
            if (born == 0 && here) born = now;
            float t = live ? born == 0 ? 0 : (now - born) / 1000f : 9.35f;
            float grow = clamp(t / .7f), flag = clamp((t - .75f) / .9f);
            art.draw(c, getWidth() / 2f, art.height(), Math.max(.01f, grow), flag * flag * (3 - 2 * flag), t, 1);
            if (live && isShown()) { if (here) postInvalidateOnAnimation(); else postInvalidateDelayed(250); }
        }
    }
}
