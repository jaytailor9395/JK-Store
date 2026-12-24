package com.jk.store;

import java.util.ArrayList;
import java.util.List;

/** Ek category ki saari apps. */
public final class CategoryActivity extends PageActivity {
    @Override String title() {
        String s = getIntent().getStringExtra("category");
        return s == null ? "" : s;
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        List<App> show = new ArrayList<>();
        for (App a : Catalog.apps) if (a.category.equals(title())) show.add(a);
        body.addView(text(Lang.f(show.size() == 1 ? "%d app" : "%d apps", show.size()), 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 8));
        grid(show, a -> a.summary.isEmpty() ? a.developer : a.summary);
    }
}
