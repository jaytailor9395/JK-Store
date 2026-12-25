package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Random;

/** JK Catch: girti apps bag me pakdo, kaale bug se bacho. Bina internet chalta hai. */
public final class GameActivity extends BaseActivity {
    private Field field;
    private TextView score, life, start;

    @Override LinearLayout sheet() { return null; }
    @Override void render() {}

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        FrameLayout f = new FrameLayout(this);
        f.setBackgroundColor(col(R.color.bg));
        f.addView(field = new Field(this), MATCH, MATCH);
        LinearLayout bar = row();
        TextView back = text("←", 24, R.color.ink, false);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription(Lang.t("Back"));
        back.setOnClickListener(v -> finish());
        bar.addView(back, dp(48), dp(48));
        score = text("0", 28, R.color.ink, true);
        bar.addView(score, lp(0, WRAP, 1, 10, 0, 0, 0));
        life = text("♥♥♥♥♥", 22, R.color.accent, true);
        bar.addView(life);
        f.addView(bar, new FrameLayout.LayoutParams(MATCH, WRAP));
        start = button("Khelo", true);
        start.setTextSize(20);
        start.setOnClickListener(v -> { buzz(v); start.setVisibility(View.GONE); field.begin(); });
        f.addView(start, new FrameLayout.LayoutParams(dp(290), dp(60), Gravity.CENTER));
        setMorph(f, b);
        edgeToEdge(f, () -> { bar.setPadding(edge[0] + dp(8), edge[1] + dp(8), edge[2] + dp(20), 0); field.floor = edge[3]; });
    }

    @Override protected void onPause() { super.onPause(); field.stop(); if (field.live) start.setVisibility(View.VISIBLE); }

    void show(int s, int l) {
        score.setText(String.valueOf(s));
        life.setText("♥♥♥♥♥".substring(0, l));
        life.setContentDescription(l + " life");
    }

    void over(int s) {
        int best = Ledger.p(this).getInt("game", 0), day = Ledger.day();
        android.content.SharedPreferences p = Ledger.p(this);
        if (s > best) p.edit().putInt("game", s).apply();
        int got = p.getInt("game_day", 0) == day ? p.getInt("game_pts", 0) : 0, add = Math.min(20 - got, s / 5); // din me zyada se zyada 20
        if (add > 0) { p.edit().putInt("game_day", day).putInt("game_pts", got + add).apply(); Ledger.points(this, add); }
        start.setText((s > best && s > 0 ? Lang.t("Naya record!") + "  " : "") + Lang.t("Phir se"));
        start.setVisibility(View.VISIBLE);
        if (s > best && s > 0) { Sound.play(this, Sound.BADGE); cheer(start); }
    }

    /** Maidan: har cheez yahin banti aur chalti hai. */
    @SuppressLint("ViewConstructor")
    static final class Field extends View {
        private static final class Drop { float x, y, v, r, spin; int tone; boolean bug; }

        private final GameActivity a;
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Bag bag;
        private final Random rnd = new Random();
        private final List<Drop> all = new ArrayList<>();
        private final float d;
        private final int[] tones = new int[INK.length];
        private float x = -1, want;
        private long last, next;
        private int score, life = 5;
        private float pop;
        int floor;
        boolean live;

        Field(GameActivity a) {
            super(a);
            this.a = a;
            bag = new Bag(a.col(R.color.brand));
            d = getResources().getDisplayMetrics().density;
            for (int i = 0; i < tones.length; i++) tones[i] = a.getColor(INK[i]);
            setFocusable(true);
        }

        void begin() {
            if (life <= 0 || !live) { score = 0; life = 5; all.clear(); }
            live = true;
            last = next = 0;
            a.show(score, life);
            requestFocus();
            invalidate();
        }

        void stop() { last = 0; paused = true; }
        private boolean paused;

        @SuppressLint("ClickableViewAccessibility")
        @Override public boolean onTouchEvent(MotionEvent e) { want = e.getX(); return true; }

        @Override public boolean onKeyDown(int k, KeyEvent e) { // TV remote ya keyboard
            if (k != KeyEvent.KEYCODE_DPAD_LEFT && k != KeyEvent.KEYCODE_DPAD_RIGHT) return super.onKeyDown(k, e);
            want = Math.max(0, Math.min(getWidth(), want + (k == KeyEvent.KEYCODE_DPAD_LEFT ? -60 : 60) * d));
            return true;
        }

        @Override protected void onDraw(Canvas c) {
            float w = getWidth(), h = getHeight(), s = 64 * d, base = h - floor - 70 * d;
            if (x < 0) x = want = w / 2;
            long now = SystemClock.uptimeMillis();
            float dt = last == 0 ? 0 : Math.min(.04f, (now - last) / 1000f);
            last = now;
            x += (Math.max(s / 2, Math.min(w - s / 2, want)) - x) * Math.min(1, dt * 14);
            pop = Math.max(0, pop - dt * 4);
            if (live && a.start.getVisibility() != VISIBLE) step(now, dt, w, h, base, s);
            for (Drop q : all) paint(c, q);
            p.setColor(a.col(R.color.brand));
            float sx = 1 + .12f * pop, sy = 1 - .1f * pop;
            c.drawRoundRect(x - s / 2 * sx, base + s / 2 - s * sy, x + s / 2 * sx, base + s / 2, s * .24f, s * .24f, p);
            bag.draw(c, x, base, s * 1.5f, sx, sy, 8 * pop);
            if (live && a.start.getVisibility() != VISIBLE && !paused || dt == 0 && live) { paused = false; postInvalidateOnAnimation(); }
        }

        private void step(long now, float dt, float w, float h, float base, float s) {
            float fast = .7f + score / 40f;
            if (now > next) {
                next = now + (long) (900 / Math.min(2.6f, fast));
                Drop q = new Drop();
                q.r = 21 * d;
                q.x = q.r + rnd.nextFloat() * (w - 2 * q.r);
                q.y = a.edge[1] + 50 * d;
                q.v = (170 + rnd.nextInt(90)) * d * Math.min(2.4f, fast);
                q.bug = rnd.nextInt(100) < Math.min(32, 12 + score / 3);
                q.tone = tones[rnd.nextInt(tones.length)];
                all.add(q);
            }
            for (Iterator<Drop> i = all.iterator(); i.hasNext(); ) {
                Drop q = i.next();
                q.y += q.v * dt;
                q.spin += dt * 90;
                boolean hit = Math.abs(q.x - x) < s * .62f && q.y > base - s * .55f && q.y < base + s * .4f;
                if (hit) {
                    i.remove();
                    if (q.bug) life--; else { score++; pop = 1; }
                    a.buzz(this);
                    if (!q.bug && score % 10 == 0) Sound.play(a, Sound.POP);
                    a.show(score, Math.max(0, life));
                } else if (q.y > h + q.r) {
                    i.remove();
                    if (!q.bug) { life--; a.show(score, Math.max(0, life)); }
                }
            }
            if (life <= 0) { live = false; all.clear(); a.over(score); }
        }

        private void paint(Canvas c, Drop q) {
            c.save();
            c.translate(q.x, q.y);
            c.rotate(q.bug ? (float) Math.sin(q.spin / 14) * 12 : q.spin * .4f);
            if (q.bug) {
                p.setColor(a.col(R.color.ink));
                p.setStrokeWidth(2.4f * d);
                for (int i = -1; i <= 1; i++) c.drawLine(-q.r, i * 8 * d - 3 * d, q.r, i * 8 * d + 3 * d, p);
                c.drawOval(-q.r * .62f, -q.r * .85f, q.r * .62f, q.r * .85f, p);
                p.setColor(0xFFFF5A4A);
                c.drawCircle(-5 * d, -9 * d, 2.6f * d, p);
                c.drawCircle(5 * d, -9 * d, 2.6f * d, p);
            } else {
                p.setColor(q.tone);
                c.drawRoundRect(-q.r, -q.r, q.r, q.r, 11 * d, 11 * d, p);
                p.setColor(0x99FFFFFF);
                c.drawCircle(0, 0, 8 * d, p);
            }
            c.restore();
        }
    }
}
