package com.jk.store;

import android.animation.ObjectAnimator;
import android.annotation.SuppressLint;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;
import java.util.function.BiConsumer;
import org.json.JSONArray;
import org.json.JSONObject;

/** Home ka bada banner: ungli se ya har 5 second me khud aage. */
@SuppressLint("ViewConstructor")
final class Banner extends HorizontalScrollView {
    /** store/banners.json ka ek banner. */
    static final class Item {
        String pkg, title, text, image, film = "";

        static void parse(JSONArray a, String base, List<Item> out) {
            for (int i = 0; a != null && i < a.length(); i++) {
                JSONObject o = a.optJSONObject(i);
                if (o == null) continue;
                Item b = new Item();
                b.pkg = o.optString("app");
                b.title = o.optString("title");
                b.text = o.optString("text");
                String u = o.optString("image");
                b.image = u.isEmpty() || u.startsWith("https://") ? u : base + u;
                out.add(b);
            }
        }
    }

    private static final int EVERY = 5000;
    private final int step, count;
    private int page;
    private boolean held;
    private final BaseActivity act;
    private final java.util.Map<Integer, String> films = new java.util.HashMap<>();
    private Clip clip;
    private int playing = -1;
    private final android.view.ViewTreeObserver.OnScrollChangedListener moved = this::film;
    private final Runnable tick = new Runnable() {
        @Override public void run() {
            if (!held && count > 1 && (clip == null || !clip.wanted() || ++waited > 3)) { waited = 0; go((page + 1) % count, 700); } // video chal raha ho to thoda ruko
            postDelayed(this, EVERY);
        }
    };

    Banner(BaseActivity a, List<Item> items, int width, View lead, BiConsumer<App, View> open) {
        super(a);
        act = a;
        count = items.size() + (lead == null ? 0 : 1);
        step = width + a.dp(12);
        setHorizontalScrollBarEnabled(false);
        setOverScrollMode(OVER_SCROLL_NEVER);
        LinearLayout r = a.row();
        r.setPadding(a.dp(20), 0, a.dp(8), 0);
        if (lead != null) { // tahevar ka card sabse pehle
            LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(width, a.dp(168));
            p.rightMargin = a.dp(12);
            r.addView(lead, p);
        }
        for (Item b : items) {
            View v = card(a, b);
            App app = Catalog.find(b.pkg);
            if (app != null && b.image.isEmpty() && Clip.video(app)) films.put(r.getChildCount(), app.video);
            if (app != null) v.setOnClickListener(x -> open.accept(app, x));
            LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(width, a.dp(168));
            p.rightMargin = a.dp(12);
            r.addView(v, p);
        }
        addView(r);
    }

    private static View card(BaseActivity a, Item b) {
        FrameLayout f = new FrameLayout(a);
        f.setBackgroundColor(a.col(R.color.brand));
        a.round(f, 24);
        f.setContentDescription(b.title + ". " + b.text);
        App app = Catalog.find(b.pkg);
        boolean photo = !b.image.isEmpty();
        if (photo) {
            ImageView img = new ImageView(a);
            img.setScaleType(ImageView.ScaleType.CENTER_CROP);
            f.addView(img, BaseActivity.MATCH, BaseActivity.MATCH);
            Images.into(img, b.image, a.dp(560), null);
            if (!b.title.isEmpty()) { // photo par safed text padhne layak rahe
                View shade = new View(a);
                shade.setBackground(new GradientDrawable(GradientDrawable.Orientation.BOTTOM_TOP, new int[] {0xCC000000, 0}));
                f.addView(shade, BaseActivity.MATCH, BaseActivity.MATCH);
            }
        } else if (app != null) {
            FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(a.dp(104), a.dp(104), Gravity.END | Gravity.CENTER_VERTICAL);
            p.rightMargin = a.dp(20);
            View ic = a.icon(app, 104);
            ic.setTag("deep"); // phone jhukane par card se upar uthta hai
            f.addView(ic, p);
        }
        LinearLayout t = a.column();
        t.setGravity(photo ? Gravity.BOTTOM : Gravity.CENTER_VERTICAL);
        t.setPadding(a.dp(20), a.dp(16), photo || app == null ? a.dp(20) : a.dp(140), a.dp(16));
        TextView title = a.text(b.title, 22, R.color.on_brand, true);
        title.setMaxLines(2);
        title.setEllipsize(android.text.TextUtils.TruncateAt.END);
        TextView text = a.text(b.text, 14, R.color.on_brand, false);
        text.setMaxLines(2);
        text.setEllipsize(android.text.TextUtils.TruncateAt.END);
        if (!b.title.isEmpty()) t.addView(title);
        if (!b.text.isEmpty()) t.addView(text, a.lp(BaseActivity.WRAP, BaseActivity.WRAP, 0, 0, 4, 0, 0));
        f.addView(t, new ViewGroup.LayoutParams(BaseActivity.MATCH, BaseActivity.MATCH));
        return f;
    }

