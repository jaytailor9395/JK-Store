package com.jk.store;

import android.annotation.SuppressLint;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.drawable.Drawable;
import android.net.Uri;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Broadcast kaise dikhe: card, popup, chalti patti, ulti ginti. */
final class CastView {
    /** Message ke andar ka hissa; card, popup aur channel teeno me yahi. */
    static LinearLayout inside(BaseActivity a, Cast x, boolean big, Runnable after) {
        LinearLayout c = a.column();
        if (x.fest >= 0) c.addView(Festive.card(a, x.fest, "JK Store", x.title, x.text), a.lp(BaseActivity.MATCH, a.dp(168), 0, 0, 0, 0, 0));
        else if (!x.image.isEmpty()) {
            ImageView v = new ImageView(a);
            v.setScaleType(ImageView.ScaleType.CENTER_CROP);
            v.setBackgroundColor(a.col(R.color.line));
            a.round(v, 18);
            Images.into(v, x.image, a.dp(560), null);
            c.addView(v, BaseActivity.MATCH, a.dp(big ? 170 : 150));
        }
        LinearLayout t = a.column();
        t.setPadding(a.dp(4), a.dp(x.fest >= 0 || !x.image.isEmpty() ? 12 : 0), a.dp(4), 0);
        if (x.fest < 0) {
            if (!x.title.isEmpty()) t.addView(a.text(x.title, big ? 22 : 18, R.color.ink, true));
            if (!x.text.isEmpty()) {
                TextView w = a.text(x.text, 15, R.color.muted, false);
                w.setLineSpacing(0, 1.15f);
                t.addView(w, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 3, 0, 0));
            }
        }
        if (x.countdown > 0) t.addView(new Ticks(a, x.countdown), a.lp(BaseActivity.MATCH, a.dp(70), 0, 0, 12, 0, 0));
        if (!x.button.isEmpty() && !x.open.isEmpty()) {
            TextView b = a.button(x.button, true);
            b.setOnClickListener(v -> { a.buzz(v); if (after != null) after.run(); open(a, x.open, v); });
            t.addView(b, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 12, 0, 0));
        }
        c.addView(t);
        return c;
    }

    /** "app:package", "https://...", ya khaali (channel). */
    static void open(BaseActivity a, String to, View from) {
        if (to.startsWith("app:")) {
            App app = Catalog.find(to.substring(4));
            if (app != null) a.openDetail(app, from, null); else Installer.toast(a.getApplicationContext(), Lang.t("Ye app abhi store me nahi hai."));
        } else if (to.startsWith("https://")) {
            try {
                a.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(to)));
            } catch (android.content.ActivityNotFoundException e) {
                Installer.toast(a.getApplicationContext(), Lang.t("Ye link kholne wali app nahi mili."));
            }
        } else channel(a, from);
    }

    static void channel(BaseActivity a, View from) { a.go(new Intent(a, ChannelActivity.class), from, null, 20, a.col(R.color.surface), 0); }

    /** Home ka suchna card, × se hat jaata hai. */
    static View card(BaseActivity a, Cast x, Runnable gone) {
        FrameLayout f = new FrameLayout(a);
        f.setBackground(a.box(R.color.surface, 24));
        LinearLayout in = inside(a, x, false, null);
        in.setPadding(a.dp(14), a.dp(14), a.dp(14), a.dp(14));
        f.addView(in, BaseActivity.MATCH, BaseActivity.WRAP);
        TextView no = a.text("×", 20, R.color.ink, true);
        no.setGravity(Gravity.CENTER);
        no.setBackground(BaseActivity.circle(a.col(R.color.bg)));
        no.setContentDescription(Lang.t("Hatao"));
        FrameLayout hit = new FrameLayout(a);
        hit.addView(no, new FrameLayout.LayoutParams(a.dp(30), a.dp(30), Gravity.CENTER));
        hit.setOnClickListener(v -> {
            a.buzz(v);
            Cast.gone(a, x, Cast.CARD);
            if (!Compat.animationsOn()) { gone.run(); return; }
            f.animate().alpha(0).scaleX(.9f).scaleY(.9f).setDuration(200).withEndAction(gone).start();
        });
        f.addView(hit, new FrameLayout.LayoutParams(a.dp(48), a.dp(48), Gravity.TOP | Gravity.END));
        if (x.fest < 0) f.setOnClickListener(v -> channel(a, f));
        return f;
    }

    /** Ek hi baar, ghanti se morph hokar beech me khulta hai. */
    static void popup(BaseActivity a, Cast x, View from) {
        Cast.gone(a, x, Cast.POPUP);
        Diary.note("BROADCAST", "popup " + x.id);
        Cover.popup(a, from, c -> {
            LinearLayout in = inside(a, x, true, c::close);
            in.setPadding(a.dp(18), a.dp(18), a.dp(18), a.dp(8));
            c.panel.addView(in);
            TextView ok = a.text("Theek hai", 15, R.color.accent, true);
            ok.setGravity(Gravity.CENTER);
            ok.setBackground(a.box(R.color.bg, 14));
            ok.setOnClickListener(v -> { a.buzz(v); c.close(); });
            c.panel.addView(ok, a.lp(BaseActivity.MATCH, a.dp(50), 0, 18, 0, 18, 8));
        });
    }

    /** Home ki chalti patti. */
    @SuppressLint("ViewConstructor")
    static final class Patti extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), bg = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final String s;
        private final float d, wide;
        private final Drawable horn;
        private final long born = SystemClock.uptimeMillis();

        Patti(BaseActivity a, String s) {
            super(a);
            this.s = s;
            d = getResources().getDisplayMetrics().density;
            p.setTextSize(15 * getResources().getDisplayMetrics().scaledDensity);
            p.setTypeface(BaseActivity.BOLD);
            p.setColor(a.col(R.color.ink));
            bg.setColor(a.col(R.color.accent_soft));
            wide = p.measureText(s);
            horn = a.getDrawable(R.drawable.ic_channel).mutate();
            horn.setTint(a.col(R.color.accent));
            setContentDescription(s);
            setOnClickListener(v -> { a.buzz(v); channel(a, v); });
        }

        @Override protected void onMeasure(int w, int h) { setMeasuredDimension(MeasureSpec.getSize(w), (int) Math.max(44 * d, p.getTextSize() * 2.4f)); }

        @Override protected void onDraw(Canvas c) {
            float w = getWidth(), h = getHeight(), left = 46 * d, room = w - left - 14 * d, y = h / 2 - (p.ascent() + p.descent()) / 2;
            c.drawRoundRect(0, 0, w, h, h / 2, h / 2, bg);
            int z = (int) (11 * d), x0 = (int) (25 * d);
            horn.setBounds(x0 - z, (int) h / 2 - z, x0 + z, (int) h / 2 + z);
            horn.draw(c);
            c.save();
            c.clipRect(left, 0, w - 14 * d, h);
            if (wide <= room || !Compat.animationsOn()) c.drawText(s, left, y, p);
            else {
                float gap = 56 * d, run = Math.max(0, (SystemClock.uptimeMillis() - born) / 1000f - 1.6f) * 46 * d % (wide + gap);
                c.drawText(s, left - run, y, p);
                c.drawText(s, left - run + wide + gap, y, p);
                if (isShown()) postInvalidateOnAnimation();
            }
            c.restore();
        }
    }

    /** Din, ghante, minute, second. Server ke samay se. */
    @SuppressLint("ViewConstructor")
    static final class Ticks extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), t = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final long end;
        private final float d;
        private final int box, ink, muted;
        private final String[] names = {Lang.t("Din"), Lang.t("Ghante"), Lang.t("Minute"), Lang.t("Second")};

        Ticks(BaseActivity a, long end) {
            super(a);
            this.end = end;
            d = getResources().getDisplayMetrics().density;
            box = a.col(R.color.accent_soft);
            ink = a.col(R.color.accent);
            muted = a.col(R.color.muted);
            t.setTextAlign(Paint.Align.CENTER);
        }

        @Override protected void onDraw(Canvas c) {
            long now = Clock.now(), left = Math.max(0, end - now), s = left / 1000;
            float w = getWidth(), h = getHeight(), gap = 8 * d, z = (w - 3 * gap) / 4;
            p.setColor(box);
            t.setTypeface(BaseActivity.BOLD);
            if (left == 0) {
                c.drawRoundRect(0, 0, w, h, 16 * d, 16 * d, p);
                t.setColor(ink);
                t.setTextSize(22 * d);
                c.drawText(Lang.t("Aa gaya!"), w / 2, h / 2 + 8 * d, t);
                return;
            }
            long[] v = {s / 86400, s / 3600 % 24, s / 60 % 60, s % 60}, was = {(s + 1) / 86400, (s + 1) / 3600 % 24, (s + 1) / 60 % 60, (s + 1) % 60};
            float q = Math.min(1, (1000 - left % 1000) / 260f), e = 1 - (1 - q) * (1 - q);
            if (!Compat.animationsOn()) e = 1;
            for (int i = 0; i < 4; i++) {
                float x = i * (z + gap), cx = x + z / 2, y = h * .5f;
                c.drawRoundRect(x, 0, x + z, h, 16 * d, 16 * d, p);
                c.save();
                c.clipRect(x, 4 * d, x + z, h * .62f);
                t.setColor(ink);
                t.setTextSize(24 * d);
                boolean moves = v[i] != was[i] && e < 1;
                if (moves) { // purana ank upar, naya neeche se
                    c.drawText(String.format(java.util.Locale.US, "%02d", was[i]), cx, y - 26 * d * e, t);
                    c.drawText(String.format(java.util.Locale.US, "%02d", v[i]), cx, y + 26 * d * (1 - e), t);
                } else c.drawText(String.format(java.util.Locale.US, "%02d", v[i]), cx, y, t);
                c.restore();
                t.setColor(muted);
                t.setTextSize(11.5f * d);
                c.drawText(names[i], cx, h * .83f, t);
            }
            if (!isShown()) return;
            if (e < 1) postInvalidateOnAnimation(); else postInvalidateDelayed(Math.max(16, left % 1000 + 5));
        }
    }

    private CastView() {}
}
