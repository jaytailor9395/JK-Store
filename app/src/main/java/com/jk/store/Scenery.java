package com.jk.store;

import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;

/** Tahevaron ki saari chitrakari, code se: chhote nishan (24 x 24 ke khaane me), girte-udte tukde, toran aur bada drishya. */
final class Scenery {
    static final int NEW_YEAR = 0, UTTARAYAN = 1, REPUBLIC = 2, EID = 3, SHIVRATRI = 4, HOLI = 5, INDEPENDENCE = 6, RAKHI = 7,
            JANMASHTAMI = 8, GANESH = 9, NAVRATRI = 10, DUSSEHRA = 11, DIWALI = 12, CHRISTMAS = 13, ALL = 14;

    private static final int SNOW = 0, BALL = 1, TREE = 2, HAT = 3, GIFT = 4, STAR = 5, KITE = 6, FLAG = 7, BALLOON = 8, MOON = 9, LAMP = 10,
            TRISHUL = 11, DAMRU = 12, LEAF = 13, SPLAT = 14, THREAD = 15, FEATHER = 16, POT = 17, MODAK = 18, FLOWER = 19, STICKS = 20,
            GARBO = 21, BOW = 22, DIYA = 23, RANGOLI = 24, CONE = 25, BIT = 26, PETAL = 27, FIRE = 28;

    /** Splash ka gehra rang: upar, neeche. */
    static final int[][] SKY = {{0xFF1B1446, 0xFF4A2A8C}, {0xFF1769B5, 0xFF5FB4E8}, {0xFF0B2A6B, 0xFF1F55A8}, {0xFF083F45, 0xFF0E6E68}, {0xFF141B4D, 0xFF3A478F},
        {0xFF8E1B5C, 0xFFD6377E}, {0xFF0B2A6B, 0xFF1F55A8}, {0xFF861B2B, 0xFFC23A45}, {0xFF0F2F63, 0xFF1C6A9C}, {0xFF9A3412, 0xFFD9661F},
        {0xFF4A1259, 0xFF9A2478}, {0xFF6E1F0A, 0xFFB9501A}, {0xFF2A0F3D, 0xFF6B2148}, {0xFF0F2342, 0xFF2A5F86}};
    /** Splash me zameen ke neeche ka rang, 0 = khaali. */
    static final int[] GROUND = {0, 0, 0, 0xFF062E33, 0xFF2A356F, 0, 0, 0, 0, 0, 0, 0, 0, 0xFFF3FAF7};
    /** App ka rang (BaseActivity ke rangon ki ginti). */
    static final int[] LOOK = {3, 1, 4, 5, 7, 6, 4, 0, 1, 4, 6, 0, 3, 2};
    private static final int[][] FLY = {{BIT, STAR}, {KITE, KITE}, {BALLOON, PETAL}, {STAR, MOON}, {LEAF, STAR}, {SPLAT, BIT}, {BALLOON, PETAL}, {PETAL, STAR},
        {FEATHER, STAR}, {PETAL, FLOWER}, {BIT, PETAL}, {FIRE, STAR}, {FIRE, STAR}, {SNOW, SNOW}};
    private static final int[] MARK = {CONE, KITE, FLAG, MOON, TRISHUL, SPLAT, FLAG, THREAD, FEATHER, MODAK, STICKS, BOW, DIYA, HAT};
    private static final int[] HANG = {BALL, KITE, FLAG, LAMP, LEAF, SPLAT, FLAG, FLOWER, POT, FLOWER, GARBO, FLOWER, DIYA, BALL};
    private static final int[] GAY = {0xFFE5383B, 0xFFFFB703, 0xFF2A9D5B, 0xFF1D8FE1, 0xFFB5179E, 0xFFFF7A1A, 0xFF14B8A6};
    private static final int SAFFRON = 0xFFFF671F, WHITE = 0xFFFFFFFF, GREEN = 0xFF046A38, NAVY = 0xFF06038D, GOLD = 0xFFF6C445;

    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path q = new Path();
    private final float d;
    private Canvas c;
    private float a = 1;
    int snow = WHITE; // safed page par baraf dikhe, isliye rang badal sakte hain

    Scenery(float density) { d = density; }

    // ---------------------------------------------------------------- chhote auzaar

