package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.drawable.Drawable;
import android.view.MotionEvent;
import android.view.View;

/** Home ki search patti: upar chaudi, scroll karte hi simat kar header me gol button. */
@SuppressLint("ViewConstructor")
final class Dock extends View {
    private final BaseActivity a;
    private final View slot;
    private final Pull body;
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), t = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Drawable glass, mic;
    private final float d;
    private final String hint;
    private float k, tapX;

    Dock(BaseActivity a, View slot, Pull body, Runnable open, Runnable voice) {
        super(a);
        this.a = a;
        this.slot = slot;
        this.body = body;
        d = getResources().getDisplayMetrics().density;
        p.setColor(a.col(R.color.surface));
        t.setColor(a.col(R.color.muted));
        t.setTextSize(16 * getResources().getDisplayMetrics().scaledDensity);
        glass = a.getDrawable(R.drawable.ic_search).mutate();
        mic = a.getDrawable(R.drawable.ic_mic).mutate();
        glass.setTint(a.col(R.color.ink));
        mic.setTint(a.col(R.color.accent));
        hint = Lang.t("Search apps");
        setContentDescription(hint);
        setOnClickListener(v -> { if (k < .3f && tapX > getWidth() - 54 * d) voice.run(); else open.run(); });
    }

    private static float mix(float a, float b, float p) { return a + (b - a) * p; }

    /** Scroll ke hisaab se apni jagah aur size. */
    void place() {
        View stage = (View) getParent();
        if (stage == null || slot.getWidth() == 0 || getVisibility() != VISIBLE) return;
        int[] me = new int[2], s = new int[2], b = new int[2];
        stage.getLocationInWindow(me);
        slot.getLocationInWindow(s);
        // body splash me upar-neeche hoti hai; uski asli jagah chahiye
        b[0] = body.getLeft();
        b[1] = body.getTop();
        float q = Math.max(0, Math.min(1, body.getScrollY() / (58 * d)));
        k = q * q * (3 - 2 * q);
        float l = b[0] + 20 * d, r = b[0] + body.getWidth() - 20 * d, top = b[1] + body.getPaddingTop() + 4 * d + body.pulled(), low = top + 50 * d;
        float x = s[0] - me[0], y = s[1] - me[1];
        layout(Math.round(mix(l, x, k)), Math.round(mix(top, y, q)), Math.round(mix(r, x + slot.getWidth(), k)), Math.round(mix(low, y + slot.getHeight(), q)));
        invalidate();
    }

    @SuppressLint("ClickableViewAccessibility")
    @Override public boolean onTouchEvent(MotionEvent e) { tapX = e.getX(); return super.onTouchEvent(e); }

    @Override protected void onDraw(Canvas c) {
        float w = getWidth(), h = getHeight(), z = 11 * d, cy = h / 2, gx = mix(27 * d, w / 2, k);
        c.drawRoundRect(0, 0, w, h, h / 2, h / 2, p);
        glass.setBounds((int) (gx - z), (int) (cy - z), (int) (gx + z), (int) (cy + z));
        glass.draw(c);
        float show = Math.max(0, 1 - k * 2.6f);
        if (show <= 0) return;
        t.setAlpha((int) (255 * show));
        c.drawText(hint, gx + 22 * d, cy - (t.ascent() + t.descent()) / 2, t);
        mic.setAlpha((int) (255 * show));
        mic.setBounds((int) (w - 27 * d - z), (int) (cy - z), (int) (w - 27 * d + z), (int) (cy + z));
        mic.draw(c);
    }
}
