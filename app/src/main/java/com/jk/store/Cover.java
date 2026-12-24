package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.animation.OvershootInterpolator;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;
import android.widget.LinearLayout;

/** Page ke upar khulne wala panel: dabayi hui app se nikalta menu, ya neeche se aati sheet. */
@SuppressLint("ViewConstructor")
final class Cover extends FrameLayout {
    private static final PathInterpolator EASE = new PathInterpolator(.2f, .8f, .2f, 1);
    private final BaseActivity a;
    private final View dim;
    final LinearLayout panel;
    private final boolean bottom;
    private boolean leaving;

    private Cover(BaseActivity a, boolean bottom, int radius) {
        super(a);
        this.a = a;
        this.bottom = bottom;
        dim = new View(a);
        dim.setBackgroundColor(0x99000000);
        dim.setOnClickListener(v -> close());
        dim.setContentDescription(Lang.t("Band karo"));
        addView(dim, BaseActivity.MATCH, BaseActivity.MATCH);
        panel = a.column();
        GradientDrawable g = new GradientDrawable();
        g.setColor(a.col(R.color.bg));
        float r = a.dp(radius);
        g.setCornerRadii(bottom ? new float[] {r, r, r, r, 0, 0, 0, 0} : new float[] {r, r, r, r, r, r, r, r});
        panel.setBackground(g);
        panel.setClipToOutline(true);
        panel.setElevation(a.dp(12));
        panel.setClickable(true);
    }

    /** from ke paas khulne wala menu. */
    static Cover menu(BaseActivity a, View from, java.util.function.Consumer<Cover> fill) {
        Cover c = new Cover(a, false, 24);
        fill.accept(c);
        int w = a.dp(268), scrW = a.getWindow().getDecorView().getWidth(), scrH = a.getWindow().getDecorView().getHeight();
        c.panel.measure(MeasureSpec.makeMeasureSpec(w, MeasureSpec.EXACTLY), MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED));
        int h = c.panel.getMeasuredHeight();
        int[] p = new int[2];
        from.getLocationInWindow(p);
        int cx = p[0] + from.getWidth() / 2, cy = p[1] + from.getHeight() / 2;
        LayoutParams q = new LayoutParams(w, BaseActivity.WRAP);
        q.leftMargin = Math.max(a.edge[0] + a.dp(12), Math.min(cx - w / 2, scrW - a.edge[2] - w - a.dp(12)));
        q.topMargin = Math.max(a.edge[1] + a.dp(8), Math.min(cy - h / 3, scrH - a.edge[3] - h - a.dp(12)));
        c.addView(c.panel, q);
        c.panel.setPivotX(cx - q.leftMargin);
        c.panel.setPivotY(cy - q.topMargin);
        c.show();
        if (Compat.animationsOn()) {
            c.panel.setScaleX(.35f);
            c.panel.setScaleY(.35f);
            c.panel.setAlpha(0);
            c.panel.animate().scaleX(1).scaleY(1).alpha(1).setDuration(320).setInterpolator(new OvershootInterpolator(1.1f)).start();
            for (int i = 0; i < c.panel.getChildCount(); i++) {
                View v = c.panel.getChildAt(i);
                v.setTranslationY(a.dp(18));
                v.animate().translationY(0).setStartDelay(40 + i * 35L).setDuration(260).setInterpolator(EASE).start();
            }
        }
        return c;
    }

    /** Beech me khulne wala popup, from se nikal kar. */
    static Cover popup(BaseActivity a, View from, java.util.function.Consumer<Cover> fill) {
        Cover c = new Cover(a, false, 28);
        fill.accept(c);
        android.widget.ScrollView sc = new android.widget.ScrollView(a);
        sc.addView(c.panel);
        sc.setClipToOutline(true);
        sc.setElevation(a.dp(12));
        sc.setBackground(c.panel.getBackground());
        int scrW = a.getWindow().getDecorView().getWidth(), w = Math.min(scrW - a.dp(48), a.dp(400));
        LayoutParams q = new LayoutParams(w, BaseActivity.WRAP, Gravity.CENTER);
        q.topMargin = a.edge[1] + a.dp(16);
        q.bottomMargin = a.edge[3] + a.dp(16);
        c.addView(sc, q);
        c.show();
        if (Compat.animationsOn()) {
            sc.setVisibility(INVISIBLE);
            c.post(() -> {
                int[] f = new int[2], me = new int[2];
                from.getLocationInWindow(f);
                sc.getLocationInWindow(me);
                sc.setPivotX(f[0] + from.getWidth() / 2f - me[0]);
                sc.setPivotY(f[1] + from.getHeight() / 2f - me[1]);
                sc.setScaleX(.04f);
                sc.setScaleY(.04f);
                sc.setAlpha(0);
                sc.setVisibility(VISIBLE);
                sc.animate().scaleX(1).scaleY(1).alpha(1).setDuration(460).setInterpolator(new OvershootInterpolator(.7f)).start();
            });
        }
        return c;
    }

    static Cover sheet(BaseActivity a, java.util.function.Consumer<Cover> fill) {
        Cover c = new Cover(a, true, 28);
        View grip = new View(a);
        GradientDrawable g = new GradientDrawable();
        g.setColor(a.col(R.color.line));
        g.setCornerRadius(a.dp(2));
        grip.setBackground(g);
        c.panel.addView(grip, a.lp(a.dp(40), a.dp(4), 0, 0, 12, 0, 12));
        ((LinearLayout.LayoutParams) grip.getLayoutParams()).gravity = Gravity.CENTER_HORIZONTAL;
        fill.accept(c);
        android.widget.ScrollView sc = new android.widget.ScrollView(a);
        sc.setFillViewport(true);
        c.panel.setPadding(0, 0, 0, a.edge[3] + a.dp(20));
        sc.addView(c.panel);
        int w = a.getWindow().getDecorView().getWidth();
        LayoutParams q = new LayoutParams(Math.min(w, a.dp(560)), BaseActivity.WRAP, Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
        q.topMargin = a.edge[1] + a.dp(24);
        c.addView(sc, q);
        c.show();
        if (Compat.animationsOn()) c.post(() -> {
            sc.setTranslationY(sc.getHeight());
            sc.setVisibility(VISIBLE);
            sc.animate().translationY(0).setDuration(380).setInterpolator(EASE).start();
        });
        if (Compat.animationsOn()) sc.setVisibility(INVISIBLE);
        return c;
    }

    private void show() {
        ((ViewGroup) a.getWindow().getDecorView()).addView(this, BaseActivity.MATCH, BaseActivity.MATCH);
        a.cover = this;
        a.testBar();
        if (!Compat.animationsOn()) return;
        dim.setAlpha(0);
        dim.animate().alpha(1).setDuration(220).start();
    }

    void close() {
        if (leaving) return;
        leaving = true;
        a.cover = null;
        if (!(a instanceof TestActivity) || Tests.active != null) a.testBar();
        if (!Compat.animationsOn()) { drop(); return; }
        dim.animate().alpha(0).setDuration(200).start();
        View v = getChildAt(1);
        if (bottom) v.animate().translationY(v.getHeight()).setDuration(240).setInterpolator(EASE).withEndAction(this::drop).start();
        else v.animate().scaleX(.6f).scaleY(.6f).alpha(0).setDuration(170).setInterpolator(EASE).withEndAction(this::drop).start();
    }

    private void drop() {
        ViewGroup p = (ViewGroup) getParent();
        if (p != null) p.removeView(this);
    }
}
