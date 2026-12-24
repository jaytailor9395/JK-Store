package com.jk.store;

import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Shader;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Tahevar ke jeevant hisse. Kuch der chal kar thehar jaate hain, taaki battery bache. */
final class Festive {
    private abstract static class Live extends View {
        final Scenery art;
        final int id;
        final float d;
        private final int life;
        private long born;

        Live(BaseActivity a, int id, int life) {
            super(a);
            this.id = id;
            this.life = life;
            d = getResources().getDisplayMetrics().density;
            art = new Scenery(d);
            setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
        }

        void again() { born = 0; invalidate(); }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            boolean live = Compat.animationsOn();
            float t = live ? Math.min(life, (now - born) / 1000f) : 2.6f;
            paint(c, t, live);
            if (live && t < life && isShown()) postInvalidateDelayed(24);
        }

        abstract void paint(Canvas c, float t, boolean live);
    }

    /** Header ke neeche ka toran. */
    static final class Toran extends Live {
        Toran(BaseActivity a, int id) { super(a, id, 40); }
        @Override void paint(Canvas c, float t, boolean live) { art.garland(id, c, getWidth(), getHeight(), t); }
    }

    /** Poori screen par halke girte-udte tukde; ungli inke paar jaati hai. */
    static final class Air extends Live {
        Air(BaseActivity a, int id) {
            super(a, id, 16);
            if ((getResources().getConfiguration().uiMode & 48) != 32) art.snow = 0xFF7FB2D6; // safed theme par halka neela
        }
        @Override void paint(Canvas c, float t, boolean live) {
            if (!live) return;
            float k = Math.min(1, Math.min(t / 1.2f, (16 - t) / 3));
            if (k > 0) art.fly(id, c, getWidth(), getHeight(), t + 20, 13, 20 * d, .62f * k);
        }
    }

    static final class Stamp extends Live {
        Stamp(BaseActivity a, int id) { super(a, id, 0); }
        @Override void paint(Canvas c, float t, boolean live) {
            float w = getWidth();
            Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
            p.setShader(new LinearGradient(0, 0, 0, w, Scenery.SKY[id][0], Scenery.SKY[id][1], Shader.TileMode.CLAMP));
            c.drawRoundRect(0, 0, w, getHeight(), w * .3f, w * .3f, p);
            art.icon(id, c, w / 2, getHeight() / 2f, w * .6f, 2.6f);
        }
    }

    static final class Scene extends Live {
        private final Paint sky = new Paint();
        Scene(BaseActivity a, int id) { super(a, id, 60); }
        @Override protected void onSizeChanged(int w, int h, int ow, int oh) { sky.setShader(new LinearGradient(0, 0, 0, h, Scenery.SKY[id][0], Scenery.SKY[id][1], Shader.TileMode.CLAMP)); }
        @Override void paint(Canvas c, float t, boolean live) {
            c.drawRect(0, 0, getWidth(), getHeight(), sky);
            art.scene(id, c, getWidth(), getHeight(), t + 1, 1, false);
            art.fly(id, c, getWidth(), getHeight(), t + 20, 8, 13 * d, .75f);
        }
    }

    /** Shubhkamna ka bada card: baayein likhai, daayein drishya. */
    static View card(BaseActivity a, int id, String small, String title, String text) {
        FrameLayout f = new FrameLayout(a);
        a.round(f, 24);
        Scene s = new Scene(a, id);
        f.addView(s, BaseActivity.MATCH, BaseActivity.MATCH);
        LinearLayout t = a.column();
        t.setGravity(Gravity.CENTER_VERTICAL);
        t.setPadding(a.dp(20), a.dp(12), a.dp(150), a.dp(12));
        if (!small.isEmpty()) t.addView(a.text(small, 13, R.color.on_brand, true), a.lp(BaseActivity.WRAP, BaseActivity.WRAP, 0, 0, 0, 0, 4));
        TextView n = a.text(title, 23, R.color.on_brand, true);
        n.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, 23); // card ki oonchai tay hai, bada font bhi andar rahe
        n.setMaxLines(3);
        t.addView(n);
        TextView l = a.text(text, 14, R.color.on_brand, false);
        l.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, 14);
        l.setMaxLines(3);
        l.setEllipsize(android.text.TextUtils.TruncateAt.END);
        t.addView(l, a.lp(BaseActivity.WRAP, BaseActivity.WRAP, 0, 0, 5, 0, 0));
        f.addView(t, BaseActivity.MATCH, BaseActivity.MATCH);
        f.setContentDescription(Lang.t(title) + ". " + Lang.t(text));
        f.setOnClickListener(v -> { s.again(); a.buzz(v); a.cheer(v); });
        return f;
    }

    private Festive() {}
}
