package com.jk.store;

import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;

/** Neeche khinchne par jo aata hai: bag ki jagah rickshaw, patang ya ball. Sab 100 x 100 me, khud bana hua. */
final class Puller {
    static final String[] NAMES = {"JK bag", "Rickshaw", "Patang", "Cricket ball"};
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path path = new Path();
    private final float k; // 1 unit = kitne px

    Puller(float size) { k = size / 100; p.setStrokeCap(Paint.Cap.ROUND); p.setStrokeJoin(Paint.Join.ROUND); }

    private void fill(int color) { p.setStyle(Paint.Style.FILL); p.setColor(color); }
    private void line(int color, float w) { p.setStyle(Paint.Style.STROKE); p.setColor(color); p.setStrokeWidth(w * k); }

    private Path way(float... v) {
        path.rewind();
        path.moveTo(v[0] * k, v[1] * k);
        for (int i = 2; i < v.length; i += 2) path.lineTo(v[i] * k, v[i + 1] * k);
        path.close();
        return path;
    }

    /** cx, cy beech; t second; go = chal raha hai (0..1). */
    void draw(Canvas c, int kind, float cx, float cy, float zoom, float t, float go) {
        c.save();
        c.translate(cx, cy);
        c.scale(zoom, zoom);
        if (kind == 1) rickshaw(c, t, go);
        else if (kind == 2) kite(c, t);
        else ball(c, t, go);
        c.restore();
    }

    private void rickshaw(Canvas c, float t, float go) {
        float hop = go * (float) Math.sin(t * 22) * 1.2f * k;
        c.save();
        c.translate(0, hop);
        fill(0xFFF5A524); // chhat
        path.rewind();
        path.moveTo(-42 * k, -8 * k);
        path.cubicTo(-42 * k, -34 * k, -30 * k, -38 * k, -8 * k, -38 * k);
        path.cubicTo(14 * k, -38 * k, 24 * k, -28 * k, 30 * k, -8 * k);
        path.close();
        c.drawPath(path, p);
        fill(0xFFD8EFF1); // kaanch aur khidki
        c.drawPath(way(6, -30, 14, -28, 24, -8, 6, -8), p);
        fill(0xFF26324A);
        c.drawRoundRect(-32 * k, -29 * k, 0, -8 * k, 5 * k, 5 * k, p);
        fill(0xFF1B7447); // neeche ka hara
        path.rewind();
        path.moveTo(-44 * k, -8 * k);
        path.lineTo(31 * k, -8 * k);
        path.cubicTo(42 * k, -4 * k, 45 * k, 6 * k, 44 * k, 18 * k);
        path.lineTo(-44 * k, 18 * k);
        path.close();
        c.drawPath(path, p);
        fill(0xFFFFE9B8);
        c.drawCircle(38 * k, 5 * k, 4.5f * k, p);
        line(0xFFF5A524, 4);
        c.drawLine(-42 * k, 5 * k, 28 * k, 5 * k, p);
        c.restore();
        for (int i = 0; i < 2; i++) { // pahiye
            float x = (i == 0 ? -25 : 28) * k, y = 21 * k;
            fill(0xFF17130F);
            c.drawCircle(x, y, 11 * k, p);
            fill(0xFFE6DFDA);
            c.drawCircle(x, y, 5 * k, p);
            line(0xFF17130F, 2);
            float q = go * t * 12;
            c.drawLine(x - 5 * k * (float) Math.cos(q), y - 5 * k * (float) Math.sin(q), x + 5 * k * (float) Math.cos(q), y + 5 * k * (float) Math.sin(q), p);
        }
    }

    private void kite(Canvas c, float t) {
        c.save();
        c.rotate((float) Math.sin(t * 3.4f) * 9, 0, 0);
        fill(0xFFC8321A);
        c.drawPath(way(0, -42, 32, -8, 0, -8), p);
        fill(0xFFF5A524);
        c.drawPath(way(0, -42, -32, -8, 0, -8), p);
        fill(0xFF0E7C86);
        c.drawPath(way(-32, -8, 0, 28, 0, -8), p);
        fill(0xFF26324A);
        c.drawPath(way(32, -8, 0, 28, 0, -8), p);
        fill(0xFFC8321A);
        c.drawPath(way(0, 25, 10, 40, -10, 40), p);
        line(0xFFFFFFFF, 1.6f);
        c.drawLine(0, -42 * k, 0, 28 * k, p);
        path.rewind();
        path.moveTo(-32 * k, -8 * k);
        path.quadTo(0, -34 * k, 32 * k, -8 * k);
        c.drawPath(path, p);
        c.restore();
    }

    private void ball(Canvas c, float t, float go) {
        c.save();
        c.rotate(go * t * 300 % 360, 0, 0);
        fill(0xFFB3261E);
        c.drawCircle(0, 0, 36 * k, p);
        line(0xFFFBE6E0, 3);
        for (int s = -1; s <= 1; s += 2) c.drawLine(s * 4 * k, -34 * k, s * 4 * k, 34 * k, p);
        line(0xFFFBE6E0, 2);
        for (int i = -4; i <= 4; i++) for (int s = -1; s <= 1; s += 2) c.drawLine(s * 9 * k, i * 7 * k - 2 * k, s * 14 * k, i * 7 * k + 2 * k, p);
        c.restore();
        fill(0x30FFFFFF); // roshni ghoomti nahi
        c.drawCircle(-13 * k, -14 * k, 9 * k, p);
    }
}
