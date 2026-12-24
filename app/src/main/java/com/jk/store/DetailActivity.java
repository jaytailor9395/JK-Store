package com.jk.store;

import android.app.AlertDialog;
import android.os.Bundle;
import android.text.InputFilter;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

public final class DetailActivity extends BaseActivity {
    private LinearLayout body;
    private Reviews.Page page;
    private LinearLayout bar;
    private Lively.Heart heart;
    private boolean allVersions, removable;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = column();
        TextView back = text("←", 24, R.color.ink, false);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription(Lang.t("Back"));
        back.setBackground(box(R.color.bg, 24));
        back.setOnClickListener(v -> finish());
        bar = row();
        bar.addView(back, dp(48), dp(48));
        root.addView(bar, lp(MATCH, WRAP, 0, 8, 8, 8, 0));
        ScrollView sc = new ScrollView(this);
        body = column();
        body.setPadding(0, dp(8), 0, dp(32));
        sc.addView(body);
        root.addView(sc, new LinearLayout.LayoutParams(MATCH, 0, 1));
        setMorph(root, b);
        sc.setClipToPadding(false);
        edgeToEdge(root, () -> {
            // Tablet par text bahut lamba na ho: beech me 720dp tak.
            int spare = Math.max(0, (getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(720)) / 2);
            root.setPadding(edge[0] + spare, edge[1], edge[2] + spare, 0);
            sc.setPadding(0, 0, 0, edge[3]); // content nav bar ke neeche se scroll hota hai
        });
    }

    @Override LinearLayout sheet() { return body; }

    /** Install, update ya uninstall ke baad Uninstall button sahi rahe; tick aur khushi pehle dikh jaaye. */
    @Override void stateChanged() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null || Installer.state(a.pkg) != Installer.IDLE) return;
        body.postDelayed(() -> {
            if (!isDestroyed() && cover == null && removable != (a.installed(this) >= 0 && !a.pkg.equals(getPackageName()))) render();
        }, 1400);
    }

    @Override void saveChanged() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a != null && heart != null) heart.set(Shelf.saved(this, a.pkg));
    }

    @Override void render() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null) { finish(); return; }
        clearButtons();
        Notify.clear(this, a.pkg);
        body.removeAllViews();
        tools(a);

        LinearLayout top = row();
        View ic = icon(a, 80);
        top.addView(ic, dp(80), dp(80));
        morphIcon(ic);
        LinearLayout m = column();
        m.addView(text(a.name, 22, R.color.ink, true));
        String by = a.developer.isEmpty() ? a.category : a.developer + "  ·  " + Lang.t(a.category);
        if (!by.isEmpty()) m.addView(text(by, 14, R.color.accent, true), lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        LinearLayout ok = row();
        ok.setGravity(Gravity.CENTER_VERTICAL);
        ok.setMinimumHeight(dp(36));
        ok.addView(new Lively.Seal(this), dp(20), dp(20));
        ok.addView(text("JK Verified", 13, R.color.muted, true), lp(WRAP, WRAP, 0, 6, 0, 0, 0));
        ok.setOnClickListener(v -> verified(a));
        m.addView(ok);
        top.addView(m, lp(0, WRAP, 1, 16, 0, 0, 0));
        body.addView(top, lp(MATCH, WRAP, 0, 20, 0, 20, 0));

        LinearLayout facts = row();
        if (a.ratings > 0) fact(facts, App.stars(a.rating), Lang.f("%d reviews", a.ratings));
        fact(facts, a.downloadsText(), "Downloads");
        fact(facts, a.sizeText(), "Size");
        fact(facts, a.versionName, "Version");
        body.addView(facts, lp(MATCH, WRAP, 0, 20, 20, 20, 0));

        LinearLayout acts = row();
        removable = a.installed(this) >= 0 && !a.pkg.equals(getPackageName());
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
                v.setBackgroundColor(col(R.color.surface));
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
        versions(a);
        section("Last updated", a.updated.length() >= 10 ? a.updated.substring(0, 10) : a.updated);
        if (Reviews.on()) {
            LinearLayout box = column();
            body.addView(box, lp(MATCH, WRAP, 0, 20, 24, 20, 0));
            reviews(box, a);
        }
        similar(a);
    }

    /** Upar daayein: save aur share. */
    private void tools(App a) {
        if (heart != null) return;
        bar.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 1));
        heart = new Lively.Heart(this, Shelf.saved(this, a.pkg));
        heart.setBackground(box(R.color.bg, 24));
        heart.setOnClickListener(v -> { buzz(v); save(a); });
        bar.addView(heart, dp(48), dp(48));
        ImageView s = new ImageView(this);
        s.setImageResource(R.drawable.ic_share);
        s.setImageTintList(android.content.res.ColorStateList.valueOf(col(R.color.ink)));
        s.setPadding(dp(12), dp(12), dp(12), dp(12));
        s.setBackground(box(R.color.bg, 24));
        s.setContentDescription(Lang.t("Share"));
        s.setOnClickListener(v -> { buzz(v); share(a); });
        bar.addView(s, dp(48), dp(48));
    }

    /** Purane version ka safar. */
    private void versions(App a) {
        if (a.history.size() < 2) return;
        body.addView(text("Version history", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 24, 20, 8));
        int n = allVersions ? a.history.size() : Math.min(3, a.history.size());
        for (int i = 0; i < n; i++) {
            String[] h = a.history.get(i);
            LinearLayout r = row(), m = column(), t = row();
            r.setGravity(Gravity.TOP);
            r.addView(new Lively.Rail(this, i == 0, i == n - 1), dp(28), MATCH);
            t.addView(text(Lang.f("Version %s", h[0]), 16, R.color.ink, true), new LinearLayout.LayoutParams(0, WRAP, 1));
            t.addView(text(h[1].length() >= 10 ? h[1].substring(0, 10) : h[1], 13, R.color.muted, false));
            m.addView(t);
            if (!h[2].isEmpty()) m.addView(text(h[2], 14, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 10, 0, 0, i == n - 1 ? 0 : 16));
            body.addView(r, lp(MATCH, WRAP, 0, 16, 0, 20, 0));
        }
        if (n == a.history.size()) return;
        TextView more = button("Saare version dekho", false);
        more.setOnClickListener(v -> { buzz(v); allVersions = true; render(); });
        body.addView(more, lp(MATCH, WRAP, 0, 20, 14, 20, 0));
    }

    /** Usi category ki baaki apps. */
    private void similar(App a) {
        java.util.List<App> s = new java.util.ArrayList<>();
        for (App x : Catalog.apps) if (x != a && x.category.equals(a.category)) s.add(x);
        if (s.isEmpty()) return;
        java.util.Collections.sort(s, (x, y) -> Long.compare(y.downloads, x.downloads));
        body.addView(text("Aisi hi aur apps", 18, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 28, 20, 12));
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout r = row();
        r.setGravity(Gravity.TOP);
        r.setPadding(dp(20), 0, dp(4), 0);
        for (App x : s.subList(0, Math.min(8, s.size()))) {
            LinearLayout c = column();
            View ic = icon(x, 92);
            c.addView(ic, dp(92), dp(92));
            c.addView(oneLine(text(x.name, 14, R.color.ink, false)), lp(dp(92), WRAP, 0, 0, 8, 0, 0));
            c.addView(text(x.sizeText(), 12, R.color.muted, false));
            c.setOnClickListener(v -> openDetail(x, ic, ic));
            hold(c, x, ic);
            r.addView(c, lp(WRAP, WRAP, 0, 0, 0, 14, 0));
        }
        hs.addView(r);
        body.addView(hs);
    }

    // ---------------------------------------------------------------- rating aur review

    private void reviews(LinearLayout box, App a) {
        if (page == null) {
            box.addView(text("Rating aur reviews", 18, R.color.ink, true));
            box.addView(text("Load ho rahe hain…", 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        } else {
            showReviews(box, a);
        }
        Reviews.load(this, a.pkg, p -> {
            if (isDestroyed()) return;
            if (p != null) page = p;
            box.removeAllViews();
            if (page != null) {
                showReviews(box, a);
                if (getIntent().getBooleanExtra("rate", false)) { // Settings > Rate us
                    getIntent().removeExtra("rate");
                    writeReview(a, page.mine);
                }
                return;
            }
            box.addView(text("Rating aur reviews", 18, R.color.ink, true));
            box.addView(text("Reviews abhi load nahi hue. Internet check karke page dobara kholo.", 14, R.color.muted, false),
                    lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        });
    }

    private void showReviews(LinearLayout box, App a) {
        LinearLayout head = row();
        LinearLayout h = column();
        h.addView(text("Rating aur reviews", 18, R.color.ink, true));
        h.addView(text(page.count == 0 ? Lang.t("Abhi koi review nahi") : App.stars(page.avg) + "  ·  " + Lang.f("%d reviews", page.count),
                14, R.color.muted, false), lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        head.addView(h, new LinearLayout.LayoutParams(0, WRAP, 1));
        if (a.installed(this) >= 0) { // sirf jisne app li hai wahi review de
            TextView w = text(page.mine == null ? "Review likho" : "Badlo", 14, R.color.accent, true);
            w.setGravity(Gravity.CENTER);
            w.setMinHeight(dp(44));
            w.setPadding(dp(16), 0, dp(16), 0);
            w.setBackground(box(R.color.accent_soft, 10));
            w.setOnClickListener(v -> writeReview(a, page.mine));
            head.addView(w);
        }
        box.addView(head);
        if (page.mine != null) oneReview(box, page.mine, true);
        for (Reviews.Review r : page.latest) oneReview(box, r, false);
    }

    private void oneReview(LinearLayout box, Reviews.Review r, boolean mine) {
        LinearLayout c = column();
        c.setPadding(dp(16), dp(12), dp(16), dp(14));
        c.setBackground(box(R.color.surface, 14));
        LinearLayout top = row();
        String who = r.name.isEmpty() ? Lang.t("JK Store user") : r.name;
        top.addView(oneLine(text(mine ? Lang.f("%s (tum)", who) : who, 14, R.color.ink, true)), new LinearLayout.LayoutParams(0, WRAP, 1));
        top.addView(text(r.date, 12, R.color.muted, false));
        c.addView(top);
        TextView s = text("★★★★★".substring(0, r.stars) + "☆☆☆☆☆".substring(r.stars), 14, R.color.accent, false);
        s.setContentDescription(r.stars + " star");
        c.addView(s, lp(WRAP, WRAP, 0, 0, 2, 0, 0));
        if (!r.text.isEmpty()) c.addView(text(r.text, 14, R.color.ink, false), lp(MATCH, WRAP, 0, 0, 4, 0, 0));
        box.addView(c, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
    }

    private void writeReview(App a, Reviews.Review old) {
        LinearLayout c = column();
        c.setPadding(dp(24), dp(8), dp(24), 0);
        LinearLayout stars = row();
        stars.setGravity(Gravity.CENTER);
        int[] pick = {old == null ? 0 : old.stars};
        TextView[] all = new TextView[5];
        Runnable paint = () -> { for (int i = 0; i < 5; i++) all[i].setText(i < pick[0] ? "★" : "☆"); };
        for (int i = 0; i < 5; i++) {
            int n = i + 1;
            all[i] = text("☆", 34, R.color.accent, false);
            all[i].setGravity(Gravity.CENTER);
            all[i].setContentDescription(n + " star");
            all[i].setOnClickListener(v -> { pick[0] = n; paint.run(); });
            stars.addView(all[i], dp(50), dp(56));
        }
        paint.run();
        c.addView(stars, MATCH, WRAP);
        EditText name = field("Naam (chaho to)", old == null ? myName() : old.name, Reviews.MAX_NAME);
        name.setSingleLine(true);
        EditText words = field("App kaisi lagi?", old == null ? "" : old.text, Reviews.MAX_TEXT);
        words.setMinLines(3);
        words.setGravity(Gravity.TOP);
        c.addView(name, lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        c.addView(words, lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        c.addView(text("Naam aur review sabko dikhenge.", 12, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 8, 0, 0));
        ScrollView sc = new ScrollView(this);
        sc.addView(c);
        AlertDialog.Builder b = new AlertDialog.Builder(this).setTitle(a.name).setView(sc)
                .setPositiveButton(Lang.t("Bhejo"), null).setNegativeButton(Lang.t("Cancel"), null);
        if (old != null) b.setNeutralButton(Lang.t("Hatao"), (d, w) -> Reviews.delete(this, a.pkg, ok -> sent(ok, "Review hat gaya")));
        AlertDialog d = b.show();
        d.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(v -> {
            if (pick[0] == 0) { Installer.toast(getApplicationContext(), Lang.t("Pehle star chuno")); return; }
            d.dismiss();
            Reviews.save(this, a.pkg, pick[0], name.getText().toString().trim(), words.getText().toString().trim(),
                    ok -> sent(ok, "Review lag gaya, shukriya!"));
        });
    }

    private EditText field(String hint, String value, int max) {
        EditText e = new EditText(this);
        e.setHint(Lang.t(hint));
        e.setText(value);
        e.setTextSize(15);
        e.setTextColor(col(R.color.ink));
        e.setHintTextColor(col(R.color.muted));
        e.setFilters(new InputFilter[] {new InputFilter.LengthFilter(max)});
        return e;
    }

    private void sent(boolean ok, String done) {
        Installer.toast(getApplicationContext(), Lang.t(ok ? done : "Nahi ho paya. Internet check karke dobara try karo."));
        if (ok && !isDestroyed()) render();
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
