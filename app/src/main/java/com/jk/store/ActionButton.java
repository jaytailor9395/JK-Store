package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.os.SystemClock;
import android.view.View;
import android.view.accessibility.AccessibilityNodeInfo;
import java.util.HashMap;
import java.util.Map;

/**
 * Install button jo kabhi badalta nahi, bas roop badalta hai:
 * patti -> gola -> bharta ring aur girta teer -> ghoomta ring -> teer hi tick ban jaata hai -> phir "Open" patti.
 */
@SuppressLint("ViewConstructor")
final class ActionButton extends View {
    private static final int WAIT = 0, LOAD = 1, PUT = 2, DONE = 3;
    private static final long CHEER = 1000;

    /** Screen dobara bane tab bhi animation wahin se chale, isliye har app ka haal yahan. */
    private static final class Look {
        int mode = WAIT;
        float round, fill, spin, tick; // 0..1
        long doneAt;
    }

    private static final Map<String, Look> LOOKS = new HashMap<>();

    private final BaseActivity a;
    private final App app;
    private final boolean wide;
    private final Look k;
    private final float d;
    private final Paint fill = new Paint(Paint.ANTI_ALIAS_FLAG), line = new Paint(Paint.ANTI_ALIAS_FLAG), text = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path mark = new Path();
    private final int accent, soft, onAccent, muted, surface;
    private String label = "";
    private boolean solid, dead;
    private int percent, held; // held: 0 chal raha, 1 ruka, 2 line me
    private long last;

    String extra = ""; // "115.6 MB": sirf install aur update se pehle
    boolean again; // wahi version, par ek baar JK Store ke haath se

    ActionButton(BaseActivity a, App app, boolean wide) { this(a, app, wide, false); }

    ActionButton(BaseActivity a, App app, boolean wide, boolean again) {
        super(a);
        this.a = a;
        this.app = app;
        this.wide = wide;
        this.again = again;
        Look l = LOOKS.get(app.pkg);
        if (l == null) LOOKS.put(app.pkg, l = new Look());
        k = l;
        d = getResources().getDisplayMetrics().density;
        accent = a.col(R.color.accent);
        soft = a.col(R.color.accent_soft);
        onAccent = a.col(R.color.on_accent);
        muted = a.col(R.color.muted);
        surface = a.col(R.color.surface);
        line.setStyle(Paint.Style.STROKE);
        line.setStrokeCap(Paint.Cap.ROUND);
        line.setStrokeJoin(Paint.Join.ROUND);
        text.setTypeface(BaseActivity.BOLD);
        text.setTextSize(14 * getResources().getDisplayMetrics().scaledDensity);
        text.setTextAlign(Paint.Align.CENTER);
        setFocusable(true);
        setOnClickListener(v -> tap());
        setOnLongClickListener(v -> { if (k.mode != LOAD) return false; a.loadMenu(app, this); return true; });
        refresh();
        if (k.mode == WAIT) k.round = 0;
    }

    private void tap() {
        if (k.mode == PUT) { InstallReceiver.nudge(a, app); return; } // popup kisi wajah se na khula ho
        if (dead || k.mode == DONE) return;
        a.buzz(this);
        if (k.mode == LOAD) { if (held == 0) Installer.pause(app); else if (held == 1) Installer.start(a, app); else Installer.cancel(a, app); }
        else if (solid) a.tapInstall(app);
        else Installer.open(a, app);
    }