    private Scenery fill(int col) { p.setStyle(Paint.Style.FILL); p.setColor(col); p.setAlpha((int) ((col >>> 24) * a)); return this; }
    private Scenery line(int col, float w) {
        p.setStyle(Paint.Style.STROKE); p.setStrokeCap(Paint.Cap.ROUND); p.setStrokeJoin(Paint.Join.ROUND); p.setStrokeWidth(w); p.setColor(col); p.setAlpha((int) ((col >>> 24) * a));
        return this;
    }
    private void dot(float x, float y, float r) { c.drawCircle(x, y, r, p); }
    private void seg(float x, float y, float u, float v) { c.drawLine(x, y, u, v, p); }
    private void poly(float... f) { q.rewind(); q.moveTo(f[0], f[1]); for (int i = 2; i < f.length; i += 2) q.lineTo(f[i], f[i + 1]); q.close(); c.drawPath(q, p); }
    private void draw() { c.drawPath(q, p); }
    private Path to(float x, float y) { q.rewind(); q.moveTo(x, y); return q; }
    private void box(float l, float t, float r, float b, float round) { c.drawRoundRect(l, t, r, b, round, round, p); }
    private static float sin(double v) { return (float) Math.sin(v); }
    private static float cos(double v) { return (float) Math.cos(v); }
    private static float clamp(float v) { return Math.max(0, Math.min(1, v)); }
    /** Har baar wahi "random": 0..1. */
    private static float rnd(int n) { double v = Math.sin(n * 127.1 + 11.7) * 43758.5453; return (float) (v - Math.floor(v)); }

