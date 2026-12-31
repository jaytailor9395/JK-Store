package com.jk.store;

import android.annotation.SuppressLint;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.os.SystemClock;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import org.json.JSONObject;

/** "Kaam chal raha hai": store/com.jk.store/maintenance.json me "on": true karte hi. Baaki JK apps jaisi hi file. */
@SuppressLint("ViewConstructor")
final class Shut extends ScrollView {
    private static volatile JSONObject now = new JSONObject();

    static void parse(JSONObject o) { now = o == null ? new JSONObject() : o; }

    /** until nikal gaya ho to apne aap khul jaata hai; samay server ka, na mile to phone ka. */
    static boolean on() {
        JSONObject o = now;
        if (!o.optBoolean("on")) return false;
        long end = end(o), t = Clock.now();
        return end <= 0 || (t > 0 ? t : System.currentTimeMillis()) < end;
    }

    private static long end(JSONObject o) {
        String s = o.optString("until").trim().replace('T', ' ');
        if (s.isEmpty()) return 0;
        for (String f : new String[] {"yyyy-MM-dd HH:mm", "yyyy-MM-dd"}) try {
            java.text.SimpleDateFormat x = new java.text.SimpleDateFormat(f, java.util.Locale.US);
            x.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Kolkata"));
            return x.parse(s).getTime();
        } catch (java.text.ParseException e) { /* agla roop */ }
        return 0;
    }

    private static String words() {
        String en = now.optString("en").trim(), v = Lang.now() == 2 ? now.optString("hi").trim() : Lang.now() == 3 ? now.optString("gu").trim() : en;
        return v.isEmpty() ? en : v;
    }

    final TextView again;
    private final String made;

    Shut(BaseActivity a, Runnable retry) {
        super(a);
        made = now.toString();
        setFillViewport(true);
        setClickable(true);
        setBackgroundColor(a.col(R.color.bg));
        LinearLayout c = a.column();
        c.setGravity(Gravity.CENTER);
        c.setPadding(a.dp(28), a.edge[1] + a.dp(24), a.dp(28), a.edge[3] + a.dp(24));
        c.addView(new Work(a), a.lp(a.dp(190), a.dp(170), 0, 0, 0, 0, 10));
        TextView h = a.text("JK Store me kaam chal raha hai", 25, R.color.ink, true), s = a.text(words().isEmpty() ? "Thodi der me wapas aata hai. Tumhari apps aur data bilkul surakshit hain." : words(), 16, R.color.muted, false);
        h.setGravity(Gravity.CENTER);
        s.setGravity(Gravity.CENTER);
        c.addView(h, BaseActivity.MATCH, BaseActivity.WRAP);
        c.addView(s, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 8, 0, 0));
        long end = end(now);
        if (end > 0) {
            TextView u = a.text(Lang.f("%s tak", Clock.text(end)), 15, R.color.accent, true);
            u.setGravity(Gravity.CENTER);
            c.addView(u, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 10, 0, 0));
        }
        again = a.button("Dobara dekho", true);
        again.setOnClickListener(v -> { a.buzz(v); again.setText(Lang.t("Dekh raha hoon…")); retry.run(); });
        c.addView(again, a.lp(a.dp(220), BaseActivity.WRAP, 0, 0, 24, 0, 0));
        LinearLayout r = a.row();
        r.setGravity(Gravity.CENTER);
        for (App x : Catalog.apps) {
            if (x.installed(a) < 0 || x.pkg.equals(a.getPackageName()) || x.pkg.equals("com.jk.store") || r.getChildCount() == 4) continue;
            View ic = a.icon(x, 56);
            ic.setContentDescription(x.name);
            ic.setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_YES);
            ic.setOnClickListener(v -> { a.buzz(v); Installer.open(a, x); });
            r.addView(ic, a.lp(a.dp(56), a.dp(56), 0, 7, 0, 7, 0));
        }
        if (r.getChildCount() > 0) {
            TextView t = a.text("Tab tak apni apps kholo", 14, R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            c.addView(t, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 34, 0, 12));
            c.addView(r, BaseActivity.MATCH, BaseActivity.WRAP);
        }
        addView(c, new LayoutParams(BaseActivity.MATCH, BaseActivity.WRAP));
    }

    boolean same() { return made.equals(now.toString()); }

    /** JK bag aur ghoomta gear. */
    private static final class Work extends View {
        private final Bag bag = new Bag();
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final int bg, soft;

        Work(BaseActivity a) { super(a); bg = a.col(R.color.bg); soft = a.col(R.color.accent_soft); }

        private void gear(Canvas c, float x, float y, float r, int color, float turn) {
            c.save();
            c.rotate(turn, x, y);
            p.setColor(color);
            for (int i = 0; i < 8; i++) { c.save(); c.rotate(i * 45, x, y); c.drawRoundRect(x - r * .2f, y - r * 1.28f, x + r * .2f, y - r * .7f, r * .1f, r * .1f, p); c.restore(); }
            c.drawCircle(x, y, r, p);
            p.setColor(bg);
            c.drawCircle(x, y, r * .42f, p);
            c.restore();
        }

        @Override protected void onDraw(Canvas c) {
            float w = getWidth(), h = getHeight(), t = Compat.animationsOn() ? SystemClock.uptimeMillis() % 360000 / 1000f : 0;
            p.setColor(soft);
            c.drawCircle(w / 2, h * .52f, h * .46f, p);
            bag.draw(c, w * .46f, h * .5f, h * 1.02f, 1, 1, 2 + 2 * (float) Math.sin(t * 2));
            gear(c, w * .76f, h * .74f, h * .15f, 0xFF0E7C86, t * 40);
            gear(c, w * .9f, h * .5f, h * .1f, 0xFFF5A524, -t * 60);
            if (Compat.animationsOn() && isShown()) postInvalidateOnAnimation();
        }
    }
}