    /** Installer ki haalat badli. */
    void refresh() {
        int s = Installer.state(app.pkg);
        long have = app.installed(a);
        String was = label;
        dead = false;
        held = s == Installer.PAUSED ? 1 : s == Installer.WAITING ? 2 : 0;
        if (held > 0) {
            Installer.Job j = Installer.job(app.pkg);
            s = j == null ? 0 : j.percent();
        }
        if (s == Installer.INSTALLING) {
            k.mode = PUT;
        } else if (s >= 0) {
            if (k.mode != LOAD) { k.fill = 0; k.tick = 0; k.spin = 0; }
            k.mode = LOAD;
            percent = s;
        } else {
            boolean old = again && Origin.needs(a, app), ready = !old && (have >= app.versionCode || have >= 0 && app.skipped(a));
            if (k.mode == PUT && ready && Compat.animationsOn()) {
                k.mode = DONE;
                k.doneAt = SystemClock.uptimeMillis();
                a.cheer(this);
            } else if (k.mode != DONE || !ready) {
                k.mode = WAIT;
            }
            dead = !ready && !app.supported();
            solid = !ready && !dead;
            label = Lang.t(ready ? "Open" : dead ? "Not supported" : old ? "JK Store se verify karo" : have >= 0 ? "Update" : "Install");
        }
        if (label.isEmpty()) label = Lang.t("Install");
        setEnabled(!dead);
        setContentDescription(k.mode == LOAD ? held == 1 ? Lang.f("Aage badhao · %d%%", percent) : held == 2 ? Lang.t("Line me hai") : Lang.f("Roko · %d%%", percent) : k.mode == PUT ? Lang.t("Installing…") : null);
        if (!label.equals(was)) requestLayout();
        last = 0;
        invalidate();
    }

    /** Screen reader ke liye ye ek saada button hai. */
    @Override public void onInitializeAccessibilityNodeInfo(AccessibilityNodeInfo i) {
        super.onInitializeAccessibilityNodeInfo(i);
        i.setClassName("android.widget.Button");
        if (k.mode == WAIT || k.mode == DONE) i.setText(label);
    }

    @Override protected void onMeasure(int w, int h) {
        int want = (int) Math.max(92 * d, text.measureText(label) + 32 * d);
        setMeasuredDimension(resolveSize(want, w), (int) ((extra.isEmpty() ? wide ? 48 : 40 : 54) * d));
    }

    private static float mix(float a, float b, float p) { return a + (b - a) * p; }

    static int blend(int a, int b, float p) {
        int r = 0;
        for (int s = 0; s < 32; s += 8) r |= Math.round(mix((float) (a >>> s & 255), (float) (b >>> s & 255), p)) << s;
        return r;
    }

    /** Naram tareeke se manzil ki taraf; jaldi shuru, dheere ant. */
    private static float near(float v, float to, float dt, float speed) {
        float n = to + (v - to) * (float) Math.exp(-dt * speed);
        return Math.abs(n - to) < .003f ? to : n;
    }

    @Override protected void onDraw(Canvas c) {
        long now = SystemClock.uptimeMillis();
        float dt = last == 0 ? .016f : Math.min(.05f, (now - last) / 1000f);
        last = now;
        long since = now - k.doneAt;
        if (k.mode == DONE && since > CHEER) k.mode = WAIT;
        float round = k.mode == WAIT ? 0 : 1, full = k.mode == LOAD ? percent / 100f : 1;
        float spin = k.mode == PUT ? 1 : 0, tick = k.mode == DONE ? 1 : k.mode == WAIT ? k.tick : 0;
        if (Compat.animationsOn()) {
            k.round = near(k.round, round, dt, 11);
            k.fill = near(k.fill, full, dt, 9);
            k.spin = near(k.spin, spin, dt, 8);
            k.tick = near(k.tick, tick, dt, 12);
        } else {
            k.round = round; k.fill = full; k.spin = spin; k.tick = tick;
        }
        if (k.mode == WAIT && k.round == 0) k.tick = 0;
        paint(c, now / 1000f % 3600);
        if (k.mode != WAIT && (held == 0 || k.round < 1 || k.fill != full) || k.mode == WAIT && k.round > 0) postInvalidateOnAnimation(); else last = 0;
    }