    /** size = nishan ki chaudai px me; seed = rang aur chaal ka farak. */
    private void sprite(int kind, float x, float y, float size, float turn, float t, int seed) {
        c.save();
        c.translate(x, y);
        if (turn != 0) c.rotate(turn);
        float s = size / 24;
        c.scale(s, s);
        int col = GAY[Math.abs(seed) % GAY.length], col2 = GAY[Math.abs(seed + 3) % GAY.length];
        switch (kind) {
            case SNOW:
                line(snow, 1.5f);
                for (int i = 0; i < 6; i++) {
                    c.save(); c.rotate(i * 60); seg(0, 0, 0, -10); seg(0, -6, -3, -9); seg(0, -6, 3, -9); c.restore();
                }
                break;
            case BALL:
                line(GOLD, 1); seg(0, -12, 0, -8);
                fill(GOLD); box(-2.2f, -9, 2.2f, -6, 1);
                fill(col); dot(0, 1, 7.6f);
                line(0x66FFFFFF, 1.6f); q.rewind(); q.moveTo(-4.6f, -.5f); q.cubicTo(-4.2f, -3, -2.6f, -4.4f, -1, -4.8f); draw();
                break;
            case TREE:
                fill(0xFF7A4A21); box(-1.8f, 7, 1.8f, 12, .5f);
                fill(0xFF1E8A50); poly(0, -11, 5.5f, -3, -5.5f, -3); poly(0, -6, 7.5f, 3, -7.5f, 3); poly(0, 0, 9.5f, 9, -9.5f, 9);
                for (int i = 0; i < 7; i++) { fill(GAY[i]); dot(-6 + rnd(i + 3) * 12 * (.4f + i / 11f), -4 + i * 1.9f, .85f + .35f * sin(t * 5 + i * 2)); }
                fill(GOLD); star(0, -11.4f, 2.8f, 1.2f, 5);
                break;
            case HAT:
                fill(0xFFD62828); to(-9, 5).cubicTo(-7, -6, -1, -11, 5, -9); q.cubicTo(9, -8, 10.5f, -4, 10, -.5f); q.cubicTo(8, -3.5f, 6, -4, 5.5f, -3); q.cubicTo(8, 0, 8.6f, 3, 9, 5); q.close(); draw();
                fill(WHITE); box(-11, 3.4f, 11, 8.6f, 2.6f); dot(10, .8f, 2.7f);
                break;
            case GIFT:
                fill(col); box(-9, -3, 9, 10, 1.4f); box(-10, -6, 10, -1.5f, 1.2f);
                fill(GOLD); c.drawRect(-1.6f, -6, 1.6f, 10, p);
                line(GOLD, 1.8f); to(0, -6).cubicTo(-8, -13, -9, -5, 0, -6); q.cubicTo(8, -13, 9, -5, 0, -6); draw();
                break;
            case STAR:
                float tw = .65f + .35f * sin(t * 4 + seed);
                fill(GOLD); star(0, 0, 9 * tw, 2.6f * tw, 4);
                break;
            case KITE:
                line(0x99FFFFFF, .7f); to(0, 9).cubicTo(3 + 2 * sin(t * 3 + seed), 14, -4, 17, 1 + 3 * sin(t * 3 + seed), 24); draw();
                fill(col); poly(0, -11, 9, -1, 0, 9, -9, -1);
                fill(col2); poly(0, -11, 9, -1, 0, -1); poly(0, 9, -9, -1, 0, -1);
                line(0x88FFFFFF, .8f); seg(0, -11, 0, 9); to(-9, -1).quadTo(0, -6, 9, -1); draw();
                fill(col2); poly(0, 9, 2.6f, 13, -2.6f, 13);
                break;
            case FLAG:
                float w0 = .7f * sin(t * 4 + seed);
                fill(SAFFRON); q.rewind(); band(-9, w0); draw(); fill(WHITE); q.rewind(); band(-4.4f, w0); draw(); fill(GREEN); q.rewind(); band(.2f, w0); draw();
                line(NAVY, .5f); c.drawCircle(1.6f, -2, 1.75f, p); for (int i = 0; i < 12; i++) seg(1.6f, -2, 1.6f + 1.7f * cos(i * Math.PI / 6), -2 + 1.7f * sin(i * Math.PI / 6));
                line(0xFFE9D8B4, 1.4f); seg(-9, -10.5f, -9, 12);
                break;
            case BALLOON:
                int b = seed % 3 == 0 ? SAFFRON : seed % 3 == 1 ? WHITE : 0xFF138A4B;
                line(0x88FFFFFF, .6f); to(0, 7).cubicTo(2, 10, -2, 13, sin(t * 2 + seed), 18); draw();
                fill(b); to(0, 7).cubicTo(-6, 3, -8, -1, -7, -5); q.cubicTo(-6, -12, 6, -12, 7, -5); q.cubicTo(8, -1, 6, 3, 0, 7); draw(); poly(-1.4f, 8.4f, 1.4f, 8.4f, 0, 6);
                fill(0x55FFFFFF); c.save(); c.rotate(-25); c.scale(.55f, 1); dot(-6, -7, 2.4f); c.restore();
                break;
            case MOON:
                fill(0xFFFFE08A); to(4, -10).cubicTo(-12, -12, -13, 10, 4, 10); q.cubicTo(-4, 5, -4, -5, 4, -10); q.close(); draw();
                fill(GOLD); star(6, 0, 3.6f, 1.5f, 5);
                break;
            case LAMP:
                line(GOLD, 1); seg(0, -12, 0, -8.5f);
                fill(GOLD); poly(-3, -6, 3, -6, 0, -9.5f); box(-5, -6.4f, 5, -4.8f, .5f); box(-5, 6.4f, 5, 8, .5f); poly(-1.6f, 8, 1.6f, 8, 0, 11);
                fill(0xFFFFF0B8); to(-4, -5).cubicTo(-7.5f, -1, -7.5f, 3, -4, 6.6f); q.lineTo(4, 6.6f); q.cubicTo(7.5f, 3, 7.5f, -1, 4, -5); q.close(); draw();
                fill(0xFFFF9F1C); flame(0, 3.4f, 3.4f, t, seed);
                line(GOLD, .8f); seg(0, -5, 0, -2); to(-4, -5).cubicTo(-7.5f, -1, -7.5f, 3, -4, 6.6f); draw(); to(4, -5).cubicTo(7.5f, -1, 7.5f, 3, 4, 6.6f); draw();
                break;
            case TRISHUL:
                line(0xFFFFD36B, 1.7f); seg(0, -10, 0, 12); to(-6, -8).cubicTo(-7, 0, -4, 1.5f, 0, 1.5f); q.cubicTo(4, 1.5f, 7, 0, 6, -8); draw();
                fill(0xFFFFD36B); poly(0, -12.5f, 1.9f, -8, -1.9f, -8); poly(-6.2f, -11, -4.6f, -6.6f, -8, -7); poly(6.2f, -11, 8, -7, 4.6f, -6.6f);
                break;
            case DAMRU:
                c.rotate(sin(t * 9 + seed) * 12);
                fill(0xFFB5541C); poly(-8, -7, 0, 0, -8, 7); poly(8, -7, 0, 0, 8, 7);
                line(0xFFFFE3B0, .7f); for (int i = -2; i < 3; i++) { seg(-8, i * 3, 0, 0); seg(8, i * 3, 0, 0); }
                fill(0xFFFFF1D6); box(-9.6f, -7.8f, -7.4f, 7.8f, 1); box(7.4f, -7.8f, 9.6f, 7.8f, 1);
                line(0xFFFFD36B, 1); seg(0, 0, 4 * sin(t * 9 + seed), 7); fill(0xFFFFD36B); dot(4 * sin(t * 9 + seed), 7.6f, 1.4f);
                break;
            case LEAF:
                for (int i = -1; i < 2; i++) {
                    c.save(); c.translate(0, 4); c.rotate(i * 62);
                    fill(i == 0 ? 0xFF4FB46A : 0xFF378F52); to(0, 0).cubicTo(-5, -5, -4, -10, 0, -14); q.cubicTo(4, -10, 5, -5, 0, 0); draw();
                    line(0x55FFFFFF, .5f); seg(0, -1, 0, -11); c.restore();
                }
                line(0xFF378F52, 1); seg(0, 4, 0, 10);
                break;
            case SPLAT:
                fill(col); q.rewind();
                for (int i = 0; i <= 48; i++) { double z = i * Math.PI / 24; float r = 7 + 1.9f * sin(z * 5 + seed) + 1.3f * sin(z * 3 + seed * 2); if (i == 0) q.moveTo(r, 0); else q.lineTo(r * cos(z), r * sin(z)); }
                q.close(); draw();
                for (int i = 0; i < 6; i++) { double z = i * 1.05 + seed; dot(11 * cos(z), 11 * sin(z), .7f + 1.2f * rnd(seed + i)); }
                break;
            case THREAD:
                line(0xFFFFC53D, 1.5f); to(-16, 2).quadTo(-10, -2, -6, 0); draw(); to(16, 2).quadTo(10, -2, 6, 0); draw();
                fill(0xFFFFC53D); for (int i = 0; i < 12; i++) dot(6.6f * cos(i * Math.PI / 6), 6.6f * sin(i * Math.PI / 6), 1.9f);
                fill(0xFFD62246); dot(0, 0, 5.8f); fill(0xFFFFE9A8); for (int i = 0; i < 8; i++) dot(3.8f * cos(i * Math.PI / 4), 3.8f * sin(i * Math.PI / 4), .9f);
                fill(0xFF2BA36A); dot(0, 0, 2);
                break;
            case FEATHER:
                line(0xFF7CC26B, .9f); to(0, 13).quadTo(1.5f, 4, 0, -4); draw();
                for (int i = 0; i < 9; i++) { float y0 = 11 - i * 1.7f, l = 3 + i * .55f; seg(.6f, y0, -l, y0 - 3.4f); seg(.6f, y0, l + .8f, y0 - 3.4f); }
                fill(0xFF2F9E61); drop(0, -4.5f, 7.6f); fill(0xFFD9A441); drop(0, -4, 5.7f); fill(0xFF1D9BD1); drop(0, -3.4f, 4.1f); fill(0xFF14246B); drop(0, -2.8f, 2.4f);
                break;
            case POT:
                line(0xFFE9D8B4, .9f); seg(-5.5f, -12, -5, -6); seg(5.5f, -12, 5, -6);
                fill(0xFFFFF7E0); dot(-2.8f, -7, 2.8f); dot(2.4f, -7.4f, 3); dot(0, -8.6f, 2.8f);
                fill(0xFFC4622D); to(-5, -5).cubicTo(-13, -1, -10, 11, 0, 11); q.cubicTo(10, 11, 13, -1, 5, -5); q.close(); draw();
                fill(0xFFA84E20); box(-7, -7, 7, -4, 1.4f);
                line(0xFFFFE3B0, .9f); to(-9.4f, 2).quadTo(-6, 5, -3, 2); q.quadTo(0, 5, 3, 2); q.quadTo(6, 5, 9.4f, 2); draw();
                break;
            case MODAK:
                fill(0xFFFFF2D2); to(0, -10).cubicTo(1.6f, -4, 10, -1, 9.4f, 5); q.cubicTo(9, 10, -9, 10, -9.4f, 5); q.cubicTo(-10, -1, -1.6f, -4, 0, -10); draw();
                line(0xFFE0B877, .9f); for (int i = -2; i < 3; i++) { to(i * .5f, -7).quadTo(i * 3.6f, -1, i * 3.4f, 7); draw(); }
                break;
            case FLOWER:
                for (int k = 0; k < 3; k++) { fill(k == 0 ? 0xFFE8590C : k == 1 ? 0xFFFF922B : 0xFFFFC53D); int n = 11 - k * 2; for (int i = 0; i < n; i++) { double z = i * 2 * Math.PI / n + k; dot((7 - k * 2.5f) * cos(z), (7 - k * 2.5f) * sin(z), 3 - k * .4f); } }
                fill(0xFFE8590C); dot(0, 0, 1.7f);
                break;
            case STICKS:
                float hit = 8 * Math.abs(sin(t * 5 + seed));
                for (int i = -1; i < 2; i += 2) {
                    c.save(); c.rotate(i * (38 + hit)); fill(i < 0 ? 0xFFE5383B : 0xFF14A673); box(-1.7f, -12, 1.7f, 12, 1.6f);
                    fill(GOLD); for (int k = -2; k < 3; k++) c.drawRect(-1.7f, k * 4.4f - .7f, 1.7f, k * 4.4f + .7f, p); c.restore();
                }
                break;
            case GARBO:
                fill(0x44FFC53D); dot(0, 1, 11.5f);
                fill(0xFFBF5324); to(-4, -6).cubicTo(-13, -2, -10, 11, 0, 11); q.cubicTo(10, 11, 13, -2, 4, -6); q.close(); draw(); box(-5.6f, -8.4f, 5.6f, -5.4f, 1.2f);
                fill(0xFFFFE07A); for (int k = 0; k < 3; k++) for (int i = -2; i < 3; i++) if (Math.abs(i) + (k == 2 ? 1 : 0) < 3) dot(i * 3.1f, -1.6f + k * 3.8f, .95f + .3f * sin(t * 6 + i + k * 2));
                fill(0xFFFF9F1C); flame(0, -8.4f, 3, t, seed);
                break;
            case BOW:
                line(0xFFFFC53D, 1.8f); to(-3, -11).cubicTo(9, -8, 9, 8, -3, 11); draw(); line(0xCCFFFFFF, .6f); seg(-3, -11, -6, 0); seg(-6, 0, -3, 11);
                line(0xFFFFE9B0, 1.2f); seg(-9, 0, 11, 0); fill(0xFFFFE9B0); poly(14, 0, 9.6f, -2.6f, 9.6f, 2.6f); poly(-10, 0, -7, -2.4f, -5.6f, 0, -7, 2.4f);
                break;
            case DIYA:
                fill(0x33FFC53D); dot(0, -3.5f, 9 + sin(t * 7 + seed));
                flame(0, 1.6f, 5.4f, t, seed);
                fill(0xFFC4622D); to(-10.5f, 1).cubicTo(-7, 11, 7, 11, 10.5f, 1); q.cubicTo(5, 3.6f, -5, 3.6f, -10.5f, 1); draw();
                fill(0xFFE38B4F); c.save(); c.scale(1, .22f); dot(0, 8, 9.4f); c.restore();
                fill(GOLD); for (int i = -2; i < 3; i++) dot(i * 3, 6 - Math.abs(i) * .7f, .75f);
                break;
            case RANGOLI:
                for (int k = 3; k > 0; k--) { fill(GAY[(k + seed) % GAY.length]); int n = 8; for (int i = 0; i < n; i++) { c.save(); c.rotate(i * 45 + k * 22.5f + turn); to(0, 0).cubicTo(-2.2f, -1.6f * k, -2, -3.2f * k, 0, -3.9f * k); q.cubicTo(2, -3.2f * k, 2.2f, -1.6f * k, 0, 0); draw(); c.restore(); } }
                fill(WHITE); dot(0, 0, 1.5f);
                break;
            case CONE:
                fill(0xFF7C4DFF); poly(0, -11, 8, 8, -8, 8); line(GOLD, 1.6f); seg(-2.6f, -4, 3.8f, -1.6f); seg(-5, 1.8f, 5.8f, 4.6f);
                fill(0xFFFF5D8F); dot(0, -11, 3); fill(WHITE); box(-9.4f, 6.4f, 9.4f, 9.6f, 1.6f);
                break;
            case BIT:
                fill(col); c.save(); c.scale(1, cos(t * 4 + seed)); box(-6, -3.4f, 6, 3.4f, 1.2f); c.restore();
                break;
            case PETAL:
                fill(seed % 2 == 0 ? 0xFFFF8A3D : 0xFFFFC53D); c.save(); c.scale(1, .55f + .45f * sin(t * 2.4f + seed)); to(0, -8).cubicTo(-7, -3, -5, 6, 0, 8); q.cubicTo(5, 6, 7, -3, 0, -8); draw(); c.restore();
                break;
            default: // FIRE: udti chingaari
                fill(0x44FF9F1C); dot(0, 0, 8); fill(0xFFFFD166); dot(0, 0, 3.4f);
        }
        c.restore();
    }

