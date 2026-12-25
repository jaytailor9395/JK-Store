package com.jk.store;

import android.content.Intent;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;
import org.json.JSONObject;

/** Mahine ka hisaab, aur wo apps jo lambe samay se nahi khuli. */
public final class ReportActivity extends PageActivity {
    @Override String title() { return "Meri report"; }

    static String name(String m, String pattern) {
        try {
            return new java.text.SimpleDateFormat(pattern, java.util.Locale.US).format(new java.text.SimpleDateFormat("yyyy-MM", java.util.Locale.US).parse(m));
        } catch (java.text.ParseException e) {
            return m;
        }
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        TextView w = button(Lang.f("JK Rewind %s", Ledger.month(0).substring(0, 4)), true);
        w.setOnClickListener(v -> go(new Intent(this, RewindActivity.class), v, null, 14, col(R.color.accent), 0));
        body.addView(w, lp(MATCH, dp(54), 0, 20, 8, 20, 10));

        long top = 1;
        for (int i = 0; i < 6; i++) { JSONObject o = Ledger.of(this, Ledger.month(i)); top = Math.max(top, o.optLong("install") + o.optLong("update")); }
        LinearLayout c = card();
        c.addView(text("6 mahine", 18, R.color.ink, true));
        LinearLayout bars = row();
        bars.setGravity(Gravity.BOTTOM);
        for (int i = 5; i >= 0; i--) {
            JSONObject o = Ledger.of(this, Ledger.month(i));
            long n = o.optLong("install") + o.optLong("update");
            LinearLayout k = column();
            k.setGravity(Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
            k.addView(center(String.valueOf(n), 13, R.color.ink, true), MATCH, WRAP);
            View b = new View(this);
            b.setBackground(box(i == 0 ? R.color.accent : R.color.accent_soft, 8));
            k.addView(b, lp(dp(28), Math.max(dp(4), (int) (dp(90) * n / top)), 0, 0, 4, 0, 6));
            k.addView(center(name(Ledger.month(i), "MMM"), 12, R.color.muted, false), MATCH, WRAP);
            bars.addView(k, new LinearLayout.LayoutParams(0, dp(140), 1));
        }
        c.addView(bars, lp(MATCH, WRAP, 0, 0, 10, 0, 0));
        c.addView(text("Install aur update ki ginti", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 8, 0, 0));

        for (int i = 0; i < 2; i++) month(Ledger.month(i), i == 0);
        idle();
    }

    private TextView center(String s, int sp, int color, boolean bold) {
        TextView t = text(s, sp, color, bold);
        t.setGravity(Gravity.CENTER);
        return t;
    }

    private void month(String m, boolean now) {
        JSONObject o = Ledger.of(this, m);
        if (o.length() == 0 && !now) return;
        LinearLayout c = card();
        c.addView(text(name(m, "MMMM yyyy") + (now ? "  ·  " + Lang.t("ab tak") : ""), 18, R.color.ink, true), lp(MATCH, WRAP, 0, 0, 0, 0, 8));
        line(c, "Nayi apps", String.valueOf(o.optLong("install")));
        line(c, "Updates", String.valueOf(o.optLong("update")));
        line(c, "Aayi hui files", o.optLong("bytes") == 0 ? "0" : Shelf.size(o.optLong("bytes")));
        if (o.optLong("saved") > 0) line(c, "Chhote update se bacha data", Shelf.size(o.optLong("saved")));
        App a = Ledger.top(this, m);
        if (a != null) line(c, "JK Store se sabse zyada kholi", a.name);
    }

    private void idle() {
        heading("30 din se nahi khuli");
        if (!Habit.allowed(this)) {
            LinearLayout c = card();
            c.addView(text("Ye jaanne ke liye phone ki Settings me JK Store ko App usage ki permission do. Hisaab phone me hi rehta hai.", 14, R.color.muted, false));
            TextView b = button("Permission kholo", false);
            b.setOnClickListener(v -> {
                try { startActivity(Habit.screen(this)); } catch (android.content.ActivityNotFoundException e) { Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili.")); }
            });
            c.addView(b, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
            return;
        }
        List<App> l = Habit.unused(this);
        if (l.isEmpty()) { body.addView(text("Sab apps kaam me aa rahi hain.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 0)); return; }
        for (App a : l) {
            LinearLayout r = row(), m = column();
            r.setPadding(dp(20), dp(8), dp(12), dp(8));
            r.addView(icon(a, 48), dp(48), dp(48));
            m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
            m.addView(text(Shelf.size(Shelf.bytes(this, a.pkg)), 13, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 14, 0, 8, 0));
            TextView u = text("Uninstall", 14, R.color.accent, true);
            u.setGravity(Gravity.CENTER);
            u.setMinHeight(dp(48));
            u.setPadding(dp(10), 0, dp(10), 0);
            u.setOnClickListener(v -> Kids.ask(this, () -> Installer.uninstall(this, a)));
            r.addView(u);
            body.addView(r);
        }
    }

    private void line(LinearLayout c, String name, String value) {
        LinearLayout r = row();
        r.addView(text(name, 15, R.color.muted, false), new LinearLayout.LayoutParams(0, WRAP, 1));
        r.addView(text(value, 15, R.color.ink, true));
        c.addView(r, lp(MATCH, WRAP, 0, 0, 5, 0, 5));
    }

    private LinearLayout card() {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 22));
        c.setPadding(dp(18), dp(16), dp(18), dp(16));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 6, 20, 8));
        return c;
    }
}
