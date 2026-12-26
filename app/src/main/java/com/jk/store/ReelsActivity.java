package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

/** Har app ka trailer poori screen par, upar khiska kar agla. Trailer na ho to uski photo khud badalti hai. */
public final class ReelsActivity extends BaseActivity {
    private final List<Reel> reels = new ArrayList<>();
    private LinearLayout stack;
    private Pages pages;
    private boolean loud, front;
    private int at;

    @Override LinearLayout sheet() { return stack; }

    static List<App> list(android.content.Context c) {
        List<App> film = new ArrayList<>(), photo = new ArrayList<>();
        for (App a : Catalog.apps) {
            if (a.pkg.equals(c.getPackageName()) || a.pkg.equals("com.jk.store")) continue;
            if (Clip.video(a)) film.add(a); else if (!a.shots.isEmpty()) photo.add(a);
        }
        film.addAll(photo);
        return film;
    }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) { at = b.getInt("at"); loud = b.getBoolean("loud"); }
        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(0xFF000000);
        pages = new Pages();
        stack = column();
        pages.addView(stack);
        root.addView(pages, MATCH, MATCH);
        TextView back = white("←", 26);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription(Lang.t("Back"));
        back.setOnClickListener(v -> finish());
        TextView title = white("Reels", 20);
        LinearLayout top = row();
        top.addView(back, dp(48), dp(48));
        top.addView(title, lp(WRAP, WRAP, 0, 4, 0, 0, 0));
        root.addView(top, new FrameLayout.LayoutParams(WRAP, WRAP, Gravity.TOP));
        setMorph(root, b);
        edgeToEdge(root, () -> {
            top.setPadding(edge[0] + dp(8), edge[1] + dp(6), 0, 0);
            for (Reel r : reels) r.edge();
        });
        bars(true, true);
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putInt("at", at); b.putBoolean("loud", loud); }

    private TextView white(String s, int sp) {
        TextView t = text(s, sp, R.color.on_brand, true);
        t.setTextColor(0xFFFFFFFF);
        t.setShadowLayer(8, 0, 1, 0x99000000);
        return t;
    }

    @Override void render() {
        if (!reels.isEmpty()) { live(); return; } // wapas aaye: jahan the wahin
        clearButtons();
        stack.removeAllViews();
        List<App> l = list(this);
        if (l.isEmpty()) { Installer.toast(getApplicationContext(), Lang.t("Abhi koi trailer nahi hai.")); finish(); return; }
        for (App a : l) { Reel r = new Reel(a); reels.add(r); stack.addView(r, MATCH, 100); }
        at = Math.min(at, reels.size() - 1);
        live();
    }

    @Override protected void onResume() { super.onResume(); front = true; live(); }
    @Override protected void onPause() { super.onPause(); front = false; for (Reel r : reels) r.stop(); }

    /** Sirf saamne wala chale; aas-paas wale taiyar, baaki khaali. */
    private void live() {
        for (int i = 0; i < reels.size(); i++) if (i != at) reels.get(i).stop();
        if (front && at < reels.size()) reels.get(at).run();
    }

    private void open(App a) { openDetail(a, null, null); }

    /** Ek baar me ek panna. */
    private final class Pages extends ScrollView {
        private float down;
        private long when;

        Pages() {
            super(ReelsActivity.this);
            setVerticalScrollBarEnabled(false);
            setOverScrollMode(OVER_SCROLL_NEVER);
            setFillViewport(true);
            Compat.noShade(this);
        }

        @Override protected void onMeasure(int w, int h) {
            int y = MeasureSpec.getSize(h);
            for (Reel r : reels) if (r.getLayoutParams().height != y) r.getLayoutParams().height = y;
            super.onMeasure(w, h);
        }

        @Override protected void onLayout(boolean c, int l, int t, int r, int b) {
            super.onLayout(c, l, t, r, b);
            if (c) scrollTo(0, at * getHeight());
        }

        @Override public void fling(int v) {}

        @Override public boolean dispatchTouchEvent(MotionEvent e) {
            if (e.getActionMasked() == MotionEvent.ACTION_DOWN) { down = e.getY(); when = e.getEventTime(); }
            return super.dispatchTouchEvent(e);
        }

        @SuppressLint("ClickableViewAccessibility")
        @Override public boolean onTouchEvent(MotionEvent e) {
            boolean r = super.onTouchEvent(e);
            if (e.getActionMasked() == MotionEvent.ACTION_UP || e.getActionMasked() == MotionEvent.ACTION_CANCEL) {
                float by = down - e.getY(), need = e.getEventTime() - when < 350 ? dp(36) : getHeight() * .22f;
                turn(Math.abs(by) < need ? 0 : by > 0 ? 1 : -1);
            }
            return r;
        }

        void turn(int by) {
            int to = Math.max(0, Math.min(reels.size() - 1, at + by));
            android.animation.ObjectAnimator o = android.animation.ObjectAnimator.ofInt(this, "scrollY", to * getHeight()).setDuration(Compat.animationsOn() ? 300 : 0);
            o.setInterpolator(new android.view.animation.DecelerateInterpolator(1.8f));
            o.start();
            if (to == at) return;
            at = to;
            live();
        }

        /** TalkBack aur keyboard se bhi agla. */
        @Override public boolean performAccessibilityAction(int id, android.os.Bundle b) {
            if (id == android.view.accessibility.AccessibilityNodeInfo.ACTION_SCROLL_FORWARD) { turn(1); return true; }
            if (id == android.view.accessibility.AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD) { turn(-1); return true; }
            return super.performAccessibilityAction(id, b);
        }

        @Override public boolean onKeyDown(int k, android.view.KeyEvent e) {
            if (k == android.view.KeyEvent.KEYCODE_DPAD_DOWN) { turn(1); return true; }
            if (k == android.view.KeyEvent.KEYCODE_DPAD_UP) { turn(-1); return true; }
            return super.onKeyDown(k, e);
        }
    }

    @SuppressLint("ViewConstructor")
    private final class Reel extends FrameLayout {
        private final App a;
        private final ImageView one, two;
        private final LinearLayout info, side;
        private final TextView play;
        private final View line;
        private final ImageView heart, voice;
        private Clip clip;
        private int shot;
        private boolean on, held;
        private final Runnable next = this::next, beat = this::beat;

        Reel(App a) {
            super(ReelsActivity.this);
            this.a = a;
            setBackgroundColor(0xFF0B0B0B);
            ImageView back = new ImageView(getContext());
            back.setScaleType(ImageView.ScaleType.CENTER_CROP);
            back.setAlpha(.5f);
            addView(back, MATCH, MATCH);
            if (!a.shots.isEmpty()) Images.mist(back, a.shots.get(0));
            one = photo();
            two = photo();
            two.setAlpha(0f);
            if (!a.shots.isEmpty()) Images.into(one, a.shots.get(0), 1080, null);
            View shade = new View(getContext());
            shade.setBackground(new GradientDrawable(GradientDrawable.Orientation.BOTTOM_TOP, new int[] {0xE6000000, 0x66000000, 0, 0}));
            addView(shade, MATCH, MATCH);

            play = white("▶", 30);
            play.setGravity(Gravity.CENTER);
            play.setPadding(dp(5), 0, 0, 0);
            play.setBackground(circle(0x80000000));
            play.setVisibility(GONE);
            addView(play, new LayoutParams(dp(76), dp(76), Gravity.CENTER));

            side = column();
            side.setGravity(Gravity.CENTER_HORIZONTAL);
            voice = tool(R.drawable.ic_mute, "Awaaz", v -> { loud = !loud; if (clip != null) clip.sound(loud); mute(); });
            heart = tool(R.drawable.ic_heart, "Save karo", v -> { save(a); love(); });
            tool(R.drawable.ic_share, "Share", v -> share(a));
            tool(R.drawable.ic_info, "App ka page", v -> open(a));
            voice.setVisibility(Clip.video(a) ? VISIBLE : GONE);
            addView(side, new LayoutParams(dp(56), WRAP, Gravity.BOTTOM | Gravity.END));

            info = column();
            LinearLayout r = row();
            View ic = icon(a, 52);
            r.addView(ic, dp(52), dp(52));
            LinearLayout m = column();
            m.addView(oneLine(white(a.name, 19)));
            TextView s = white(a.summary.isEmpty() ? a.category : a.summary, 14);
            s.setTypeface(PLAIN);
            s.setMaxLines(2);
            m.addView(s);
            r.addView(m, lp(0, WRAP, 1, 12, 0, 0, 0));
            r.setOnClickListener(v -> open(a));
            info.addView(r, lp(MATCH, WRAP, 0, 0, 0, 0, 12));
            info.addView(actionButton(a, true), MATCH, dp(50));
            addView(info, new LayoutParams(MATCH, WRAP, Gravity.BOTTOM));

            line = new View(getContext());
            line.setBackgroundColor(0xFFFFFFFF);
            line.setPivotX(0);
            line.setScaleX(0);
            addView(line, new LayoutParams(MATCH, dp(2), Gravity.BOTTOM));
            setContentDescription(a.name);
            setOnClickListener(v -> toggle());
            love();
            mute();
            edge();
        }

        private ImageView photo() {
            ImageView i = new ImageView(getContext());
            i.setScaleType(ImageView.ScaleType.FIT_CENTER);
            LayoutParams p = new LayoutParams(MATCH, MATCH);
            p.topMargin = dp(70);
            p.bottomMargin = dp(150);
            addView(i, p);
            return i;
        }

        private ImageView tool(int icon, String name, OnClickListener go) {
            ImageView i = new ImageView(getContext());
            i.setImageResource(icon);
            i.setImageTintList(android.content.res.ColorStateList.valueOf(0xFFFFFFFF));
            i.setPadding(dp(12), dp(12), dp(12), dp(12));
            i.setBackground(circle(0x59000000));
            i.setContentDescription(Lang.t(name));
            i.setOnClickListener(v -> { buzz(v); go.onClick(v); });
            side.addView(i, lp(dp(48), dp(48), 0, 0, 0, 0, 12));
            return i;
        }

        private void love() { heart.setImageTintList(android.content.res.ColorStateList.valueOf(Shelf.saved(getContext(), a.pkg) ? 0xFFFF5A5F : 0xFFFFFFFF)); }
        private void mute() { voice.setImageResource(loud ? R.drawable.ic_loud : R.drawable.ic_mute); voice.setContentDescription(Lang.t(loud ? "Awaaz band karo" : "Awaaz chalu karo")); }

        /** Neeche ki patti aur daayein ke button system bar ke upar. */
        void edge() {
            int[] e = ReelsActivity.this.edge;
            info.setPadding(e[0] + dp(16), 0, e[2] + dp(16), e[3] + dp(16));
            LayoutParams p = (LayoutParams) side.getLayoutParams();
            p.rightMargin = e[2] + dp(10);
            p.bottomMargin = e[3] + dp(150);
            side.setLayoutParams(p);
        }

        private void toggle() {
            if (!Clip.video(a)) { pages.turn(1); return; }
            if (clip != null && clip.wanted()) { clip.pause(); held = true; play.setVisibility(VISIBLE); }
            else start();
        }

        void run() {
            if (on) return;
            on = true;
            mute();
            if (!Clip.video(a)) { if (a.shots.size() > 1) postDelayed(next, 2600); return; }
            if (held || !Clip.auto(getContext()) && !Clip.here(getContext(), a.video)) play.setVisibility(VISIBLE); else start();
        }

        private void start() {
            held = false;
            play.setVisibility(GONE);
            if (clip == null) {
                clip = new Clip(ReelsActivity.this, a.video, false, true);
                LayoutParams p = new LayoutParams(MATCH, MATCH);
                p.topMargin = dp(70);
                p.bottomMargin = dp(150);
                addView(clip, 3, p);
                clip.shown = () -> one.setAlpha(0f);
                clip.failed = () -> { one.setAlpha(1f); play.setVisibility(VISIBLE); clip = null; };
            }
            clip.play(loud);
            removeCallbacks(beat);
            post(beat);
        }

        void stop() {
            on = false;
            removeCallbacks(next);
            removeCallbacks(beat);
            if (clip != null) { removeView(clip); clip = null; one.setAlpha(1f); }
            line.setScaleX(0);
        }

        private void beat() {
            if (clip != null) line.setScaleX(Math.max(0, clip.part()));
            postDelayed(beat, 700);
        }

        private void next() {
            shot = (shot + 1) % a.shots.size();
            ImageView in = shot % 2 == 1 ? two : one, out = in == one ? two : one;
            Images.into(in, a.shots.get(shot), 1080, () -> {
                int ms = Compat.animationsOn() ? 500 : 0;
                in.animate().alpha(1).setDuration(ms).start();
                out.animate().alpha(0).setDuration(ms).start();
            });
            postDelayed(next, 2600);
        }
    }
}