    private void band(float y, float w) {
        q.moveTo(-9, y); q.cubicTo(-4, y - 2.2f - w, 3, y + 2.2f + w, 11, y - .4f); q.lineTo(11, y + 4.3f); q.cubicTo(3, y + 6.9f + w, -4, y + 2.5f - w, -9, y + 4.7f); q.close();
    }
    private void star(float x, float y, float R, float r, int n) {
        q.rewind();
        for (int i = 0; i < n * 2; i++) { double z = -Math.PI / 2 + i * Math.PI / n; float k = i % 2 == 0 ? R : r; if (i == 0) q.moveTo(x + k * cos(z), y + k * sin(z)); else q.lineTo(x + k * cos(z), y + k * sin(z)); }
        q.close(); draw();
    }
    private void drop(float x, float y, float s) { to(x, y - s).cubicTo(x + s, y - s * .6f, x + s, y + s * .7f, x, y + s * .85f); q.cubicTo(x - s, y + s * .7f, x - s, y - s * .6f, x, y - s); draw(); }
    private void flame(float x, float y, float s, float t, int seed) {
        float k = 1 + .1f * sin(t * 11 + seed * 2), lean = s * .16f * sin(t * 6 + seed);
        fill(0xFFFF9F1C); to(x, y).cubicTo(x - s * .95f, y - s * .5f, x - s * .35f, y - s * 1.2f, x + lean, y - s * 2 * k); q.cubicTo(x + s * .35f, y - s * 1.2f, x + s * .95f, y - s * .5f, x, y); draw();
        fill(0xFFFFF3B0); to(x, y - s * .1f).cubicTo(x - s * .45f, y - s * .45f, x - s * .15f, y - s * .8f, x + lean * .5f, y - s * 1.2f * k); q.cubicTo(x + s * .15f, y - s * .8f, x + s * .45f, y - s * .45f, x, y - s * .1f); draw();
    }

