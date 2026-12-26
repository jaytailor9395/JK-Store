package com.jk.store;

import android.annotation.SuppressLint;
import android.content.Intent;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;

/** Story poori screen par: daayein dabao to agli, baayein to pichli, dabaye rakho to ruki. */
public final class StoryActivity extends BaseActivity {
    private static final int LONG = 7000;
    private List<Story> list;
    private FrameLayout root, stage;
    private LinearLayout bars, foot, head;
    private int at;
    private long left = LONG, since;
    private boolean run;
    private Clip clip;
    private final Runnable beat = this::beat;

    @Override LinearLayout sheet() { return foot; }

    @SuppressLint("ClickableViewAccessibility")
    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        list = Story.live(this);
        at = b != null ? b.getInt("at") : getIntent().getIntExtra("at", 0);
        root = new FrameLayout(this);
        root.setBackgroundColor(0xFF000000);
        stage = new FrameLayout(this);
        root.addView(stage, MATCH, MATCH);
        View touch = new View(this);
        float[] down = new float[2];
        long[] when = new long[1];
        touch.setContentDescription(Lang.t("Agli story"));
        touch.setOnClickListener(v -> turn(1));
        touch.setOnTouchListener((v, e) -> {
            int k = e.getActionMasked();
            if (k == MotionEvent.ACTION_DOWN) { down[0] = e.getX(); down[1] = e.getY(); when[0] = e.getEventTime(); hold(true); }
            if (k == MotionEvent.ACTION_CANCEL) hold(false);
            if (k == MotionEvent.ACTION_UP) {
                hold(false);
                if (e.getY() - down[1] > dp(110)) finish();
                else if (e.getEventTime() - when[0] < 350) turn(down[0] < v.getWidth() * .3f ? -1 : 1);
            }
            return true;
        });
        root.addView(touch, MATCH, MATCH);
        head = column();
        bars = row();
        head.addView(bars, lp(MATCH, dp(3), 0, 12, 10, 12, 0));
        root.addView(head, new FrameLayout.LayoutParams(MATCH, WRAP, Gravity.TOP));
        foot = column();
        foot.setBackground(new GradientDrawable(GradientDrawable.Orientation.BOTTOM_TOP, new int[] {0xF0000000, 0xB3000000, 0}));
        root.addView(foot, new FrameLayout.LayoutParams(MATCH, WRAP, Gravity.BOTTOM));
        setMorph(root, b);
        edgeToEdge(root, () -> {
            head.setPadding(edge[0], edge[1], edge[2], 0);
            foot.setPadding(edge[0] + dp(22), dp(70), edge[2] + dp(22), edge[3] + dp(18));
        });
        bars(true, true);
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putInt("at", at); }
    @Override protected void onPause() { super.onPause(); hold(true); if (clip != null) clip.pause(); }
    @Override protected void onResume() { super.onResume(); if (clip != null) clip.play(false); hold(false); }

    private boolean drawn;
    @Override void render() {
        if (drawn) return;
        if (list.isEmpty()) { finish(); return; }
        drawn = true;
        show(Math.min(at, list.size() - 1));
    }

    private void hold(boolean on) {
        long now = SystemClock.elapsedRealtime();
        if (on && run) left -= now - since;
        if (!on) since = now;
        run = !on;
        root.removeCallbacks(beat);
        if (run) root.post(beat);
    }

    private void beat() {
        long l = left - (SystemClock.elapsedRealtime() - since);
        if (l <= 0) { turn(1); return; }
        View v = bars.getChildAt(at);
        if (v != null) ((FrameLayout) v).getChildAt(0).setScaleX(1 - l / (float) LONG);
        root.postDelayed(beat, 60);
    }

    private void turn(int by) {
        if (at + by >= list.size()) { finish(); return; }
        show(Math.max(0, at + by));
    }

    private TextView white(String s, int sp, boolean bold) {
        TextView t = text(s, sp, R.color.on_brand, bold);
        t.setTextColor(0xFFFFFFFF);
        return t;
    }

    private void show(int n) {
        at = n;
        Story s = list.get(n);
        Story.saw(this, s);
        if (clip != null) { stage.removeView(clip); clip = null; }
        stage.removeAllViews();
        ImageView back = new ImageView(this), pic = new ImageView(this);
        back.setScaleType(ImageView.ScaleType.CENTER_CROP);
        back.setAlpha(.55f);
        stage.addView(back, MATCH, MATCH);
        FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(MATCH, MATCH);
        p.topMargin = dp(60);
        p.bottomMargin = dp(210);
        stage.addView(pic, p);
        if (!s.image.isEmpty()) { Images.mist(back, s.image); Images.into(pic, s.image, 1200, null); }
        if (!s.video.isEmpty() && (Clip.auto(this) || Clip.here(this, s.video))) {
            clip = new Clip(this, s.video, false, true);
            stage.addView(clip, new FrameLayout.LayoutParams(p));
            clip.shown = () -> pic.setVisibility(View.GONE);
            clip.play(false);
        }
        bars.removeAllViews();
        for (int i = 0; i < list.size(); i++) {
            FrameLayout f = new FrameLayout(this);
            f.setBackgroundColor(0x59FFFFFF);
            View v = new View(this);
            v.setBackgroundColor(0xFFFFFFFF);
            v.setPivotX(0);
            v.setScaleX(i < n ? 1 : 0);
            f.addView(v, MATCH, MATCH);
            bars.addView(f, lp(0, MATCH, 1, 2, 0, 2, 0));
        }
        foot.removeAllViews();
        clearButtons();
        foot.addView(white(s.title, 24, true));
        if (!s.text.isEmpty()) {
            TextView t = white(s.text.replace("\r", "").trim(), 15, false);
            t.setMaxLines(5);
            t.setEllipsize(android.text.TextUtils.TruncateAt.END);
            foot.addView(t, lp(MATCH, WRAP, 0, 0, 6, 0, 14));
        }
        App a = Catalog.find(s.pkg);
        if (a != null) {
            LinearLayout r = row();
            r.addView(actionButton(a, true), lp(0, dp(48), 1, 0, 0, 10, 0));
            TextView o = white("Dekho", 15, true);
            o.setGravity(Gravity.CENTER);
            GradientDrawable g = new GradientDrawable();
            g.setColor(0x40FFFFFF);
            g.setCornerRadius(dp(12));
            o.setBackground(g);
            o.setOnClickListener(v -> openDetail(a, null, null));
            r.addView(o, lp(0, dp(48), 1, 0, 0, 0, 0));
            foot.addView(r);
        } else if (!s.url.isEmpty()) {
            TextView o = button("Dekho", true);
            o.setOnClickListener(v -> { try { startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(s.url))); } catch (android.content.ActivityNotFoundException e) { Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili.")); } });
            foot.addView(o, MATCH, WRAP);
        }
        left = LONG;
        hold(true);
        left = LONG;
        hold(false);
    }
}
