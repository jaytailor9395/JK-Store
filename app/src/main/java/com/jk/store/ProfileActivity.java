package com.jk.store;

import android.text.Editable;
import android.text.InputFilter;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Login nahi: naam aur rang sirf isi phone me rehte hain. */
public final class ProfileActivity extends PageActivity {
    private EditText name;
    private FrameLayout face;

    @Override String title() { return "Profile"; }

    @Override void render() {
        if (name != null) name.clearFocus();
        body.removeAllViews();
        face = new FrameLayout(this);
        body.addView(face, lp(dp(96), dp(96), 0, 0, 16, 0, 0));
        ((LinearLayout.LayoutParams) face.getLayoutParams()).gravity = Gravity.CENTER_HORIZONTAL;
        showFace();
        morphIcon(face);

        LinearLayout colors = row();
        colors.setGravity(Gravity.CENTER);
        for (int i = 0; i < FACES.length; i++) {
            int n = i;
            FrameLayout hit = new FrameLayout(this);
            View dot = new View(this);
            dot.setBackground(circle(FACES[i]));
            FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(dp(28), dp(28), Gravity.CENTER);
            hit.addView(dot, p);
            hit.setContentDescription("Rang " + (i + 1));
            hit.setOnClickListener(v -> { prefs().edit().putInt("face", n).apply(); showFace(); });
            colors.addView(hit, dp(48), dp(48));
        }
        body.addView(colors, lp(MATCH, WRAP, 0, 0, 12, 0, 0));

        body.addView(text("Tumhara naam", 13, R.color.muted, true), lp(MATCH, WRAP, 0, 20, 16, 20, 6));
        name = new EditText(this);
        name.setHint(Lang.t("Naam likho"));
        name.setText(myName());
        name.setSingleLine(true);
        name.setTextSize(16);
        name.setTextColor(col(R.color.ink));
        name.setHintTextColor(col(R.color.muted));
        name.setBackground(box(R.color.surface, 14));
        name.setPadding(dp(16), 0, dp(16), 0);
        name.setFilters(new InputFilter[] {new InputFilter.LengthFilter(Reviews.MAX_NAME)});
        name.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(Editable e) {
                prefs().edit().putString("name", e.toString().trim()).apply();
                showFace();
            }
        });
        body.addView(name, lp(MATCH, dp(52), 0, 20, 0, 20, 0));
        body.addView(text("Login ki zaroorat nahi. Naam aur rang sirf isi phone me rehte hain. Review likhte waqt yahi naam pehle se bhara milega.",
                13, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 8, 20, 0));

        int have = 0, updates = 0;
        for (App a : Catalog.apps) {
            if (a.installed(this) >= 0) have++;
            if (a.hasUpdate(this)) updates++;
        }
        LinearLayout s = row();
        stat(s, have, "Installed apps");
        stat(s, updates, "Updates baaki");
        body.addView(s, lp(MATCH, WRAP, 0, 14, 24, 14, 0));
        badges();
        games();
    }

    /** JK ki games khud batati hain: level, rank, pichhle match. Jawab dheere aaye to page ruke nahi. */
    private void games() {
        int at = body.getChildCount();
        GameCard.all(this, list -> {
            if (isDestroyed() || list.isEmpty() || body.getChildCount() < at) return;
            LinearLayout box = column();
            box.addView(text("Khel ka profile", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 20, 20, 4));
            int sum = 0;
            for (GameCard g : list) sum += g.level;
            box.addView(text(Lang.f("Saari games ka kul level: %d", sum), 13, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 10));
            for (GameCard g : list) {
                LinearLayout r = row(), m = column();
                r.setBackground(box(R.color.surface, 18));
                r.setPadding(dp(14), dp(12), dp(16), dp(12));
                View ic = g.face(this, 48);
                r.addView(ic, dp(48), dp(48));
                m.addView(oneLine(text(g.name, 16, R.color.ink, true)));
                m.addView(oneLine(text(g.line(), 13, R.color.muted, false)));
                r.addView(m, lp(0, WRAP, 1, 14, 0, 10, 0));
                r.addView(text("›", 24, R.color.muted, false));
                r.setOnClickListener(v -> go(new android.content.Intent(this, MatchesActivity.class).putExtra("who", g.who), r, ic, 18, col(R.color.surface), 0));
                box.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
            }
            body.addView(box, Math.min(at, body.getChildCount()), new LinearLayout.LayoutParams(MATCH, WRAP));
        });
    }

    /** Mile hue badge rang me, baaki ka raasta patti me. */
    private void badges() {
        for (String[] x : new String[][] {{"Inaam", Lang.f("%d points  ·  %d din lagataar", Ledger.points(this), Ledger.streak(this))}, {"Meri report", "Mahine ka hisaab aur JK Rewind"}}) {
            boolean prize = x[0].equals("Inaam");
            setting(x[0], x[1], text("›", 24, R.color.muted, false), v -> go(new android.content.Intent(this, prize ? PrizeActivity.class : ReportActivity.class), v, null, 18, col(R.color.surface), 0));
            ((LinearLayout.LayoutParams) body.getChildAt(body.getChildCount() - 1).getLayoutParams()).setMargins(dp(20), dp(prize ? 18 : 0), dp(20), dp(8));
        }
        heading("Badge");
        int[] now = Shelf.progress(this);
        for (int i = 0; i < now.length; i++) {
            boolean won = now[i] >= Shelf.GOAL[i];
            LinearLayout r = row(), m = column();
            r.setBackground(box(R.color.surface, 18));
            r.setPadding(dp(14), dp(12), dp(16), dp(12));
            FrameLayout medal = new FrameLayout(this);
            medal.setBackground(circle(won ? getColor(BRANDS[i]) : col(R.color.line)));
            TextView t = text(won ? "★" : String.valueOf(Shelf.GOAL[i]), 20, won ? R.color.on_brand : R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            medal.addView(t, MATCH, MATCH);
            r.addView(medal, dp(48), dp(48));
            m.addView(text(Shelf.BADGES[i], 16, R.color.ink, true));
            m.addView(text(won ? "Mil gaya!" : Shelf.HOW[i], 13, R.color.muted, false));
            if (!won) m.addView(new Lively.Share(this, new long[] {now[i], Shelf.GOAL[i] - now[i]}, new int[] {getColor(INK[i]), col(R.color.line)}), lp(MATCH, dp(6), 0, 0, 8, 0, 2));
            r.addView(m, lp(0, WRAP, 1, 14, 0, 0, 0));
            if (!won) r.addView(text(now[i] + "/" + Shelf.GOAL[i], 14, R.color.muted, true), lp(WRAP, WRAP, 0, 12, 0, 0, 0));
            body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
    }

    private void showFace() {
        face.removeAllViews();
        face.addView(avatar(96), MATCH, MATCH);
    }

    private void stat(LinearLayout r, int n, String label) {
        LinearLayout c = column();
        c.setGravity(Gravity.CENTER);
        c.setBackground(box(R.color.surface, 16));
        c.setPadding(0, dp(16), 0, dp(16));
        TextView v = text(String.valueOf(n), 26, R.color.ink, true), l = text(label, 13, R.color.muted, false);
        v.setGravity(Gravity.CENTER);
        l.setGravity(Gravity.CENTER);
        c.addView(v, MATCH, WRAP);
        c.addView(l, MATCH, WRAP);
        r.addView(c, lp(0, WRAP, 1, 6, 0, 6, 0));
    }
}
