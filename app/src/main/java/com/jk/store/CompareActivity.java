package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Do app aamne-saamne. */
public final class CompareActivity extends PageActivity {
    private String other;

    @Override String title() { return "Tulna"; }

    @Override protected void onCreate(Bundle b) {
        other = b == null ? null : b.getString("other");
        super.onCreate(b);
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putString("other", other); }

    @Override void render() {
        App a = Catalog.find(getIntent().getStringExtra("pkg")), b = other == null ? null : Catalog.find(other);
        if (a == null) { finish(); return; }
        body.removeAllViews();
        clearButtons();
        LinearLayout top = row();
        top.setGravity(Gravity.TOP);
        head(top, a);
        if (b != null) head(top, b); else {
            LinearLayout c = column();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            TextView q = text("+", 34, R.color.accent, true);
            q.setGravity(Gravity.CENTER);
            q.setBackground(box(R.color.accent_soft, 16));
            q.setContentDescription(Lang.t("Doosri app chuno"));
            q.setOnClickListener(v -> choose(a));
            c.addView(q, dp(80), dp(80));
            TextView t = text("Doosri app chuno", 15, R.color.muted, true);
            t.setGravity(Gravity.CENTER);
            c.addView(t, lp(MATCH, WRAP, 0, 4, 10, 4, 0));
            top.addView(c, new LinearLayout.LayoutParams(0, WRAP, 1));
        }
        body.addView(top, lp(MATCH, WRAP, 0, 16, 12, 16, 18));
        if (b == null) {
            heading("Isi tarah ki apps");
            java.util.List<App> l = new java.util.ArrayList<>();
            for (App x : Catalog.apps) if (x != a && x.category.equals(a.category)) l.add(x);
            for (App x : Catalog.apps) if (x != a && !l.contains(x)) l.add(x);
            for (App x : l) {
                LinearLayout r = row();
                r.setPadding(dp(20), dp(10), dp(20), dp(10));
                r.setBackground(box(R.color.bg, 0));
                r.addView(icon(x, 48), dp(48), dp(48));
                LinearLayout m = column();
                m.addView(oneLine(text(x.name, 16, R.color.ink, true)));
                m.addView(oneLine(text(Lang.t(x.category) + "  ·  " + x.sizeText(), 13, R.color.muted, false)));
                r.addView(m, lp(0, WRAP, 1, 14, 0, 0, 0));
                r.setOnClickListener(v -> { buzz(v); other = x.pkg; render(); scroll.scrollTo(0, 0); });
                body.addView(r);
            }
            return;
        }
        line("Size", a.sizeText(), b.sizeText(), Long.compare(b.size, a.size));
        line("Downloads", a.downloadsText(), b.downloadsText(), Long.compare(a.downloads, b.downloads));
        if (a.ratings > 0 || b.ratings > 0) line("Rating", a.ratings > 0 ? App.stars(a.rating) : "–", b.ratings > 0 ? App.stars(b.rating) : "–", Double.compare(a.ratings > 0 ? a.rating : 0, b.ratings > 0 ? b.rating : 0));
        line("Dhyan dene wali permission", care(a), care(b), 0);
        line("Version", a.versionName, b.versionName, 0);
        line("Last updated", day(a), day(b), a.updated.compareTo(b.updated));
        line("Category", a.category, b.category, 0);
        line("Android", android(a), android(b), 0);
        line("Is phone par", a.supported() ? "Chalegi" : "Nahi chalegi", b.supported() ? "Chalegi" : "Nahi chalegi", 0);
        TextView t = button("Doosri app badlo", false);
        t.setOnClickListener(v -> { other = null; render(); });
        body.addView(t, lp(MATCH, WRAP, 0, 20, 20, 20, 0));
    }

    private void choose(App a) { scroll.smoothScrollTo(0, dp(150)); }

    private String care(App a) {
        java.util.List<Perms.Line> l = Perms.of(this, a, new int[1]);
        if (l == null) return "–";
        int n = 0;
        for (Perms.Line x : l) if (x.care) n++;
        return String.valueOf(n);
    }

    private static String day(App a) { return a.updated.length() >= 10 ? a.updated.substring(0, 10) : "–"; }

    private static String android(App a) {
        int s = a.minSdk;
        String[] v = {"7.0", "7.1", "8.0", "8.1", "9", "10", "11", "12", "12", "13", "14", "15", "16"};
        return (s < 24 ? "6.0" : s - 24 < v.length ? v[s - 24] : "API " + s) + "+";
    }

    private void head(LinearLayout top, App a) {
        LinearLayout c = column();
        c.setGravity(Gravity.CENTER_HORIZONTAL);
        View ic = icon(a, 80);
        c.addView(ic, dp(80), dp(80));
        TextView n = text(a.name, 16, R.color.ink, true);
        n.setGravity(Gravity.CENTER);
        n.setMaxLines(2);
        n.setMinLines(2);
        c.addView(n, lp(MATCH, WRAP, 0, 4, 10, 4, 8));
        c.addView(actionButton(a, false), lp(MATCH, WRAP, 0, 8, 0, 8, 0));
        ic.setOnClickListener(v -> openDetail(a, ic, ic));
        top.addView(c, new LinearLayout.LayoutParams(0, WRAP, 1));
    }

    /** better: 1 = pehli behtar, -1 = doosri. */
    private void line(String name, String a, String b, int better) {
        LinearLayout c = column(), r = row();
        c.setBackground(box(R.color.surface, 16));
        c.setPadding(dp(12), dp(9), dp(12), dp(11));
        TextView n = text(name, 12, R.color.muted, true);
        n.setGravity(Gravity.CENTER);
        c.addView(n, MATCH, WRAP);
        for (int i = 0; i < 2; i++) {
            boolean win = better != 0 && better > 0 == (i == 0);
            TextView t = text(i == 0 ? a : b, 16, win ? R.color.accent : R.color.ink, true);
            t.setGravity(Gravity.CENTER);
            r.addView(t, new LinearLayout.LayoutParams(0, WRAP, 1));
        }
        c.addView(r, lp(MATCH, WRAP, 0, 0, 3, 0, 0));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 0, 20, 8));
    }
}