    // ---------------------------------------------------------------- bade hisse

    /** Poori jagah par halke tukde: baraf, patang, phool, chingaari. */
    void fly(int id, Canvas k, float w, float h, float t, int n, float size, float alpha) {
        c = k;
        boolean up = id == DIWALI || id == DUSSEHRA || id == REPUBLIC || id == INDEPENDENCE, side = id == UTTARAYAN, still = id == EID || id == SHIVRATRI;
        for (int i = 0; i < n; i++) {
            float sp = .045f + .05f * rnd(i + 40), ph = rnd(i + 9), g = (ph + t * sp) % 1, x, y, z = size * (.6f + .8f * rnd(i + 70));
            int kind = FLY[id][i % 3 == 2 ? 1 : 0];
            float turn = sin(t * (.6f + rnd(i)) + i) * 26;
            if (kind == SNOW || kind == LEAF) turn = t * 22 * (i % 2 == 0 ? 1 : -1) + i * 50;
            if (still) { x = rnd(i + 200) * w; y = rnd(i + 300) * h * (kind == LEAF ? 1 : .8f) + 8 * d * sin(t * .7f + i); if (kind == LEAF) y = -z + g * (h + 2 * z); }
            else if (side) { x = -z * 2 + g * (w + z * 4); y = h * (.08f + .75f * rnd(i + 5)) + 16 * d * sin(t * 1.3f + i); if (i % 2 == 1) x = w - x; }
            else { x = rnd(i + 200) * w + 18 * d * sin(t * .8f + i * 2); y = -z * 1.5f + g * (h + z * 3); if (up) y = h - y; }
            a = alpha * (still ? .55f + .45f * sin(t * 1.6f + i) : clamp(Math.min(g, 1 - g) * 9));
            if (a > .02f) sprite(kind, x, y, z, turn, t, i);
        }
        a = 1;
    }

