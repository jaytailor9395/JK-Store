package com.jk.store;

import android.graphics.Color;
import android.view.Gravity;
import android.widget.LinearLayout;
import android.widget.TextView;
import org.json.JSONObject;

/** Ek game ka hisaab: level, rank, jeet aur pichhle match. Sab game se seedha, isi phone me. */
public final class MatchesActivity extends PageActivity {
    @Override String title() { return "Khel ka profile"; }

    @Override void render() {
        String who = getIntent().getStringExtra("who");
        new Thread(() -> {
            GameCard g = GameCard.one(getApplicationContext(), who);
            Catalog.UI.post(() -> { if (!isDestroyed()) show(g); });
        }, "card").start();
    }

    private void show(GameCard g) {
        body.removeAllViews();
        if (g == null) { finish(); return; }
        LinearLayout top = row(), t = column();
        top.addView(g.face(this, 60), dp(60), dp(60));
        t.addView(oneLine(text(g.name, 20, R.color.ink, true)));
        t.addView(text(Lang.f("Level %d", g.level) + (g.rank.isEmpty() ? "" : "  ·  " + g.rankName() + " " + g.points), 15, R.color.muted, true));
        top.addView(t, lp(0, WRAP, 1, 14, 0, 0, 0));
        body.addView(top, lp(MATCH, WRAP, 0, 20, 8, 20, 16));
        LinearLayout s = row();
        fact(s, String.valueOf(g.play), "Match");
        fact(s, String.valueOf(g.win), "Jeet");
        fact(s, g.play == 0 ? "-" : g.win * 100 / g.play + "%", "Jeet ka hissa");
        fact(s, String.valueOf(g.trophies), "Trophy");
        body.addView(s, lp(MATCH, WRAP, 0, 14, 0, 14, 0));
        if (!g.stats.isEmpty()) {
            LinearLayout k = row();
            for (String[] x : g.stats) fact(k, x[1], x[0].isEmpty() ? "" : Character.toUpperCase(x[0].charAt(0)) + x[0].substring(1));
            body.addView(k, lp(MATCH, WRAP, 0, 14, 10, 14, 0));
        }
        heading("Pichhle match");
        if (g.matches.isEmpty()) body.addView(text("Abhi koi match nahi khela.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 0));
        for (JSONObject x : g.matches) {
            boolean won = x.optBoolean("w");
            LinearLayout r = row(), m = column(), e = column();
            r.setBackground(box(R.color.surface, 16));
            r.setPadding(dp(14), dp(10), dp(14), dp(10));
            TextView w = text(won ? "Jeet" : "Haar", 13, R.color.on_brand, true);
            w.setGravity(Gravity.CENTER);
            android.graphics.drawable.GradientDrawable d = new android.graphics.drawable.GradientDrawable();
            d.setColor(won ? 0xFF0E7C86 : 0xFFC8321A);
            d.setCornerRadius(dp(10));
            w.setBackground(d);
            w.setTextColor(Color.WHITE);
            r.addView(w, dp(52), dp(34));
            m.addView(oneLine(text(x.optString("a") + "  vs  " + x.optString("b"), 15, R.color.ink, true)));
            String hero = x.optString("hero");
            m.addView(oneLine(text(x.optString("d") + "  " + x.optString("t") + (hero.isEmpty() ? "" : "  ·  " + Lang.f("Hero %s", hero)), 12, R.color.muted, false)));
            r.addView(m, lp(0, WRAP, 1, 12, 0, 8, 0));
            e.setGravity(Gravity.END);
            e.addView(text(x.optString("s"), 15, R.color.ink, true));
            if (x.optInt("x") > 0) e.addView(text("+" + x.optInt("x") + " XP", 12, R.color.muted, false));
            r.addView(e, WRAP, WRAP);
            body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 8));
        }
        body.addView(text("Ye hisaab game se seedha aata hai aur isi phone me rehta hai.", 12, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 10, 20, 0));
    }

    private void fact(LinearLayout r, String big, String label) {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 16));
        c.setPadding(dp(4), dp(12), dp(4), dp(12));
        TextView v = oneLine(text(big, 20, R.color.ink, true)), l = oneLine(text(label, 12, R.color.muted, false));
        v.setGravity(Gravity.CENTER);
        l.setGravity(Gravity.CENTER);
        c.addView(v, MATCH, WRAP);
        c.addView(l, MATCH, WRAP);
        r.addView(c, lp(0, WRAP, 1, 6, 0, 6, 0));
    }
}