    View[] cards() {
        LinearLayout r = (LinearLayout) getChildAt(0);
        View[] v = new View[r.getChildCount()];
        for (int i = 0; i < v.length; i++) v[i] = r.getChildAt(i);
        return v;
    }

    private int waited;

    /** Saamne wale card par trailer, bina awaaz. Sirf Wi-Fi par; pehle phone me aata hai, phir chalta hai. */
    private void film() {
        android.graphics.Rect see = new android.graphics.Rect();
        boolean show = getWindowVisibility() == VISIBLE && act == BaseActivity.top && getGlobalVisibleRect(see) && see.height() * 2 > getHeight() && getHeight() > 0;
        String url = films.get(page);
        if (!show || url == null || !Clip.auto(act)) { off(); return; }
        if (playing == page && clip != null) return;
        off();
        if (!Clip.here(act, url)) { Clip.fetch(act, url, () -> { if (isAttachedToWindow()) film(); }); return; }
        FrameLayout f = (FrameLayout) ((LinearLayout) getChildAt(0)).getChildAt(page);
        playing = page;
        clip = new Clip(act, url, true, true);
        f.addView(clip, 0, new FrameLayout.LayoutParams(-1, -1));
        View shade = new View(act);
        shade.setBackground(new GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT, new int[] {0xCC000000, 0x73000000, 0x26000000}));
        shade.setAlpha(0);
        shade.setTag("shade");
        f.addView(shade, 1, new FrameLayout.LayoutParams(-1, -1));
        clip.shown = () -> shade.animate().alpha(1).setDuration(300).start();
        clip.play(false);
    }

    private void off() {
        if (clip == null) return;
        FrameLayout f = (FrameLayout) clip.getParent();
        if (f != null) { View s = f.findViewWithTag("shade"); f.removeView(clip); if (s != null) f.removeView(s); }
        clip = null;
        playing = -1;
    }

    @Override protected void onWindowVisibilityChanged(int v) { super.onWindowVisibilityChanged(v); if (v == VISIBLE) postDelayed(this::film, 900); else off(); }

    private void go(int p, int ms) {
        page = p;
        postDelayed(this::film, ms + 150);
        int to = Math.min(p * step, Math.max(0, getChildAt(0).getWidth() - getWidth()));
        ObjectAnimator.ofInt(this, "scrollX", to).setDuration(ms).start();
    }

    @SuppressLint("ClickableViewAccessibility")
    @Override public boolean onTouchEvent(MotionEvent e) {
        boolean r = super.onTouchEvent(e);
        int act = e.getActionMasked();
        if (act == MotionEvent.ACTION_UP || act == MotionEvent.ACTION_CANCEL) {
            fling(0);
            go(Math.max(0, Math.min(count - 1, Math.round(getScrollX() / (float) step))), 260);
        }
        return r;
    }

    @Override public void fling(int velocity) { super.fling(0); } // ek baar me ek hi banner

    @Override public boolean dispatchTouchEvent(MotionEvent e) {
        int act = e.getActionMasked();
        if (act == MotionEvent.ACTION_DOWN) held = true;
        if (act == MotionEvent.ACTION_UP || act == MotionEvent.ACTION_CANCEL) held = false;
        return super.dispatchTouchEvent(e);
    }

    @Override protected void onAttachedToWindow() {
        super.onAttachedToWindow();
        if (count > 1 && Compat.animationsOn()) postDelayed(tick, EVERY);
        getViewTreeObserver().addOnScrollChangedListener(moved);
        postDelayed(this::film, 1200);
    }

    @Override protected void onDetachedFromWindow() {
        removeCallbacks(tick);
        getViewTreeObserver().removeOnScrollChangedListener(moved);
        off();
        super.onDetachedFromWindow();
    }
}
