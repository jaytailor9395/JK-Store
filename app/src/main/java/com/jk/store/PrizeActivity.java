package com.jk.store;

import android.annotation.SuppressLint;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PorterDuff;
import android.graphics.PorterDuffXfermode;
import android.graphics.Bitmap;
import android.graphics.LinearGradient;
import android.graphics.Shader;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Streak, points, level, roz ka scratch card aur khel. */
public final class PrizeActivity extends PageActivity {
    @Override String title() { return "Inaam"; }

    @Override void render() {
        body.removeAllViews();
        int run = Ledger.streak(this), pts = Ledger.points(this), lv = Ledger.level(this);

        LinearLayout top = card(R.color.accent_soft);
        LinearLayout r = row();
        TextView big = text(String.valueOf(run), 48, R.color.accent, true);
        r.addView(big);
        LinearLayout m = column();
        m.addView(text(run == 1 ? "din ki streak" : "din lagataar", 18, R.color.ink, true));
        m.addView(text(Lang.f("Sabse lambi: %d din", Ledger.p(this).getInt("best", 0)), 13, R.color.muted, false));
        r.addView(m, lp(0, WRAP, 1, 14, 0, 0, 0));
        top.addView(r);
        LinearLayout week = row();
        String[] names = {"Som", "Mangal", "Budh", "Guru", "Shukra", "Shani", "Ravi"};
        int today = (Ledger.day() + 3) % 7; // 1 Jan 1970 guruwar tha
        for (int i = 6; i >= 0; i--) {
            int k = (today - i + 7) % 7;
            boolean done = i < run;
            LinearLayout c = column();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            TextView t = text(done ? "✓" : "", 15, R.color.on_accent, true);
            t.setGravity(Gravity.CENTER);
            t.setBackground(circle(col(done ? R.color.accent : R.color.line)));
            c.addView(t, dp(32), dp(32));
            TextView n = oneLine(text(names[k], 11, R.color.muted, true));
            n.setGravity(Gravity.CENTER);
            c.addView(n, lp(MATCH, WRAP, 0, 0, 4, 0, 0));
            week.addView(c, new LinearLayout.LayoutParams(0, WRAP, 1));
        }
        top.addView(week, lp(MATCH, WRAP, 0, 0, 14, 0, 0));

        LinearLayout l = card(R.color.surface);
        LinearLayout h = row();
        h.addView(text(Ledger.NAMES[lv], 20, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
        h.addView(text(Lang.f("%d points", pts), 16, R.color.accent, true));
        l.addView(h);
        boolean last = lv + 1 >= Ledger.LEVEL.length;
        int lo = Ledger.LEVEL[lv], hi = last ? pts : Ledger.LEVEL[lv + 1];
        l.addView(new Lively.Share(this, new long[] {last ? 1 : pts - lo, last ? 0 : hi - pts}, new int[] {col(R.color.accent), col(R.color.line)}), lp(MATCH, dp(10), 0, 0, 12, 0, 8));
        l.addView(text(last ? "Sabse upar ka level mil gaya!" : Lang.f("%s banne me %d points baaki", Lang.t(Ledger.NAMES[lv + 1]), hi - pts), 13, R.color.muted, false));
        l.addView(text("Roz aao +12 se 24, install +20, update +5, share +5. Points khelne ke liye hain, inka paisa nahi banta.", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 10, 0, 0));

        heading("Aaj ka scratch card");
        boolean used = Ledger.p(this).getInt("scratch", 0) >= Ledger.day();
        int prize = used ? Ledger.p(this).getInt("scratch_win", 0) : win();
        FrameLayout f = new FrameLayout(this);
        TextView w = text(Lang.f("+%d points", prize), 30, R.color.accent, true);
        w.setGravity(Gravity.CENTER);
        w.setBackgroundColor(col(R.color.accent_soft));
        f.addView(w, MATCH, MATCH);
        round(f, 24);
        if (!used) {
            Scratch s = new Scratch(this, () -> {
                if (Ledger.p(this).getInt("scratch", 0) >= Ledger.day()) return;
                Ledger.p(this).edit().putInt("scratch", Ledger.day()).putInt("scratch_win", prize).apply();
                Ledger.points(this, prize);
                Sound.play(this, Sound.SCRATCH);
                cheer(f);
                body.postDelayed(() -> { if (!isDestroyed()) render(); }, 1500);
            });
            s.setContentDescription(Lang.t("Ungli se ghiso"));
            f.addView(s, MATCH, MATCH);
        }
        body.addView(f, lp(MATCH, dp(150), 0, 20, 0, 20, 0));
        body.addView(text(used ? "Kal naya card milega." : "Ungli se ghiso", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 24, 8, 24, 0));

        heading("Khel");
        setting("JK Catch", Lang.f("Girti apps bag me pakdo. Best: %d", Ledger.p(this).getInt("game", 0)), text("›", 24, R.color.muted, false), v -> go(new Intent(this, GameActivity.class), v, null, 18, col(R.color.surface), 0));
        ((LinearLayout.LayoutParams) body.getChildAt(body.getChildCount() - 1).getLayoutParams()).setMargins(dp(20), 0, dp(20), 0);
    }

    private int win() { return new int[] {5, 10, 10, 15, 20, 30, 50}[new java.util.Random(Ledger.day() * 31L + Ledger.p(this).getInt("days", 0)).nextInt(7)]; }

    private LinearLayout card(int color) {
        LinearLayout c = column();
        c.setBackground(box(color, 24));
        c.setPadding(dp(18), dp(16), dp(18), dp(16));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 6, 20, 8));
        return c;
    }

