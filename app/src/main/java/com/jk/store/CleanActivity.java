package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/** JK Store ki apps ek saath hatao. Har app par Android khud poochta hai, isliye galti se kuch nahi hatega. */
public final class CleanActivity extends PageActivity {
    private final Set<String> pick = new HashSet<>();
    private final List<String> line = new ArrayList<>(); // jo hatani baaki hain
    private boolean first = true;

    @Override String title() { return "Jagah khali karo"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b == null) return;
        first = false;
        pick.addAll(b.getStringArrayList("pick"));
        line.addAll(b.getStringArrayList("line"));
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putStringArrayList("pick", new ArrayList<>(pick));
        b.putStringArrayList("line", new ArrayList<>(line));
    }

    @Override protected void onResume() {
        super.onResume();
        body.postDelayed(this::next, 500);
    }

    /** Pichli ka jawab aa gaya: agli poocho. Mana kiya to bhi agli par. */
    private void next() {
        if (top != this || line.isEmpty()) return;
        String p = line.remove(0);
        App a = Catalog.find(p);
        if (a == null || a.installed(this) < 0) { next(); return; }
        pick.remove(p);
        Installer.uninstall(this, a);
    }

    @Override void render() {
        body.removeAllViews();
        List<App> have = new ArrayList<>(), idle = Habit.unused(this);
        for (App a : Catalog.apps) if (!a.pkg.equals(getPackageName()) && !a.pkg.equals("com.jk.store") && a.installed(this) >= 0) have.add(a);
        Collections.sort(have, (x, y) -> Long.compare(Shelf.bytes(this, y.pkg), Shelf.bytes(this, x.pkg)));
        if (first) { first = false; for (App a : idle) pick.add(a.pkg); }
        Set<String> names = new HashSet<>();
        for (App a : have) names.add(a.pkg);
        pick.retainAll(names);

        LinearLayout c = column();
        c.setBackground(box(R.color.accent_soft, 24));
        c.setPadding(dp(18), dp(16), dp(18), dp(16));
        c.addView(text(Shelf.size(getFilesDir().getUsableSpace()), 30, R.color.ink, true));
        c.addView(text("Phone me abhi khali", 14, R.color.muted, false));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 8, 20, 6));
        setting("Photo aur trailer ka cache", Images.size(this), text("Saaf karo", 14, R.color.accent, true), v -> {
            buzz(v);
            Images.clear(this);
            Installer.toast(getApplicationContext(), Lang.t("Cache saaf ho gaya"));
            render();
        });
        ((LinearLayout.LayoutParams) body.getChildAt(1).getLayoutParams()).setMargins(dp(20), dp(4), dp(20), 0);
        if (have.isEmpty()) {
            TextView t = text("JK Store ki koi app is phone me nahi mili.", 15, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 48, 32, 0));
            return;
        }
        heading("Kaunsi hatani hai?");
        TextView go = button("", true);
        Runnable count = () -> {
            long n = 0;
            for (App a : have) if (pick.contains(a.pkg)) n += Shelf.bytes(this, a.pkg);
            go.setText(pick.isEmpty() ? Lang.t("Jo hatani ho us par tick karo") : Lang.f("%d app hatao, %s khali hoga", pick.size(), Shelf.size(n)));
            go.setAlpha(pick.isEmpty() ? .5f : 1);
        };
        for (App a : have) {
            LinearLayout r = row(), m = column();
            r.setBackground(box(R.color.bg, 0));
            r.setPadding(dp(20), dp(9), dp(20), dp(9));
            Lively.TickBox t = new Lively.TickBox(this, pick.contains(a.pkg));
            r.addView(t, dp(32), dp(32));
            r.addView(icon(a, 48), lp(dp(48), dp(48), 0, 12, 0, 0, 0));
            m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
            m.addView(oneLine(text(Shelf.size(Shelf.bytes(this, a.pkg)) + (idle.contains(a) ? "  ·  " + Lang.t("30 din se nahi khuli") : ""), 13, R.color.muted, false)));
            r.addView(m, lp(0, WRAP, 1, 14, 0, 0, 0));
            r.setContentDescription(a.name);
            r.setOnClickListener(v -> {
                buzz(v);
                boolean on = !pick.remove(a.pkg);
                if (on) pick.add(a.pkg);
                t.set(on);
                count.run();
            });
            body.addView(r);
        }
        count.run();
        go.setOnClickListener(v -> {
            if (pick.isEmpty()) return;
            buzz(v);
            Kids.ask(this, () -> { line.clear(); for (App a : have) if (pick.contains(a.pkg)) line.add(a.pkg); next(); });
        });
        body.addView(go, lp(MATCH, WRAP, 0, 20, 14, 20, 0));
        body.addView(text("App hatane se us app ka data bhi hat jaata hai. Har app par Android ek baar poochega.", 13, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 10, 20, 0));
    }
}
