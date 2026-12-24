package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewTreeObserver;
import android.view.animation.PathInterpolator;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Ek category: top app, chhantne ki patti aur saari apps. Baaju me khisko to agli category. */
public final class CategoryActivity extends PageActivity {
    private static final String[] SORTS = {"Sab", "Nayi", "Top", "Rating", "Chhoti size"};
    private int sort;
    private LinearLayout chips, dots;
    private View mark;

    @Override String title() {
        String s = getIntent().getStringExtra("category");
        return s == null ? "" : s;
    }

    @Override protected void onCreate(Bundle b) {
        if (b != null) {
            sort = b.getInt("sort");
            if (b.containsKey("category")) getIntent().putExtra("category", b.getString("category"));
        }
        super.onCreate(b);
        dots = row();
        dots.setPadding(0, 0, dp(12), 0);
        head.addView(dots);
        mark();
        scroll.side = new Pull.Side() {
            @Override public boolean can(int dir) { return next(dir) != null; }
            @Override public void go(int dir) {
                String c = next(dir);
                if (c == null) return;
                getIntent().putExtra("category", c);
                sort = 0;
                Diary.note("SCREEN", "Category " + c);
                mark();
                render();
            }
        };
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putInt("sort", sort);
        b.putString("category", title());
    }

    private String next(int dir) {
        List<String> all = Shelf.categories();
        int i = all.indexOf(title()) + dir;
        return i < 0 || i >= all.size() || all.indexOf(title()) < 0 ? null : all.get(i);
    }

    /** Title, icon aur "kaunsi category par ho" ki bindiyan. */
    private void mark() {
        if (mark != null) head.removeView(mark);
        mark = bubble(Shelf.icon(title()), Shelf.tone(title()), 40);
        head.addView(mark, 1, lp(dp(40), dp(40), 0, 4, 0, 4, 0));
        morphIcon(mark);
        name.setText(Lang.t(title()));
        dots.removeAllViews();
        List<String> all = Shelf.categories();
        if (all.size() < 2) return;
        for (String c : all) {
            View v = new View(this);
            boolean on = c.equals(title());
            v.setBackground(circle(on ? getColor(BRANDS[Shelf.tone(c)]) : col(R.color.line)));
            if (on) ((android.graphics.drawable.GradientDrawable) v.getBackground()).setShape(android.graphics.drawable.GradientDrawable.RECTANGLE);
            if (on) ((android.graphics.drawable.GradientDrawable) v.getBackground()).setCornerRadius(dp(4));
            dots.addView(v, lp(dp(on ? 20 : 7), dp(7), 0, 3, 0, 3, 0));
        }
    }

    @Override View belowHead() {
        HorizontalScrollView hs = new HorizontalScrollView(this);
        hs.setHorizontalScrollBarEnabled(false);
        chips = row();
        chips.setPadding(dp(20), 0, dp(12), 0);
        hs.addView(chips);
        return hs;
    }

    private void chips() {
        chips.removeAllViews();
        for (int i = 0; i < SORTS.length; i++) {
            int n = i;
            boolean on = i == sort;
            TextView c = text(SORTS[i], 14, on ? R.color.accent : R.color.muted, true);
            c.setGravity(Gravity.CENTER);
            c.setPadding(dp(16), 0, dp(16), 0);
            c.setBackground(box(on ? R.color.accent_soft : R.color.surface, 10));
            c.setSelected(on);
            c.setOnClickListener(v -> { if (n != sort) { buzz(v); sort = n; shuffle(); } });
            chips.addView(c, lp(WRAP, dp(40), 0, 0, 0, 8, 0));
        }
    }

    /** Har app apni purani jagah se khisak kar nayi jagah jaati hai. */
    private void shuffle() {
        Map<String, int[]> was = new HashMap<>();
        for (Map.Entry<String, View> e : rows.entrySet()) {
            int[] p = new int[2];
            e.getValue().getLocationInWindow(p);
            was.put(e.getKey(), p);
        }
        render();
        if (!Compat.animationsOn()) return;
        body.getViewTreeObserver().addOnPreDrawListener(new ViewTreeObserver.OnPreDrawListener() {
            @Override public boolean onPreDraw() {
                body.getViewTreeObserver().removeOnPreDrawListener(this);
                for (Map.Entry<String, View> e : rows.entrySet()) {
                    int[] old = was.get(e.getKey()), p = new int[2];
                    if (old == null) continue;
                    View v = e.getValue();
                    v.getLocationInWindow(p);
                    v.setTranslationX(old[0] - p[0]);
                    v.setTranslationY(old[1] - p[1]);
                    v.animate().translationX(0).translationY(0).setDuration(420).setInterpolator(new PathInterpolator(.3f, .9f, .2f, 1)).start();
                }
                return true;
            }
        });
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        chips();
        Shelf.looked(this, title());
        List<App> show = new ArrayList<>();
        for (App a : Catalog.apps) if (a.category.equals(title())) show.add(a);
        if (show.isEmpty()) return;
        List<App> best = new ArrayList<>(show);
        Collections.sort(best, (x, y) -> Long.compare(y.downloads, x.downloads));
        if (show.size() > 1) body.addView(spotlight(best.get(0), "Is category ki top app", Shelf.tone(title())), lp(MATCH, WRAP, 0, 20, 8, 20, 4));
        if (sort == 1) Collections.sort(show, (x, y) -> y.updated.compareTo(x.updated));
        if (sort == 2) show = best;
        if (sort == 3) Collections.sort(show, (x, y) -> Double.compare(y.ratings > 0 ? y.rating : 0, x.ratings > 0 ? x.rating : 0));
        if (sort == 4) Collections.sort(show, (x, y) -> Long.compare(x.size, y.size));
        body.addView(text(Lang.f(show.size() == 1 ? "%d app" : "%d apps", show.size()), 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 12, 20, 4));
        grid(show, a -> a.summary.isEmpty() ? a.developer : a.summary);
    }
}
