package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Shader;
import android.os.SystemClock;
import android.view.View;
import java.util.Calendar;
import java.util.TimeZone;

/** Home ki chhoti khidki: subah se raat tak ka aasman aur India ke mausam (mahine se) ka mahaul. */
@SuppressLint("ViewConstructor")
final class Sky extends View {
    // 0 raat, 1 bhor, 2 din, 3 shaam: upar aur neeche ka rang
    private static final int[][] TONE = {{0xFF0F1838, 0xFF2B3A6B}, {0xFF4A5A9A, 0xFFF0A27C}, {0xFF2F7FD0, 0xFF8CC5EE}, {0xFF5A3A78, 0xFFF08A4B}};
    static final int COLD = 0, SPRING = 1, HOT = 2, RAIN = 3, FALL = 4;
    private final BaseActivity a;
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path hill = new Path();
    private final float d, hour;
    private final int season;
    private final boolean weather;
    private final String hello, sub;

    Sky(BaseActivity a) {
        super(a);
        this.a = a;
        d = getResources().getDisplayMetrics().density;
        Calendar k = Calendar.getInstance(TimeZone.getTimeZone("Asia/Kolkata"));
        k.setTimeInMillis(Ledger.now());
        hour = k.get(Calendar.HOUR_OF_DAY) + k.get(Calendar.MINUTE) / 60f;
        season = season(k.get(Calendar.MONTH) + 1);
        weather = a.prefs().getBoolean("weather", true);
        String n = a.myName();
        String h = Lang.t(hour < 4 ? "Raat ho gayi" : hour < 12 ? "Suprabhat" : hour < 17 ? "Namaste" : hour < 21 ? "Shubh sandhya" : "Shubh ratri");
        hello = n.isEmpty() ? h : h + ", " + n;
        int run = Ledger.streak(a);
        sub = run > 1 ? Lang.f("%d din lagataar  ·  Inaam dekho", run) : Lang.t("Aaj ka scratch card aur inaam dekho");
        setContentDescription(hello + ". " + sub);
        a.round(this, 22);
        setForeground(a.getDrawable(android.R.drawable.list_selector_background));
    }

    static int season(int month) { return month == 12 || month == 1 ? COLD : month <= 3 ? SPRING : month <= 5 ? HOT : month <= 9 ? RAIN : FALL; }

    /** Beech ke samay me do rang ka mel. */
    private int tone(int at) {
        float[] h = {0, 4.8f, 6.3f, 8, 16.5f, 18.4f, 20, 24};
        int[] s = {0, 0, 1, 2, 2, 3, 0, 0};
        for (int i = 1; i < h.length; i++) if (hour <= h[i]) return ActionButton.blend(TONE[s[i - 1]][at], TONE[s[i]][at], (hour - h[i - 1]) / (h[i] - h[i - 1]));
        return TONE[0][at];
    }

    @Override protected void onMeasure(int w, int h) { setMeasuredDimension(MeasureSpec.getSize(w), (int) Math.max(92 * d, 58 * getResources().getDisplayMetrics().scaledDensity + 28 * d)); }

    private void cloud(Canvas c, float x, float y, float s, int color) {
        p.setColor(color);
        c.drawCircle(x, y, 9 * s, p);
        c.drawCircle(x + 11 * s, y - 5 * s, 12 * s, p);
        c.drawCircle(x + 25 * s, y, 10 * s, p);
        c.drawRoundRect(x - 9 * s, y - 1 * s, x + 35 * s, y + 10 * s, 5 * s, 5 * s, p);
    }