    private void paint(Canvas c, float t) {
        float w = getWidth(), h = getHeight(), cx = w / 2, cy = h / 2, o = k.round;
        // Khushi: gola ek baar halka sa phoolta hai.
        float cheer = k.mode == DONE ? Math.min(1, (SystemClock.uptimeMillis() - k.doneAt) / 420f) : 0;
        float pop = 1 + .1f * (float) Math.sin(Math.PI * cheer);
        float half = mix(w / 2, h / 2 - 2 * d, o), tall = mix(h / 2, h / 2 - 2 * d, o) * (o > .9f ? Math.min(pop, h / (h - 4 * d)) : 1);
        if (o > .9f) half = Math.max(half, tall);

        int idle = dead ? surface : solid ? accent : soft;
        int bg = blend(blend(idle, soft, o), accent, k.tick * o);
        fill.setColor(bg);
        float corner = mix(wide ? Math.min(tall, 26 * d) : 13 * d, tall, Math.min(1, o * 1.6f));
        c.drawRoundRect(cx - half, cy - tall, cx + half, cy + tall, corner, corner, fill);

        float words = Math.max(0, 1 - 2.4f * o);
        if (words > 0) {
            int ink = dead ? muted : solid ? onAccent : accent;
            text.setColor(ink);
            text.setAlpha((int) (255 * words));
            String say = solid && !extra.isEmpty() ? label + "  ·  " + extra : label;
            if (text.measureText(say) > w - 24 * d) say = label;
            c.drawText(say, cx, cy - (text.ascent() + text.descent()) / 2, text);
        }
        float in = Math.max(0, (o - .45f) / .55f);
        if (in == 0) return;

        // Ring: download me bharta hai, install me ghoomta hai, ant me gole me ghul jaata hai.
        float r = h / 2 - 5 * d, ring = in * (1 - k.tick);
        if (ring > 0) {
            line.setStrokeWidth(3 * d);
            line.setColor(accent);
            line.setAlpha((int) (50 * ring));
            c.drawCircle(cx, cy, r, line);
            line.setAlpha((int) (255 * ring));
            float sweep = mix(360 * k.fill, 95 + 45 * (float) Math.sin(t * 4), k.spin);
            c.drawArc(cx - r, cy - r, cx + r, cy + r, -90 + k.spin * (t * 330 % 360), Math.max(1, sweep), false, line);
        }

        if (held > 0 && k.tick == 0 && k.spin < .1f) { // ruka hua: tikon; line me: teen bindu
            float v = h / 40;
            fill.setColor(accent);
            fill.setAlpha((int) (255 * in));
            if (held == 2) for (int i = -1; i <= 1; i++) c.drawCircle(cx + i * 5.5f * v, cy, 1.9f * v, fill);
            else {
                mark.rewind();
                mark.moveTo(cx - 3.6f * v, cy - 6 * v);
                mark.lineTo(cx + 6.4f * v, cy);
                mark.lineTo(cx - 3.6f * v, cy + 6 * v);
                mark.close();
                c.drawPath(mark, fill);
            }
            fill.setAlpha(255);
            if (wide) side(c, cx, cy, w, h, in);
            return;
        }

        // Teer (3 bindu) hi tick ban jaata hai.
        float fall = t * 1.5f % 1, g = k.tick, u = h / 40;
        float drop = (1 - g) * (1 - k.spin) * mix(-5, 5, fall) * u, dim = mix((float) Math.sin(Math.PI * fall), 1, Math.max(g, k.spin));
        float bob = k.spin * (1 - g) * (float) Math.sin(t * 7) * 1.5f * u;
        line.setStrokeWidth(2.4f * u);
        line.setColor(blend(accent, onAccent, g));
        line.setAlpha((int) (255 * in * dim));
        c.save();
        c.translate(cx, cy + drop + bob);
        mark.rewind();
        mark.moveTo(mix(-5, -6, g) * u, mix(0, .5f, g) * u);
        mark.lineTo(mix(0, -1.7f, g) * u, 5 * u);
        mark.lineTo(mix(5, 6.5f, g) * u, mix(0, -4.5f, g) * u);
        c.drawPath(mark, line);
        float stem = (1 - g) * mix(12, 7, k.spin) * u;
        if (stem > u) c.drawLine(0, 4 * u, 0, 5 * u - stem, line);
        c.restore();

        if (wide) { // bade button me gole ke dono taraf likha hua
            if (k.spin < .5f) side(c, cx, cy, w, h, in * (1 - g));
        }
    }

    private void side(Canvas c, float cx, float cy, float w, float h, float show) {
        text.setColor(accent);
        text.setAlpha((int) (255 * show));
        c.drawText(Math.round(k.fill * 100) + "%", cx + h / 2 + (w / 2 - h / 2) / 2, cy - (text.ascent() + text.descent()) / 2, text);
    }
}
