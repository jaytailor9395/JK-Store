package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

public final class DetailActivity extends BaseActivity {
    private LinearLayout body;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = column();
        TextView back = text("←", 24, R.color.ink, false);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription("Back");
        back.setBackground(box(R.color.bg, 24));
        back.setOnClickListener(v -> finish());
        root.addView(back, lp(dp(48), dp(48), 0, 8, 8, 0, 0));
        ScrollView sc = new ScrollView(this);
        body = column();
        body.setPadding(0, dp(8), 0, dp(32));
        sc.addView(body);
        root.addView(sc, new LinearLayout.LayoutParams(MATCH, 0, 1));
        setContentView(root);
        sc.setClipToPadding(false);
        edgeToEdge(root, () -> {
            // Tablet par text bahut lamba na ho: beech me 720dp tak.
            int spare = Math.max(0, (getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(720)) / 2);
            root.setPadding(edge[0] + spare, edge[1], edge[2] + spare, 0);
            sc.setPadding(0, 0, 0, edge[3]); // content nav bar ke neeche se scroll hota hai
        });
    }

    @Override void render() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null) { finish(); return; }
        clearButtons();
        Notify.clear(this, a.pkg);
        body.removeAllViews();

        LinearLayout top = row();
        top.addView(icon(a, 80), dp(80), dp(80));
        LinearLayout m = column();
        m.addView(text(a.name, 22, R.color.ink, true));
        if (!a.developer.isEmpty()) m.addView(text(a.developer, 14, R.color.accent, true), lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        top.addView(m, lp(0, WRAP, 1, 16, 0, 0, 0));
        body.addView(top, lp(MATCH, WRAP, 0, 20, 0, 20, 0));

        LinearLayout facts = row();
        fact(facts, a.sizeText(), "Size");
        fact(facts, a.versionName, "Version");
        fact(facts, a.category, "Category");
        body.addView(facts, lp(MATCH, WRAP, 0, 20, 20, 20, 0));

        LinearLayout acts = row();
        boolean removable = a.installed(this) >= 0 && !a.pkg.equals(getPackageName());
        if (removable) {
            TextView u = text("Uninstall", 14, R.color.accent, true);
            u.setGravity(Gravity.CENTER);
            u.setBackground(box(R.color.surface, 10));
            u.setOnClickListener(v -> Installer.uninstall(this, a));
            acts.addView(u, lp(0, dp(48), 1, 0, 0, 12, 0));
        }
        acts.addView(actionButton(a, true), new LinearLayout.LayoutParams(0, dp(48), 1));
        body.addView(acts, lp(MATCH, WRAP, 0, 20, 20, 20, 0));

        if (!a.shots.isEmpty()) {
            HorizontalScrollView hs = new HorizontalScrollView(this);
            hs.setHorizontalScrollBarEnabled(false);
            LinearLayout r = row();
            r.setPadding(dp(20), 0, dp(8), 0);
            for (int i = 0; i < a.shots.size(); i++) {
                ImageView v = new ImageView(this);
                v.setAdjustViewBounds(true);
                v.setMinimumWidth(dp(130));
                v.setBackgroundColor(getColor(R.color.surface));
                v.setContentDescription("Screenshot " + (i + 1));
                round(v, 12);
                Images.into(v, a.shots.get(i), dp(480), null);
                r.addView(v, lp(ViewGroup.LayoutParams.WRAP_CONTENT, dp(260), 0, 0, 0, 12, 0));
            }
            hs.addView(r);
            body.addView(hs, lp(MATCH, WRAP, 0, 0, 24, 0, 0));
        }
        section("About this app", a.description.isEmpty() ? a.summary : a.description);
        section("What's new", a.whatsNew);
        section("Last updated", a.updated.length() >= 10 ? a.updated.substring(0, 10) : a.updated);
    }

    private void fact(LinearLayout r, String value, String label) {
        LinearLayout c = column();
        TextView v = oneLine(text(value, 15, R.color.ink, true)), l = text(label, 12, R.color.muted, false);
        v.setGravity(Gravity.CENTER);
        l.setGravity(Gravity.CENTER);
        c.addView(v, MATCH, WRAP);
        c.addView(l, MATCH, WRAP);
        r.addView(c, new LinearLayout.LayoutParams(0, WRAP, 1));
    }

    private void section(String title, String s) {
        if (s.isEmpty()) return;
        body.addView(text(title, 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 24, 20, 6));
        TextView t = text(s, 15, R.color.muted, false);
        t.setLineSpacing(0, 1.25f);
        t.setTextIsSelectable(true);
        body.addView(t, lp(MATCH, WRAP, 0, 20, 0, 20, 0));
    }
}
