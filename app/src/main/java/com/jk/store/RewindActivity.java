package com.jk.store;

import android.annotation.SuppressLint;
import android.content.ClipData;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.net.Uri;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.File;
import java.io.FileOutputStream;

/** Saal bhar ki kahani: 5 page, dabao to agla. Aakhri page photo ban kar share hota hai. */
public final class RewindActivity extends BaseActivity {
    private Story story;
    private TextView send;

    @Override LinearLayout sheet() { return null; }
    @Override void render() {}

    @Override int floorTone() { return 0; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        FrameLayout f = new FrameLayout(this);
        story = new Story(this, () -> send.setVisibility(story.page == Story.PAGES - 1 ? View.VISIBLE : View.GONE));
        if (b != null) story.page = b.getInt("page");
        f.addView(story, MATCH, MATCH);
        TextView back = text("✕", 20, R.color.on_brand, true);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription(Lang.t("Back"));
        back.setOnClickListener(v -> finish());
        FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(dp(48), dp(48), Gravity.TOP | Gravity.END);
        f.addView(back, p);
        send = text("Photo share karo", 16, R.color.ink, true);
        send.setTextColor(0xFF1D1917);
        send.setGravity(Gravity.CENTER);
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(0xFFFFFFFF);
        g.setCornerRadius(dp(27));
        send.setBackground(g);
        send.setVisibility(story.page == Story.PAGES - 1 ? View.VISIBLE : View.GONE);
        send.setOnClickListener(v -> { buzz(v); share(); });
        FrameLayout.LayoutParams q = new FrameLayout.LayoutParams(dp(240), dp(54), Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
        f.addView(send, q);
        setMorph(f, b);
        edgeToEdge(f, () -> {
            p.topMargin = edge[1] + dp(18);
            p.rightMargin = edge[2] + dp(6);
            q.bottomMargin = edge[3] + dp(24);
            back.setLayoutParams(p);
            send.setLayoutParams(q);
            story.top = edge[1];
        });
        bars(true, true);
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putInt("page", story.page); }

    private void share() {
        Bitmap b = Bitmap.createBitmap(1080, 1440, Bitmap.Config.ARGB_8888);
        story.paint(new Canvas(b), Story.PAGES - 1, 1080, 1440, 3, 9);
        try (FileOutputStream o = new FileOutputStream(new File(getCacheDir(), "rewind.png"))) {
            b.compress(Bitmap.CompressFormat.PNG, 100, o);
        } catch (java.io.IOException e) {
            Diary.fail("rewind", e);
            return;
        }
        Uri u = ApkProvider.card(this);
        Intent i = new Intent(Intent.ACTION_SEND).setType("image/png").putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        i.setClipData(ClipData.newRawUri("JK Rewind", u));
        startActivity(Intent.createChooser(i, Lang.t("Share karo")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION));
    }

    @SuppressLint("ViewConstructor")
    static final class Story extends View {
        static final int PAGES = 5;
        private static final int[] TONE = {0xFFC8321A, 0xFF1F5FBF, 0xFF1B7447, 0xFF7A3B9E, 0xFFA85400};
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Bag bag;
        private final Runnable turned;
        private final String year, fav;
        private final long[] v;
        private final int best, level;
        private final float d;
        private long born;
        private float down;
        int page, top;

        Story(BaseActivity a, Runnable turned) {
            super(a);
            this.turned = turned;
            bag = new Bag();
            d = getResources().getDisplayMetrics().density;
            year = Ledger.month(0).substring(0, 4);
            v = Ledger.year(a, year);
            String[] m = new String[12];
            for (int i = 0; i < 12; i++) m[i] = String.format(java.util.Locale.US, "%s-%02d", year, i + 1);
            App x = Ledger.top(a, m);
            fav = x == null ? "" : x.name;
            best = Ledger.p(a).getInt("best", 0);
            level = Ledger.level(a);
            setContentDescription(Lang.f("JK Rewind %s", year));
            setOnClickListener(w -> go(1));
        }

        private void go(int by) {
            int n = Math.max(0, Math.min(PAGES - 1, page + by));
            if (n == page) return;
            page = n;
            born = 0;
            turned.run();
            invalidate();
        }

        @SuppressLint("ClickableViewAccessibility")
        @Override public boolean onTouchEvent(MotionEvent e) {
            if (e.getActionMasked() == MotionEvent.ACTION_DOWN) down = e.getX();
            if (e.getActionMasked() == MotionEvent.ACTION_UP && down < getWidth() * .3f) { go(-1); return true; }
            return super.onTouchEvent(e);
        }

        @Override protected void onDraw(Canvas c) {
            long now = SystemClock.uptimeMillis();
            if (born == 0) born = now;
            float t = Compat.animationsOn() ? (now - born) / 1000f : 9;
            paint(c, page, getWidth(), getHeight(), d, t);
            float w = getWidth() - 32 * d, s = w / PAGES;
            for (int i = 0; i < PAGES; i++) {
                p.setColor(i <= page ? 0xFFFFFFFF : 0x55FFFFFF);
                c.drawRoundRect(16 * d + i * s + 2 * d, top + 10 * d, 16 * d + (i + 1) * s - 2 * d, top + 13 * d, 2 * d, 2 * d, p);
            }
            if (Compat.animationsOn()) postInvalidateOnAnimation();
        }

        private static float ease(float t) { t = Math.max(0, Math.min(1, t)); return 1 - (1 - t) * (1 - t) * (1 - t); }

        private void say(Canvas c, String s, float x, float y, float size, float max, int alpha) {
            p.setTypeface(BaseActivity.BOLD);
            p.setColor(0xFFFFFFFF);
            p.setAlpha(alpha);
            p.setTextSize(size);
            p.setTextAlign(Paint.Align.CENTER);
            float w = p.measureText(s);
            if (w > max) p.setTextSize(size * max / w);
            c.drawText(s, x, y, p);
        }

        void paint(Canvas c, int n, float w, float h, float d, float t) {
            c.drawColor(TONE[n]);
            float e = ease(t / .7f), e2 = ease((t - .35f) / .7f), max = w - 48 * d;
            for (int i = 0; i < 5; i++) { // dheere ghoomte gole
                double k = i * 1.26 + t * .12 + n;
                p.setColor(0xFFFFFFFF);
                p.setAlpha(20);
                c.drawCircle(w / 2 + (float) Math.cos(k) * w * .42f, h / 2 + (float) Math.sin(k * 1.3) * h * .36f, (60 + 26 * i) * d * ease(t), p);
            }
            float up = (1 - e) * 40 * d;
            if (n == 0 || n == PAGES - 1) {
                float s = (n == 0 ? 130 : 84) * d * (.6f + .4f * e), y = n == 0 ? h * .36f : h * .17f;
                p.setAlpha(255);
                Bag.tile(c, p, w / 2 - s / 2, y - s / 2, w / 2 + s / 2, y + s / 2, d);
                bag.draw(c, w / 2, y, s * 1.5f, 1, 1, 3 * (float) Math.sin(Math.min(t, 40) * 3));
            }
            int a = (int) (255 * e), a2 = (int) (235 * e2);
            if (n == 0) {
                say(c, Lang.f("JK Rewind %s", year), w / 2, h * .56f + up, 38 * d, max, a);
                say(c, Lang.t("Is saal tumne kya kiya, dekho"), w / 2, h * .56f + 40 * d, 18 * d, max, a2);
            } else if (n == 1) {
                say(c, String.valueOf(Math.round(v[0] * e)), w / 2, h * .46f, 120 * d, max, a);
                say(c, Lang.t("nayi apps install ki"), w / 2, h * .46f + 48 * d, 24 * d, max, a2);
                say(c, Lang.f("aur %d baar update kiya", (int) v[1]), w / 2, h * .46f + 84 * d, 18 * d, max, a2);
            } else if (n == 2) {
                say(c, fav.isEmpty() ? Lang.t("Abhi koi nahi") : fav, w / 2, h * .46f + up, 46 * d, max, a);
                say(c, Lang.t("JK Store se sabse zyada kholi"), w / 2, h * .46f + 44 * d, 20 * d, max, a2);
            } else if (n == 3) {
                say(c, String.valueOf(Math.round(best * e)), w / 2, h * .46f, 120 * d, max, a);
                say(c, Lang.t("din ki sabse lambi streak"), w / 2, h * .46f + 48 * d, 24 * d, max, a2);
                if (v[4] > 0) say(c, Lang.f("%s data bachaya", Shelf.size(v[4])), w / 2, h * .46f + 84 * d, 18 * d, max, a2);
            } else {
                say(c, Lang.f("Mera JK Store %s", year), w / 2, h * .32f, 30 * d, max, a);
                String[][] r = {{String.valueOf(v[0]), Lang.t("Nayi apps")}, {String.valueOf(v[1]), Lang.t("Updates")}, {String.valueOf(best), Lang.t("Din ki streak")}, {Lang.t(Ledger.NAMES[level]), Lang.t("Level")}};
                for (int i = 0; i < 4; i++) {
                    float x = w * (i % 2 == 0 ? .29f : .71f), y = h * .43f + (i / 2) * 112 * d, q = ease((t - .2f - i * .12f) / .6f), bw = w * .19f;
                    p.setColor(0xFFFFFFFF);
                    p.setAlpha((int) (40 * q));
                    c.drawRoundRect(x - bw, y - 44 * d, x + bw, y + 54 * d, 20 * d, 20 * d, p);
                    say(c, r[i][0], x, y + 8 * d, 32 * d, bw * 1.8f, (int) (255 * q));
                    say(c, r[i][1], x, y + 34 * d, 14 * d, bw * 1.8f, (int) (220 * q));
                }
                if (!fav.isEmpty()) say(c, Lang.f("Pasandida: %s", fav), w / 2, h * .43f + 212 * d, 18 * d, max, a2);
            }
        }
    }
}
