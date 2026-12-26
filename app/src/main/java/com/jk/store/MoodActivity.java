package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/** Naam nahi, haal batao: 5 minute hain, dost saath hain, internet nahi hai… */
public final class MoodActivity extends PageActivity {
    /** Pehchaan (store/<package>/info.json ke "tags" me bhi yahi), dikhne wala naam. */
    private static final String[][] MOODS = {{"quick", "5 minute hain"}, {"long", "Lamba khelna hai"}, {"friends", "Dosto ke saath"}, {"solo", "Akele hoon"},
        {"offline", "Internet nahi hai"}, {"small", "Data kam hai"}, {"kids", "Bachchon ke liye"}, {"new", "Kuch naya chahiye"}};
    private final Set<String> on = new LinkedHashSet<>();

    @Override String title() { return "Mood se dhoondho"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) on.addAll(b.getStringArrayList("on"));
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putStringArrayList("on", new ArrayList<>(on)); }

    /** App is mood me baithti hai? Jahan app se khud pata chale wahan tag ki zaroorat nahi. */
    static boolean fits(android.content.Context c, App a, String mood) {
        if (mood.equals("offline")) return a.tags.contains("offline") || !a.perms.isEmpty() && !a.perms.contains("android.permission.INTERNET");
        if (mood.equals("small")) return a.size < 20L << 20;
        if (mood.equals("kids")) return a.kids || a.tags.contains("kids");
        if (mood.equals("new")) return a.installed(c) < 0;
        return a.tags.contains(mood);
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        body.addView(text("Abhi kaisa mann hai?", 24, R.color.ink, true), lp(MATCH, WRAP, 0, 20, 8, 20, 2));
        body.addView(text("Ek ya zyada chuno", 14, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 12));
        int cols = roomDp() >= 560 ? 4 : 2;
        LinearLayout line = null;
        for (int i = 0; i < MOODS.length; i++) {
            String[] m = MOODS[i];
            boolean yes = on.contains(m[0]);
            TextView t = text(m[1], 15, yes ? R.color.on_accent : R.color.ink, true);
            t.setGravity(Gravity.CENTER);
            t.setMinHeight(dp(56));
            t.setPadding(dp(8), dp(6), dp(8), dp(6));
            t.setBackground(box(yes ? R.color.accent : R.color.surface, 18));
            t.setSelected(yes);
            t.setOnClickListener(v -> { buzz(v); if (!on.remove(m[0])) on.add(m[0]); render(); });
            if (i % cols == 0) body.addView(line = row(), lp(MATCH, WRAP, 0, 15, 0, 15, 0));
            line.addView(t, lp(0, MATCH, 1, 5, 5, 5, 5));
        }
        if (on.isEmpty()) return;
        List<App> all = new ArrayList<>(), near = new ArrayList<>();
        for (App a : Catalog.apps) {
            if (a.pkg.equals(getPackageName()) || a.pkg.equals("com.jk.store")) continue;
            int n = 0;
            for (String m : on) if (fits(this, a, m)) n++;
            if (n == on.size()) all.add(a); else if (n > 0) near.add(a);
        }
        if (!all.isEmpty()) {
            heading("Tumhare mood ki");
            grid(all, a -> a.summary.isEmpty() ? a.category : a.summary);
        }
        if (!near.isEmpty()) {
            heading(all.isEmpty() ? "Poori tarah koi nahi, par ye paas hai" : "Ye bhi dekho");
            grid(near, a -> a.summary.isEmpty() ? a.category : a.summary);
        }
        if (all.isEmpty() && near.isEmpty()) {
            TextView t = text("Is mood ki koi app abhi nahi hai.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 48, 32, 0));
        }
    }
}