    /** Aasman me phootte fatakde. */
    private void burst(float w, float h, float t, int n, float r) {
        for (int i = 0; i < n; i++) {
            float len = 1.9f, u = t / len + i * .37f, g = u - (float) Math.floor(u);
            int turn = (int) Math.floor(u) * 7 + i * 13;
            float x = w * (.1f + .8f * rnd(turn)), y = h * (.12f + .5f * rnd(turn + 5)), e = 1 - (1 - g) * (1 - g) * (1 - g), keep = a;
            a = keep * clamp((1 - g) * 1.8f);
            fill(GAY[(turn & 0xffff) % GAY.length]);
            for (int k = 0; k < 14; k++) for (int m = 0; m < 3; m++) {
                float s = r * e * (1 - m * .16f);
                dot(x + s * cos(k * Math.PI / 7), y + s * sin(k * Math.PI / 7) + r * .35f * g * g, (2.2f - m * .55f) * d * (1.1f - g * .5f));
            }
            a = keep;
        }
    }

    /** Upar se latakta toran: roshni ki ladi, phool, laltein, patang. */
    void garland(int id, Canvas k, float w, float h, float t) {
        c = k;
        a = 1;
        int n = Math.max(6, Math.round(w / (46 * d)));
        float step = w / n, sag = h * .24f, z = h * .62f;
        boolean flowers = HANG[id] == FLOWER;
        line(id == CHRISTMAS ? 0xFF1B7447 : id == UTTARAYAN ? 0x99888888 : 0xFFC98A2B, 1.4f * d);
        q.rewind();
        q.moveTo(0, h * .06f);
        for (int i = 0; i < n; i++) q.quadTo((i + .5f) * step, h * .06f + sag * 2, (i + 1) * step, h * .06f);
        draw();
        for (int i = 0; i < n; i++) {
            float x = (i + .5f) * step, y = h * .06f + sag, turn = sin(t * 1.9f + i * .9f) * 9;
            if (flowers) for (int m = 0; m < 5; m++) { float u = (m + .5f) / 5, yy = h * .06f + 4 * sag * u * (1 - u); sprite(FLOWER, (i + u) * step, yy + h * .06f, h * .36f, 0, t, i); }
            if (flowers) { sprite(LEAF, x, y + h * .42f, h * .42f, 180 + turn, t, i); continue; }
            c.save(); c.translate(x, y); c.rotate(turn);
            if (HANG[id] == BALL && i % 2 == 0) { // tim-timate bulb
                float on = .45f + .55f * clamp(sin(t * 4 + i * 1.3f) + .5f);
                a = .3f * on; fill(GAY[i % 7]); dot(0, z * .4f, z * .55f); a = .5f + .5f * on; fill(GAY[i % 7]); dot(0, z * .42f, z * .26f); a = 1; fill(0xFF6B625D); box(-z * .1f, 0, z * .1f, z * .2f, 1);
            } else sprite(HANG[id], 0, z * .5f, z, 0, t, i + 1);
            c.restore();
        }
    }

    /** Logo ya bag ke kone par baithne wala nishan. s = logo ki chaudai. */
    void mark(int id, Canvas k, float left, float top, float s, float t) {
        c = k;
        a = 1;
        if (id == CHRISTMAS) sprite(HAT, left + s * .3f, top + s * .02f, s * .74f, -16, t, 1);
        else if (id == NEW_YEAR) sprite(CONE, left + s * .76f, top, s * .56f, 20, t, 1);
        else if (id == RAKHI) sprite(THREAD, left + s * .82f, top + s * .1f, s * .5f, 12, t, 1);
        else sprite(MARK[id], left + s * .88f, top + s * .1f, s * .62f, id == JANMASHTAMI || id == SHIVRATRI ? 18 : 0, t, 4);
    }

