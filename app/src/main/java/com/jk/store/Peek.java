package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.TextView;

/** Ek ke upar ek do photo; beech ki lakeer khiskao aur farak dekho. */
@SuppressLint("ViewConstructor")
final class Peek extends FrameLayout {
    private final BaseActivity a;
    private final View over;
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final float d;
    private float at = .5f, downX, downY;
    private boolean held;

    Peek(BaseActivity a, String before, String after) {
        super(a);
        this.a = a;
        d = getResources().getDisplayMetrics().density;
        addView(photo(after, "Baad me", Gravity.END), BaseActivity.MATCH, BaseActivity.MATCH);
        addView(over = photo(before, "Pehle", Gravity.START), BaseActivity.MATCH, BaseActivity.MATCH);
        setContentDescription(Lang.t("Pehle aur baad me"));
        a.round(this, 18);
    }

    private View photo(String url, String label, int side) {
        FrameLayout f = new FrameLayout(a);
        ImageView i = new ImageView(a);
        i.setScaleType(ImageView.ScaleType.CENTER_CROP);
        i.setBackgroundColor(a.col(R.color.surface));
        Images.into(i, url, a.dp(720), null);
        f.addView(i, BaseActivity.MATCH, BaseActivity.MATCH);
        TextView t = a.text(label, 13, R.color.on_brand, true);
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(0xAA000000);
        g.setCornerRadius(a.dp(10));
        t.setBackground(g);
        t.setPadding(a.dp(10), a.dp(4), a.dp(10), a.dp(4));
        LayoutParams q = new LayoutParams(BaseActivity.WRAP, BaseActivity.WRAP, side | Gravity.TOP);
        q.setMargins(a.dp(12), a.dp(12), a.dp(12), 0);
        f.addView(t, q);
        return f;
    }

    @Override protected void onLayout(boolean c, int l, int t, int r, int b) {
        super.onLayout(c, l, t, r, b);
        Compat.noBack(this);
    }

    @Override protected boolean drawChild(Canvas c, View v, long t) {
        if (v != over) return super.drawChild(c, v, t);
        c.save();
        c.clipRect(0, 0, getWidth() * at, getHeight());
        boolean r = super.drawChild(c, v, t);
        c.restore();
        return r;
    }

    @Override protected void dispatchDraw(Canvas c) {
        super.dispatchDraw(c);
        float x = getWidth() * at, y = getHeight() / 2f;
        p.setColor(0xFFFFFFFF);
        c.drawRect(x - 1.5f * d, 0, x + 1.5f * d, getHeight(), p);
        c.drawCircle(x, y, 20 * d, p);
        p.setColor(0xFF1D1917);
        p.setStrokeWidth(2.4f * d);
        p.setStrokeCap(Paint.Cap.ROUND);
        for (int s = -1; s <= 1; s += 2) {
            c.drawLine(x + s * 10 * d, y, x + s * 5 * d, y - 5 * d, p);
            c.drawLine(x + s * 10 * d, y, x + s * 5 * d, y + 5 * d, p);
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    @Override public boolean onTouchEvent(MotionEvent e) {
        int act = e.getActionMasked();
        if (act == MotionEvent.ACTION_DOWN) { downX = e.getX(); downY = e.getY(); held = false; }
        if (act == MotionEvent.ACTION_MOVE && !held && Math.abs(e.getX() - downX) > 6 * d && Math.abs(e.getX() - downX) > Math.abs(e.getY() - downY)) {
            held = true; // aada khiskaya: lakeer hamari. Upar-neeche ho to page scroll hota rahe
            getParent().requestDisallowInterceptTouchEvent(true);
        }
        if (!held && act != MotionEvent.ACTION_UP) return true;
        at = Math.max(.03f, Math.min(.97f, e.getX() / getWidth()));
        invalidate();
        return true;
    }
}
