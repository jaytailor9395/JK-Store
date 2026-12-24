package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Outline;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Shader;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.view.ViewOutlineProvider;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** Settings ke upar ka ID card: user ke rang me, kolam ke design aur chalti chamak ke saath. */
@SuppressLint("ViewConstructor")
final class IdCard extends LinearLayout {
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG), shine = new Paint();
    private final Path knot = new Path();
    private final Matrix move = new Matrix();
    private final int tone;
    private final float d;
    private LinearGradient glow;
    final View face;

    IdCard(BaseActivity a) {
        super(a);
        d = getResources().getDisplayMetrics().density;
        tone = BaseActivity.FACES[Math.max(0, Math.min(BaseActivity.FACES.length - 1, a.prefs().getInt("face", 0)))];
        setOrientation(VERTICAL);
        setPadding(a.dp(20), a.dp(18), a.dp(20), a.dp(18));
        setWillNotDraw(false);
        setClipToOutline(true);
        setElevation(a.dp(3));
        setOutlineProvider(new ViewOutlineProvider() {
            @Override public void getOutline(View v, Outline o) { o.setRoundRect(0, 0, v.getWidth(), v.getHeight(), 26 * d); }
        });
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeWidth(1.6f * d);
        line.setColor(0x26FFFFFF);

        LinearLayout top = a.row();
        ImageView bag = new ImageView(a);
        bag.setImageResource(R.drawable.ic_fg_plain);
        top.addView(bag, a.dp(28), a.dp(28));
        TextView brand = white(a, "JK STORE", 13, true);
        brand.setLetterSpacing(.12f);
        top.addView(brand, a.lp(0, BaseActivity.WRAP, 1, 8, 0, 0, 0));
        int[] now = Shelf.progress(a);
        int won = 0;
        for (int i = 0; i < now.length; i++) if (now[i] >= Shelf.GOAL[i]) won++;
        top.addView(white(a, won == 0 ? Lang.t("Naya member") : Lang.t(Shelf.BADGES[last(now)]), 13, true));
        addView(top);

        LinearLayout mid = a.row();
        FrameLayout ring = new FrameLayout(a);
        ring.setBackground(BaseActivity.circle(0xFFFFFFFF));
        if (a.myName().isEmpty()) {
            ImageView i = new ImageView(a);
            i.setImageResource(R.drawable.ic_person);
            i.setColorFilter(tone);
            i.setPadding(a.dp(16), a.dp(16), a.dp(16), a.dp(16));
            ring.addView(i, BaseActivity.MATCH, BaseActivity.MATCH);
        } else {
            String n = a.myName();
            TextView t = a.text(n.substring(0, n.offsetByCodePoints(0, 1)).toUpperCase(), 14, R.color.ink, true);
            t.setTextSize(android.util.TypedValue.COMPLEX_UNIT_DIP, 30);
            t.setTextColor(tone);
            t.setGravity(Gravity.CENTER);
            ring.addView(t, BaseActivity.MATCH, BaseActivity.MATCH);
        }
        face = ring;
        mid.addView(ring, a.dp(64), a.dp(64));
        LinearLayout who = a.column();
        who.addView(a.oneLine(white(a, a.myName().isEmpty() ? "Apna naam likho" : a.myName(), 23, true)));
        String since = "";
        try {
            since = new SimpleDateFormat("MMM yyyy", Locale.US).format(new Date(a.getPackageManager().getPackageInfo(a.getPackageName(), 0).firstInstallTime));
        } catch (android.content.pm.PackageManager.NameNotFoundException ignored) {
            // apna hi package hamesha milta hai
        }
        who.addView(a.oneLine(white(a, Lang.f("Member %s se", since), 14, false)));
        mid.addView(who, a.lp(0, BaseActivity.WRAP, 1, 16, 0, 0, 0));
        addView(mid, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 20, 0, 18));

        int have = 0, updates = 0;
        for (App x : Catalog.apps) {
            if (x.installed(a) >= 0) have++;
            if (x.hasUpdate(a)) updates++;
        }
        LinearLayout low = a.row();
        stat(a, low, String.valueOf(have), "Installed apps");
        stat(a, low, String.valueOf(updates), "Updates baaki");
        stat(a, low, won + "/" + now.length, "Badge");
        addView(low);
    }

    private static int last(int[] now) {
        int k = 0;
        for (int i = 0; i < now.length; i++) if (now[i] >= Shelf.GOAL[i]) k = i;
        return k;
    }

    private static TextView white(BaseActivity a, String s, int sp, boolean bold) { return a.text(s, sp, R.color.on_brand, bold); }

    private void stat(BaseActivity a, LinearLayout r, String n, String label) {
        LinearLayout c = a.column();
        c.addView(white(a, n, 20, true));
        c.addView(white(a, label, 12, false));
        r.addView(c, new LayoutParams(0, BaseActivity.WRAP, 1));
    }

    @Override protected void onSizeChanged(int w, int h, int ow, int oh) {
        p.setShader(new LinearGradient(0, 0, w, h, new int[] {ActionButton.blend(tone, 0xFFFFFFFF, .06f), tone, ActionButton.blend(tone, 0xFF000000, .34f)}, new float[] {0, .45f, 1}, Shader.TileMode.CLAMP));
        glow = new LinearGradient(0, 0, w * .35f, h * .2f, new int[] {0x00FFFFFF, 0x30FFFFFF, 0x00FFFFFF}, null, Shader.TileMode.CLAMP);
        knot.rewind();
        float cx = w - 34 * d, cy = h * .46f; // kone me kolam ka phool
        for (int k = 0; k < 3; k++) {
            float r = (46 + k * 34) * d;
            for (int i = 0; i <= 180; i++) {
                double q = i * Math.PI / 90;
                float s = r * (1 + .16f * (float) Math.cos(8 * q + k * Math.PI));
                float x = cx + s * (float) Math.cos(q), y = cy + s * (float) Math.sin(q);
                if (i == 0) knot.moveTo(x, y); else knot.lineTo(x, y);
            }
        }
    }

    @Override protected void onDraw(Canvas c) {
        float w = getWidth(), h = getHeight();
        c.drawRect(0, 0, w, h, p);
        c.drawPath(knot, line);
        if (!Compat.animationsOn()) return;
        long t = SystemClock.uptimeMillis() % 5200;
        if (t < 1300) {
            move.setTranslate(-w * .5f + w * 1.7f * t / 1300f, 0);
            glow.setLocalMatrix(move);
            shine.setShader(glow);
            c.drawRect(0, 0, w, h, shine);
            if (isShown()) postInvalidateOnAnimation();
        } else if (isShown()) postInvalidateDelayed(5200 - t);
    }
}
