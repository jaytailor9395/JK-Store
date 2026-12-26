package com.jk.store;

import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Paint;
import android.graphics.PixelFormat;
import android.graphics.Rect;
import android.graphics.drawable.Drawable;
import android.os.Build;
import android.view.View;

/** Header aur nav bar ka sheesha: peeche se guzarti list dhundhli dikhti hai. */
final class Glass extends Drawable {
    private final View me, behind;
    private final boolean on, top;
    private final int bg, line;
    private final float d;
    private final Paint p = new Paint();
    private Object blur;

    Glass(BaseActivity a, View me, View behind, boolean top) {
        this.me = me;
        this.behind = behind;
        this.top = top;
        on = a.prefs().getBoolean("glass", true);
        bg = a.col(R.color.bg);
        line = a.col(R.color.line);
        d = a.getResources().getDisplayMetrics().density;
    }

    @Override public void draw(Canvas c) {
        Rect b = getBounds();
        int fade = 255;
        if (on && Build.VERSION.SDK_INT >= 31 && c.isHardwareAccelerated() && behind.isLaidOut()) {
            p.setColor(bg);
            c.drawRect(b, p);
            int[] m = new int[2], s = new int[2];
            me.getLocationInWindow(m);
            behind.getLocationInWindow(s);
            if (blur == null) blur = new Blur();
            c.save();
            c.clipRect(b);
            ((Blur) blur).draw(c, behind, s[0] - m[0], s[1] - m[1], b.width(), b.height(), 18 * d);
            c.restore();
            fade = top ? 165 : 238; // neeche ke tab saaf padhe jaayein
        }
        p.setColor(bg);
        p.setAlpha(fade);
        c.drawRect(b, p);
        if (top) return;
        p.setColor(line);
        c.drawRect(b.left, b.top, b.right, b.top + Math.max(1, d / 2), p);
    }

    @Override public void setAlpha(int a) {}
    @Override public void setColorFilter(ColorFilter f) {}
    @Override public int getOpacity() { return PixelFormat.TRANSLUCENT; }
    @Override public void getOutline(android.graphics.Outline o) { o.setEmpty(); }
}
