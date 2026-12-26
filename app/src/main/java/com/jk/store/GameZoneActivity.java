package com.jk.store;

import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.Switch;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/** Saari games ek jagah: aage khelo, phone ki haalat, hafte ka samay aur aaram ki yaad. */
public final class GameZoneActivity extends PageActivity {
    @Override String title() { return "Game Zone"; }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        List<App> all = Play.games(this, false);
        if (all.isEmpty()) {
            TextView t = text("Abhi store me koi game nahi hai.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 90, 32, 0));
            return;
        }
        Map<String, Play.Time> week = Play.week(this);
        List<App> mine = Play.recent(this, week), rest = new ArrayList<>(all);
        rest.removeAll(mine);
        health();
        if (!mine.isEmpty()) {
            heading("Aage khelo");
            for (App a : mine) body.addView(game(a, week.get(a.pkg)), lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
        if (!ReelsActivity.list(this).isEmpty()) {
            TextView r = button("Trailer dekho Reels me", false);
            r.setOnClickListener(v -> { buzz(v); go(new android.content.Intent(this, ReelsActivity.class), v, null, 14, 0xFF000000, 0); });
            body.addView(r, lp(MATCH, WRAP, 0, 20, 4, 20, 4));
        }
        if (!mine.isEmpty()) time(mine, week);
        if (!rest.isEmpty()) {
            heading("Nayi games");
            grid(rest, a -> a.summary.isEmpty() ? a.category : a.summary);
        }
    }

    private LinearLayout card() {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 24));
        c.setPadding(dp(18), dp(16), dp(18), dp(16));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 8, 20, 4));
        return c;
    }

    /** Battery, garmi, RAM aur jagah: khelne se pehle ek nazar. */
    private void health() {
        Play.Health h = Play.health(this);
        LinearLayout c = card();
        c.addView(text(h.bad.isEmpty() ? "Phone khelne ke liye taiyar hai" : "Khelne se pehle dhyan do", 17, R.color.ink, true));
        LinearLayout r = row();
        fact(r, h.battery + "%", h.charging ? "Charge ho raha" : "Battery", h.battery < 20 && !h.charging);
        fact(r, h.heat + "°C", "Garmi", h.heat >= 42);
        fact(r, Shelf.size(h.ram), "RAM khali", h.ram < h.ramAll / 8);
        fact(r, Shelf.size(h.room), "Jagah", h.room < 500L << 20);
        c.addView(r, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
        for (String s : h.bad) c.addView(text(s, 14, R.color.accent, true), lp(MATCH, WRAP, 0, 0, 10, 0, 0));
    }

    private void fact(LinearLayout r, String big, String name, boolean bad) {
        LinearLayout c = column();
        TextView a = oneLine(text(big, 15, bad ? R.color.accent : R.color.ink, true)), b = oneLine(text(name, 12, R.color.muted, false));
        a.setGravity(Gravity.CENTER);
        b.setGravity(Gravity.CENTER);
        c.addView(a, MATCH, WRAP);
        c.addView(b, MATCH, WRAP);
        r.addView(c, new LinearLayout.LayoutParams(0, WRAP, 1));
    }

    private View game(App a, Play.Time t) {
        LinearLayout r = row(), m = column();
        r.setBackground(box(R.color.surface, 22));
        r.setPadding(dp(14), dp(14), dp(14), dp(14));
        View ic = icon(a, 60);
        r.addView(ic, dp(60), dp(60));
        m.addView(oneLine(text(a.name, 17, R.color.ink, true)));
        String s = t.sum() > 0 ? Lang.f("Is hafte %s", Play.span(t.sum())) : a.hasUpdate(this) ? Lang.t("Naya version aaya hai") : a.sizeText();
        m.addView(oneLine(text(s, 13, R.color.muted, false)));
        r.addView(m, lp(0, WRAP, 1, 14, 0, 10, 0));
        if (a.hasUpdate(this)) r.addView(actionButton(a, false), lp(WRAP, WRAP, 0, 0, 0, 8, 0));
        TextView go = text("Khelo", 14, R.color.on_accent, true);
        go.setGravity(Gravity.CENTER);
        go.setMinHeight(dp(44));
        go.setPadding(dp(18), 0, dp(18), 0);
        go.setBackground(box(R.color.accent, 22));
        go.setOnClickListener(v -> { buzz(v); Play.start(this, a); });
        r.addView(go);
        r.setOnClickListener(v -> openDetail(a, r, ic));
        hold(r, a, ic);
        return r;
    }

    private void time(List<App> mine, Map<String, Play.Time> week) {
        heading("Khelne ka samay");
        LinearLayout c = card();
        if (!Habit.allowed(this)) {
            c.addView(text("Samay dekhne aur aaram ki yaad ke liye phone ki Settings me JK Store ko App usage ki permission do. Hisaab phone me hi rehta hai.", 14, R.color.muted, false));
            TextView b = button("Permission kholo", false);
            b.setOnClickListener(v -> {
                try { startActivity(Habit.screen(this)); } catch (android.content.ActivityNotFoundException e) { Installer.toast(getApplicationContext(), Lang.t("Iske liye koi app nahi mili.")); }
            });
            c.addView(b, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
            return;
        }
        long[] day = new long[Play.DAYS];
        long top = 1, sum = 0;
        for (App a : mine) for (int i = 0; i < day.length; i++) day[i] += week.get(a.pkg).day[i];
        for (long x : day) { top = Math.max(top, x); sum += x; }
        c.addView(text(Play.span(sum), 26, R.color.ink, true));
        c.addView(text("Is hafte kul", 13, R.color.muted, false));
        LinearLayout bars = row();
        bars.setGravity(Gravity.BOTTOM);
        java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("EEE", java.util.Locale.US);
        for (int i = 0; i < day.length; i++) {
            LinearLayout k = column();
            k.setGravity(Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
            TextView n = oneLine(text(day[i] < 60000 ? "" : String.valueOf(day[i] / 60000), 11, R.color.muted, true)), d = oneLine(text(f.format(new java.util.Date(System.currentTimeMillis() - (day.length - 1 - i) * 86400000L)), 11, R.color.muted, false));
            n.setGravity(Gravity.CENTER);
            d.setGravity(Gravity.CENTER);
            k.addView(n, MATCH, WRAP);
            View b = new View(this);
            b.setBackground(box(i == day.length - 1 ? R.color.accent : R.color.accent_soft, 7));
            k.addView(b, lp(dp(24), Math.max(dp(4), (int) (dp(80) * day[i] / top)), 0, 0, 3, 0, 5));
            k.addView(d, MATCH, WRAP);
            k.setContentDescription(d.getText() + " " + Play.span(day[i]));
            bars.addView(k, new LinearLayout.LayoutParams(0, dp(126), 1));
        }
        c.addView(bars, lp(MATCH, WRAP, 0, 0, 10, 0, 6));
        for (App a : mine) {
            Play.Time t = week.get(a.pkg);
            if (t.sum() < 60000) continue;
            LinearLayout r = row();
            r.addView(oneLine(text(a.name, 15, R.color.ink, false)), new LinearLayout.LayoutParams(0, WRAP, 1));
            r.addView(text(Play.span(t.sum()) + "  ·  " + Lang.f("%d baar", t.times), 14, R.color.muted, true));
            c.addView(r, lp(MATCH, WRAP, 0, 0, 5, 0, 5));
        }
        Switch s = new Switch(this);
        s.setChecked(prefs().getBoolean("rest", true));
        tint(s);
        s.setOnCheckedChangeListener((v, on) -> prefs().edit().putBoolean("rest", on).apply());
        setting("Aaram ki yaad", "1 ghanta lagataar khelne par", s, null);
        ((LinearLayout.LayoutParams) body.getChildAt(body.getChildCount() - 1).getLayoutParams()).setMargins(dp(20), dp(6), dp(20), 0);
    }
}
