package com.jk.store;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.view.View;

/** JK bag. drawable/ic_fg.xml jaisa hi (108x108), par iske hisse hil sakte hain. */
final class Bag {
    private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path body = new Path(), handle = new Path(), letters = new Path(), big = new Path();
    private final Matrix at = new Matrix();
    int brand;

    Bag(int brand) {
        this.brand = brand;
        fill.setColor(0xFFFFFFFF);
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
    void draw(Canvas c, float cx, float cy, float box, float sx, float sy, float lift) {
        // Path ko hi bada karte hain, canvas ko nahi: purane Android canvas scale par path dhundhla kar dete hain.
        float k = box / 108;
        at.reset();
        at.postTranslate(-54, -54);
        at.preScale(sx, sy, 54, 77);
        at.postScale(k, k);
        at.postTranslate(cx, cy);
        handle.rewind();
        handle.moveTo(44, 43);
        handle.lineTo(44, 38 - lift);
        handle.arcTo(44, 28 - lift, 64, 48 - lift, 180, 180, false);
        handle.lineTo(64, 43);
        line.setColor(0xFFFFFFFF);
        line.setStrokeWidth(4 * k);
        handle.transform(at, big);
        c.drawPath(big, line);
        body.transform(at, big);
        c.drawPath(big, fill);
        line.setColor(brand);
        line.setStrokeWidth(4.5f * k);
        letters.transform(at, big);
        c.drawPath(big, line);
    }

    /** Header ka chhota logo; splash isi me morph hota hai. */
    static final class Logo extends View {
        private final Bag bag;
        private final Paint bg = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final int fest;
        private final Scenery art = new Scenery(1);

        Logo(Context c) {
            super(c);
            boolean app = c instanceof BaseActivity;
            fest = app ? ((BaseActivity) c).fest : -1;
            int brand = fest >= 0 ? ((BaseActivity) c).col(R.color.brand) : c.getColor(R.color.brand);
            bag = new Bag(brand);
            bg.setColor(brand);
        }

        @Override protected void onDraw(Canvas c) {
            float s = getWidth();
            c.drawRoundRect(0, 0, s, s, s * Intro.CORNER, s * Intro.CORNER, bg);
            bag.draw(c, s / 2, s / 2, s * 1.5f, 1, 1, 0);
            if (fest >= 0) art.mark(fest, c, 0, 0, s, 2.6f); // topi, patang, diya: kone se thoda bahar
        }
    }
}