    void icon(int id, Canvas k, float x, float y, float s, float t) { c = k; a = 1; sprite(MARK[id], x, y, s, 0, t, 4); }

    /** Bada drishya. Banner me baayein taraf text ke liye khaali, splash (tall) me neeche aur upar. */
    void scene(int id, Canvas k, float w, float h, float t, float alpha, boolean tall) {
        c = k;
        a = alpha;
        float m = Math.min(w, h), gx = tall ? w * .5f : w - Math.min(m * .52f, w * .24f), base = h, z = tall ? m * .52f : Math.min(m * .74f, w * .3f), gy = tall ? h * .2f : h * .5f;
        switch (id) {
            case CHRISTMAS:
                hill(w, h, tall ? .09f : .2f, 0xFFF3FAF7);
                if (tall) base = h * .925f; else base = h * .9f;
                sprite(TREE, tall ? w * .16f : gx, base - z * (tall ? .3f : .5f), z * (tall ? .72f : 1), 0, t, 1);
                if (tall) sprite(TREE, w * .87f, base - z * .22f, z * .5f, 0, t, 2);
                sprite(GIFT, tall ? w * .33f : gx - z * .56f, base - z * .1f, z * .27f, 0, t, 0);
                sprite(GIFT, tall ? w * .73f : gx + z * .48f, base - z * .08f, z * .22f, 0, t, 4);
                if (tall) sprite(MOON, w * .8f, h * .12f, z * .3f, 0, t, 1);
                break;
            case NEW_YEAR:
                burst(w, tall ? h * .55f : h * 1.25f, t, tall ? 5 : 4, m * (tall ? .24f : .34f));
                break;
            case UTTARAYAN:
                for (int i = 0; i < (tall ? 5 : 3); i++) {
                    float x = tall ? w * (.14f + .19f * i) : gx + (i - 1.15f) * z * .54f, y = (tall ? h * (.1f + .12f * rnd(i + 2)) : h * (.34f + .2f * rnd(i + 2))) + 6 * d * sin(t * 1.5f + i);
                    line(0x77FFFFFF, .8f * d); to(x, y).quadTo(x + 20 * d, h * .7f, w * (.3f + .1f * i), h); draw();
                    sprite(KITE, x, y, z * (tall ? .42f : .5f), 12 * sin(t * 1.4f + i * 2), t, i * 2 + 1);
                }
                break;
            case REPUBLIC: case INDEPENDENCE:
                sprite(FLAG, gx, gy, z * (tall ? .8f : .95f), 0, t, 1);
                for (int i = tall ? 0 : 2; i < 4; i++) sprite(BALLOON, tall ? w * (.1f + .27f * i) : gx + z * (i - 1.5f) * .5f, (tall ? h * (i % 3 == 0 ? .25f : .36f) : h * (i % 3 == 0 ? .5f : .78f)) + 5 * d * sin(t * 1.6f + i * 2), z * .3f, 6 * sin(t + i), t, i);
                break;
            case EID:
                sprite(MOON, gx, gy - (tall ? h * .04f : 0), z * .72f, -14, t, 1);
                for (int i = 0; i < 4; i++) { float x = tall ? w * (.1f + .265f * i) : gx + z * (i - 1.5f) * .48f, y = (i % 3 == 0 ? .28f : .16f) * (tall ? h * .7f : h * 1.3f); if (!tall && i % 3 != 0) continue; line(0x88F6C445, d); seg(x, 0, x, y - z * .17f); sprite(LAMP, x, y, z * .36f, 5 * sin(t * 1.3f + i), t, i); }
                skyline(w, h, tall ? .1f : .24f);
                break;
            case SHIVRATRI:
                mountain(w, h, tall ? .2f : .55f);
                sprite(TRISHUL, tall ? w * .82f : gx + z * .1f, tall ? h * .83f : h * .5f, z * (tall ? .62f : .95f), 0, t, 1);
                sprite(DAMRU, tall ? w * .82f : gx + z * .1f, tall ? h * .81f : h * .5f, z * .28f, 0, t, 1);
                sprite(MOON, tall ? w * .22f : gx - z * .5f, tall ? h * .14f : h * .24f, z * .32f, 0, t, 1);
                break;
            case HOLI:
                for (int i = 0; i < (tall ? 12 : 7); i++) {
                    float g = clamp(t * 1.8f - i * .16f), pop = g * (1 + .25f * sin(Math.PI * g));
                    float x = tall ? w * rnd(i * 5 + 1) : gx + z * (rnd(i * 5 + 1) - .5f) * 1.5f, y = tall ? h * (i % 2 == 0 ? .05f + .24f * rnd(i + 8) : .72f + .26f * rnd(i + 8)) : h * (.1f + .85f * rnd(i + 8));
                    a = alpha * .92f; sprite(SPLAT, x, y, z * (.3f + .34f * rnd(i + 60)) * pop, 0, t, i);
                }
                break;
            case RAKHI:
                line(0xFFFFC53D, 2.4f * d); to(tall ? 0 : gx - z, gy + 6 * d * sin(t)).quadTo(gx, gy - 8 * d, w, gy + 6 * d * sin(t + 1)); draw();
                sprite(THREAD, gx, gy, z * (tall ? .66f : .82f), 5 * sin(t * 1.2f), t, 1);
                break;
            case JANMASHTAMI:
                line(0xFFE9D8B4, 1.6f * d); seg(tall ? w * .5f : gx, 0, tall ? w * .5f : gx, gy - z * .2f);
                sprite(POT, gx, gy + z * .1f, z * .64f, 5 * sin(t * 1.5f), t, 1);
                sprite(FEATHER, tall ? w * .2f : gx + z * .36f, tall ? h * .84f : h * .7f, z * (tall ? .62f : .46f), (tall ? -18 : 20) + 4 * sin(t * 1.3f), t, 1);
                if (tall) sprite(FEATHER, w * .82f, h * .84f, z * .62f, 18 - 4 * sin(t * 1.3f), t, 1);
                break;
            case GANESH:
                fill(0x33FFE08A); dot(gx, gy, z * (.52f + .02f * sin(t * 2)));
                for (int i = 0; i < 12; i++) sprite(FLOWER, gx + z * .5f * cos(i * Math.PI / 6 + t * .16f), gy + z * .5f * sin(i * Math.PI / 6 + t * .16f), z * .17f, 0, t, i);
                sprite(MODAK, gx, gy, z * .5f, 0, t, 1);
                break;
            case NAVRATRI:
                for (int i = 0; i < 10; i++) { double r = i * Math.PI / 5 + t * .5f; sprite(STICKS, gx + z * .56f * cos(r), gy + z * .5f * sin(r), z * .2f, 0, t, i); }
                sprite(GARBO, gx, gy, z * .62f, 0, t, 1);
                break;
            case DUSSEHRA:
                fill(0x55FFB703); dot(gx, gy, z * (.44f + .02f * sin(t * 2)));
                sprite(BOW, gx + 4 * d * sin(t * 2.2f), gy, z * .86f, -32, t, 1);
                break;
            case DIWALI:
                if (tall) burst(w, h * .5f, t, 3, m * .2f);
                for (int i = 0; i < (tall ? 6 : 3); i++) sprite(DIYA, tall ? w * (.09f + .165f * i) : gx + (i - 1) * z * .5f, tall ? h * .93f - (i % 2) * h * .02f : h * (i == 1 ? .74f : .68f), z * (tall ? .24f : i == 1 ? .52f : .36f), 0, t, i * 3);
                if (tall) sprite(RANGOLI, w * .5f, h * .15f, z * .6f, t * 6, t, 1); else sprite(RANGOLI, gx, h * .26f, z * .46f, t * 6, t, 1);
                break;
            default:
        }
        a = 1;
    }

