package com.jk.store;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.view.View;

/** Version + "Made in India": beech se khulti kolam (rangoli) ki lakeer, jisme bindiyan tirange ke rangon ki hain. */
final class MadeInIndia {
    private static final int LOOPS = 7;
    private final Paint line = new Paint(Paint.ANTI_ALIAS_FLAG), dot = new Paint(Paint.ANTI_ALIAS_FLAG),
            text = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path knot = new Path();
    private final float d, sp, half;
    private final int ink, saffron, green;

    MadeInIndia(Context c, int ink, boolean onRed) {
        this.ink = ink;
        saffron = onRed ? 0xFFFFC27A : 0xFFE8821E;
        green = onRed ? 0xFF9BE8A8 : 0xFF2E9B4B;
        d = c.getResources().getDisplayMetrics().density;
        sp = c.getResources().getDisplayMetrics().scaledDensity;
        half = LOOPS * 9 * d;
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeWidth(1.8f * d);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
        text.setTextAlign(Paint.Align.CENTER);
        for (int side = -1; side <= 1; side += 2) { // do lehrein ek doosre ko kaat kar phande banati hain
            for (int i = 0; i <= LOOPS * 12; i++) {
                float x = -half + i * 1.5f * d;
                float y = side * swell(x) * (float) Math.sin(Math.PI * i / 12);
                if (i == 0) knot.moveTo(x, y); else knot.lineTo(x, y);
            }
        }
    }

    /** Beech me bada, kinaron par chhota. */
    private float swell(float x) { return (10 - 6 * Math.abs(x) / half) * d; }

    float height() { return 64 * d + 14 * sp; }

    /** bottom = sabse neeche ki line; grow 0..1 = kitna khula. */
    void draw(Canvas c, float cx, float bottom, float grow, float alpha) {
        if (alpha <= 0 || grow <= 0) return;
        float words = Math.max(0, Math.min(1, grow * 2 - 1));
        text.setColor(ink);
        text.setTypeface(BaseActivity.BOLD);
        text.setTextSize(15 * sp);
        text.setLetterSpacing(.04f);
        text.setAlpha((int) (255 * alpha * words));
        c.drawText("Made in India", cx, bottom - 4 * d + (1 - words) * 8 * d, text);
        text.setTextSize(13 * sp);
        text.setLetterSpacing(0);
        text.setAlpha((int) (235 * alpha * words));
        float mid = bottom - 15 * sp - 20 * d;
        c.drawText("Version " + BuildConfig.VERSION_NAME, cx, mid - 20 * d - (1 - words) * 8 * d, text);

        c.save();
        c.translate(cx, mid);
        float open = half * (1 - (1 - grow) * (1 - grow));
        c.save();
        c.clipRect(-open - d, -14 * d, open + d, 14 * d);
        line.setColor(ink);
        line.setAlpha((int) (255 * alpha));
        c.drawPath(knot, line);
        c.restore();
        for (int i = 0; i < LOOPS; i++) {
            float x = -half + (i + .5f) * 18 * d;
            float z = Math.max(0, Math.min(1, (open - Math.abs(x)) / (12 * d)));
            dot.setColor(i < 2 ? saffron : i > LOOPS - 3 ? green : ink);
            dot.setAlpha((int) (255 * alpha));
            c.drawCircle(x, 0, z * Math.max(1.9f * d, swell(x) * .26f), dot);
        }
        c.restore();
    }

    /** Settings ke neeche wala. */
    static final class Strip extends View {
        private final MadeInIndia art;

        Strip(BaseActivity a) {
            super(a);
            art = new MadeInIndia(a, a.getColor(R.color.ink), false);
            setContentDescription("Version " + BuildConfig.VERSION_NAME + ", Made in India");
        }

        @Override protected void onMeasure(int w, int h) {
            setMeasuredDimension(MeasureSpec.getSize(w), (int) art.height() + getPaddingBottom());
        }

        @Override protected void onDraw(Canvas c) { art.draw(c, getWidth() / 2f, art.height(), 1, 1); }
    }
}