    /** Chaandi ki parat jo ungli se utarti hai. */
    @SuppressLint("ViewConstructor")
    static final class Scratch extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), rub = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Path path = new Path();
        private final Runnable done;
        private final float d;
        private Bitmap foil;
        private Canvas on;
        private boolean open;

        Scratch(BaseActivity a, Runnable done) {
            super(a);
            this.done = done;
            d = getResources().getDisplayMetrics().density;
            rub.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.CLEAR));
            rub.setStyle(Paint.Style.STROKE);
            rub.setStrokeWidth(44 * d);
            rub.setStrokeCap(Paint.Cap.ROUND);
            rub.setStrokeJoin(Paint.Join.ROUND);
            setOnClickListener(v -> { if (!open) reveal(); }); // screen reader ke liye dabana kaafi hai
        }

        @Override protected void onSizeChanged(int w, int h, int ow, int oh) {
            if (w <= 0 || h <= 0) return;
            Compat.noBack(this);
            foil = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
            on = new Canvas(foil);
            p.setShader(new LinearGradient(0, 0, w, h, new int[] {0xFFB9BEC6, 0xFFE9ECF0, 0xFFA7ADB7, 0xFFDDE1E6}, null, Shader.TileMode.CLAMP));
            on.drawRect(0, 0, w, h, p);
            p.setShader(null);
            p.setTypeface(BaseActivity.BOLD);
            p.setTextSize(15 * d);
            p.setColor(0x55333A44);
            for (int y = 0; y < h + 40 * d; y += (int) (34 * d)) for (int x = (int) ((y / (34 * d)) % 2 * -30 * d); x < w; x += (int) (64 * d)) on.drawText("JK", x, y, p);
            p.setColor(0xFF3A414B);
            p.setTextAlign(Paint.Align.CENTER);
            p.setTextSize(20 * d);
            on.drawText(Lang.t("Ungli se ghiso"), w / 2f, h / 2f + 7 * d, p);
            p.setTextAlign(Paint.Align.LEFT);
        }

        private float dx, dy;

        @SuppressLint("ClickableViewAccessibility")
        @Override public boolean onTouchEvent(MotionEvent e) {
            if (open || foil == null) return false;
            float x = e.getX(), y = e.getY();
            if (e.getActionMasked() == MotionEvent.ACTION_DOWN) {
                getParent().requestDisallowInterceptTouchEvent(true);
                path.rewind();
                path.moveTo(dx = x, dy = y);
            } else if (e.getActionMasked() == MotionEvent.ACTION_MOVE) {
                path.quadTo(dx, dy, (dx + x) / 2, (dy + y) / 2);
                dx = x;
                dy = y;
                on.drawPath(path, rub);
                invalidate();
            } else if (e.getActionMasked() == MotionEvent.ACTION_UP && gone() > .42f) reveal();
            return true;
        }

        private float gone() {
            int n = 0, all = 0;
            for (int y = 4; y < foil.getHeight(); y += foil.getHeight() / 14) for (int x = 4; x < foil.getWidth(); x += foil.getWidth() / 24) { all++; if (foil.getPixel(x, y) == 0) n++; }
            return n / (float) all;
        }

        private void reveal() {
            open = true;
            done.run();
            animate().alpha(0).setDuration(Compat.animationsOn() ? 420 : 0).start();
        }

        @Override protected void onDraw(Canvas c) { if (foil != null) c.drawBitmap(foil, 0, 0, null); }
    }
}