    private void hill(float w, float h, float part, int col) {
        fill(col); to(0, h * (1 - part * .8f)).cubicTo(w * .3f, h * (1 - part * 1.25f), w * .55f, h * (1 - part * .5f), w, h * (1 - part)); q.lineTo(w, h); q.lineTo(0, h); q.close(); draw();
    }
    private void mountain(float w, float h, float part) {
        fill(0xFF6E7BB8); poly(w * .1f, h, w * .52f, h * (1 - part), w * .95f, h); fill(0xFFE9EEFF);
        poly(w * .52f, h * (1 - part), w * .62f, h * (1 - part * .74f), w * .55f, h * (1 - part * .8f), w * .5f, h * (1 - part * .7f), w * .45f, h * (1 - part * .8f), w * .415f, h * (1 - part * .75f));
        fill(0xFF2A356F); poly(-w * .1f, h, w * .22f, h * (1 - part * .5f), w * .55f, h); poly(w * .5f, h, w * .84f, h * (1 - part * .42f), w * 1.1f, h);
    }
    private void skyline(float w, float h, float part) {
        fill(0xFF062E33);
        float u = h * part, r = u * .42f, y = h - u * .42f, x = w * .5f;
        c.drawRect(0, h - u * .3f, w, h, p);
        c.drawRect(x - r * 1.3f, y, x + r * 1.3f, h, p);
        to(x - r, y).cubicTo(x - r * 1.25f, y - r * .8f, x - r * .3f, y - r, x, y - r * 1.5f); q.cubicTo(x + r * .3f, y - r, x + r * 1.25f, y - r * .8f, x + r, y); q.close(); draw();
        for (int i = -1; i < 2; i += 2) { float mx = x + i * r * 2.1f; c.drawRect(mx - r * .16f, y - r * .9f, mx + r * .16f, h, p); poly(mx - r * .26f, y - r * .85f, mx + r * .26f, y - r * .85f, mx, y - r * 1.5f); }
    }
}
