package com.jk.store;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.view.View;

/** JK bag. drawable/ic_fg.xml jaisa hi, wahi teen rang, par iske hisse hil sakte hain. */
final class Bag {
    private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path body = new Path(), handle = new Path(), letters = new Path(), big = new Path();
    private final Matrix at = new Matrix();
    static final int BACK = 1, FRONT = 2; // handle peeche, thaila aage: beech me kuch gir sakta hai
    private static final int AMBER = 0xFFF5A524, RED = 0xFFC8321A, WHITE = 0xFFFFFFFF;
    float fade = 1;

    Bag() {
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
        body.moveTo(34, 42); body.lineTo(74, 42); body.lineTo(77, 73);
        body.arcTo(69, 69, 77, 77, 0, 90, false);
        body.lineTo(35, 77);
        body.arcTo(31, 69, 39, 77, 90, 90, false);
        body.close();
        letters.moveTo(49, 50); letters.lineTo(49, 63);
        letters.arcTo(39, 58, 49, 68, 0, 180, false);
        letters.moveTo(57, 50); letters.lineTo(57, 68);
        letters.moveTo(68, 50); letters.lineTo(57, 60);
        letters.moveTo(61, 57); letters.lineTo(69, 68);
    }

    /** box = poore 108 ka size px me; sx/sy = dabna-khinchna (neeche se); lift = handle kitna upar. */
    void draw(Canvas c, float cx, float cy, float box, float sx, float sy, float lift) { draw(c, cx, cy, box, sx, sy, lift, BACK | FRONT); }

    void draw(Canvas c, float cx, float cy, float box, float sx, float sy, float lift, int what) {
        // Path ko hi bada karte hain, canvas ko nahi: purane Android canvas scale par path dhundhla kar dete hain.
        // 6.35 ke scale wali 512 ki art, beech ke 72 me: ic_fg.xml ka group bhi yahi hai.
        float k = box / 108 * .89297f;
        int al = (int) (255 * fade);
        at.reset();
        at.postTranslate(-54, -54);
        at.preScale(sx, sy, 54, 77);
        at.postScale(k, k);
        at.postTranslate(cx, cy + box * .0207f);
        if ((what & BACK) != 0) {
        handle.rewind();
        handle.moveTo(44, 43);
        handle.lineTo(44, 38 - lift);
        handle.arcTo(44, 28 - lift, 64, 48 - lift, 180, 180, false);
        handle.lineTo(64, 43);
        line.setColor(AMBER);
        line.setAlpha(al);
        line.setStrokeWidth(4 * k);
        handle.transform(at, big);
        c.drawPath(big, line);
        }
        if ((what & FRONT) == 0) return;
        fill.setColor(RED);
        fill.setAlpha(al);
        body.transform(at, big);
        c.drawPath(big, fill);
        line.setColor(WHITE);
        line.setAlpha(al);
        line.setStrokeWidth(4.5f * k);
        letters.transform(at, big);
        c.drawPath(big, line);
    }

    /** Safed tile, halki kinari ke saath: safed screen par bhi dikhe. */
    static void tile(Canvas c, Paint q, float l, float t, float r, float b, float d) {
        float corner = (r - l) * Intro.CORNER;
        q.setStyle(Paint.Style.FILL);
        q.setColor(WHITE);
        c.drawRoundRect(l, t, r, b, corner, corner, q);
        edge(c, q, l, t, r, b, corner, d, 1);
        q.setStyle(Paint.Style.FILL);
    }

    static void edge(Canvas c, Paint q, float l, float t, float r, float b, float corner, float d, float alpha) {
        q.setStyle(Paint.Style.STROKE);
        q.setStrokeWidth(d);
        q.setColor(0xFFF0CFC4);
        q.setAlpha((int) (255 * alpha));
        c.drawRoundRect(l + d / 2, t + d / 2, r - d / 2, b - d / 2, corner - d / 2, corner - d / 2, q);
    }

    /** Header ka chhota logo; splash isi me morph hota hai. */
    static final class Logo extends View {
        private final Bag bag;
        private final Paint bg = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final int fest;
        private final Scenery art = new Scenery(1);

        Logo(Context c) {
            super(c);
            fest = c instanceof BaseActivity ? ((BaseActivity) c).fest : -1;
            bag = new Bag();
        }

        @Override protected void onDraw(Canvas c) {
            float s = getWidth();
            tile(c, bg, 0, 0, s, s, getResources().getDisplayMetrics().density);
            bag.draw(c, s / 2, s / 2, s * 1.5f, 1, 1, 0);
            if (fest >= 0) art.mark(fest, c, 0, 0, s, 2.6f); // topi, patang, diya: kone se thoda bahar
        }
    }
}