    @Override protected void onDraw(Canvas c) {
        float w = getWidth(), h = getHeight(), t = Compat.animationsOn() ? SystemClock.uptimeMillis() % 600000 / 1000f : 3;
        boolean night = hour < 5.4f || hour >= 19.2f, rain = weather && season == RAIN;
        int up = tone(0), low = tone(1);
        if (rain) { up = ActionButton.blend(up, 0xFF3D4C63, .5f); low = ActionButton.blend(low, 0xFF74869B, .5f); }
        p.setShader(new LinearGradient(0, 0, w * .3f, h, up, low, Shader.TileMode.CLAMP));
        c.drawRect(0, 0, w, h, p);
        p.setShader(null);
        if (night && !rain) for (int i = 0; i < 26; i++) {
            float x = (i * 97 % 100) / 100f * w, y = (i * 53 % 70) / 100f * h;
            p.setColor(0xFFFFFFFF);
            p.setAlpha((int) (120 + 90 * Math.sin(t * 1.4 + i)));
            c.drawCircle(x, y, (i % 3 + 1) * .55f * d, p);
        }
        // Suraj 6 se 18:30, baaki waqt chaand: baayein se daayein ek kamaan par
        float q = night ? ((hour + 24 - 19.2f) % 24) / 10.2f : (hour - 5.4f) / 13.8f;
        float sx = w * (.56f + .36f * q), sy = h * (.62f - .38f * (float) Math.sin(Math.PI * q));
        if (night) {
            p.setColor(0xFFF4EFD9);
            c.drawCircle(sx, sy, 13 * d, p);
            p.setColor(ActionButton.blend(up, low, sy / h));
            c.drawCircle(sx - 6 * d, sy - 4 * d, 11 * d, p);
        } else {
            boolean hot = weather && season == HOT;
            p.setColor(0xFFFFF3C4);
            for (int i = 3; i > 0; i--) { p.setAlpha(34); c.drawCircle(sx, sy, (15 + i * (hot ? 9 : 6) + (float) Math.sin(t * 1.6) * 2) * d, p); }
            p.setColor(hour < 8 || hour > 17 ? 0xFFFFC163 : 0xFFFFE27A);
            c.drawCircle(sx, sy, 15 * d, p);
        }
        int white = night ? 0x33FFFFFF : rain ? 0x88DDE4EC : 0xBBFFFFFF;
        for (int i = 0; i < (rain ? 4 : 2); i++) cloud(c, (t * (5 + i * 2) * d + i * w * .37f) % (w + 90 * d) - 45 * d, h * (.24f + .13f * (i % 3)), d * (.8f + .2f * (i % 2)), white);
        hill.rewind();
        hill.moveTo(0, h);
        hill.lineTo(0, h * .86f);
        hill.cubicTo(w * .25f, h * .7f, w * .4f, h * .98f, w * .62f, h * .84f);
        hill.cubicTo(w * .8f, h * .74f, w * .9f, h * .84f, w, h * .8f);
        hill.lineTo(w, h);
        hill.close();
        p.setColor(night ? 0x66000A1C : 0x40103A2A);
        c.drawPath(hill, p);
        if (weather) weather(c, w, h, t);
        p.setTypeface(BaseActivity.BOLD);
        p.setTextAlign(Paint.Align.LEFT);
        p.setShadowLayer(4 * d, 0, d, 0x66000000);
        float sp = getResources().getDisplayMetrics().scaledDensity, max = w * .74f;
        line(c, hello, 18 * d, h / 2 - 2 * d, 20 * sp, max);
        line(c, sub, 18 * d, h / 2 + 20 * sp, 13.5f * sp, max);
        p.clearShadowLayer();
        if (Compat.animationsOn()) postInvalidateDelayed(33);
    }

    private void line(Canvas c, String s, float x, float y, float size, float max) {
        p.setTextSize(size);
        float n = p.measureText(s);
        if (n > max) p.setTextSize(size * max / n);
        p.setColor(0xFFFFFFFF);
        c.drawText(s, x, y, p);
    }

    private void weather(Canvas c, float w, float h, float t) {
        for (int i = 0; i < (season == RAIN ? 34 : season == COLD ? 5 : season == HOT ? 0 : 9); i++) {
            float seed = i * .618f % 1, v = season == RAIN ? 1.5f + seed : .1f + .05f * seed, y = (t * v + seed) % 1 * (h + 20 * d) - 10 * d, x = (i * .37f % 1) * w;
            if (season == RAIN) {
                p.setColor(0x99DCEBFA);
                p.setStrokeWidth(1.2f * d);
                c.drawLine(x, y, x - 3 * d, y + 11 * d, p);
            } else if (season == COLD) { // kohra
                p.setColor(0x18FFFFFF);
                float fx = (float) Math.sin(t * .12 + i) * 30 * d;
                c.drawRoundRect(fx + w * (.1f * i - .1f), h * (.42f + .11f * i), fx + w * (.1f * i + .7f), h * (.42f + .11f * i) + 15 * d, 8 * d, 8 * d, p);
            } else { // basant ki pankhudi, patjhad ke patte
                c.save();
                c.translate(x + (float) Math.sin(t + i) * 14 * d, y);
                c.rotate(t * 40 + i * 50);
                p.setColor(season == SPRING ? 0xCCFFB7CE : 0xCCE08A33);
                c.drawOval(-5 * d, -2.6f * d, 5 * d, 2.6f * d, p);
                c.restore();
            }
        }
        if (season == HOT) for (int i = 0; i < 3; i++) { // garm hawa ki lehar
            p.setColor(0x2EFFF1C9);
            hill.rewind();
            float y = h * (.7f + .1f * i);
            hill.moveTo(0, y);
            for (float x = 0; x <= w; x += 12 * d) hill.lineTo(x, y + (float) Math.sin(x / (26 * d) + t * 2 + i) * 2.4f * d);
            p.setStyle(Paint.Style.STROKE);
            p.setStrokeWidth(2 * d);
            c.drawPath(hill, p);
            p.setStyle(Paint.Style.FILL);
        }
    }
}
