package com.jk.store;

import android.view.Gravity;
import android.view.View;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;
import java.util.Set;

/** Chalte, ruke aur line me lage download; kram badlo, roko, hatao. Aur raat ke liye rakhe hue. */
public final class DownloadsActivity extends PageActivity {
    private String shape = ""; // kaun kis haal me: badle tabhi list dobara banti hai

    @Override String title() { return "Downloads"; }

    private static int kind(int s) { return s >= 0 && s <= 100 ? 0 : s; }

    private String shape() {
        StringBuilder b = new StringBuilder();
        for (Installer.Job j : Installer.jobs()) b.append(j.app.pkg).append(kind(Installer.state(j.app.pkg))).append(' ');
        return b.toString();
    }

    @Override void stateChanged() { if (!shape.equals(shape())) render(); }

    @Override void render() {
        shape = shape();
        body.removeAllViews();
        clearButtons();
        List<Installer.Job> all = Installer.jobs();
        Set<String> night = UpdateJob.night(this);
        if (all.isEmpty() && night.isEmpty()) {
            TextView t = text("Abhi koi download nahi chal raha.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 96, 32, 0));
            return;
        }
        for (int i = 0; i < all.size(); i++) body.addView(card(all.get(i), i, all.size()), lp(MATCH, WRAP, 0, 20, i == 0 ? 8 : 0, 20, 12));
        if (night.isEmpty()) return;
        heading("Aaj raat 1 baje ke baad");
        for (String p : night) {
            App a = Catalog.find(p);
            if (a == null) continue;
            LinearLayout r = row();
            r.setBackground(box(R.color.surface, 20));
            r.setPadding(dp(14), dp(12), dp(6), dp(12));
            r.addView(icon(a, 44), dp(44), dp(44));
            LinearLayout m = column();
            m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
            m.addView(text(a.sizeText(), 13, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 12, 0, 8, 0));
            r.addView(tool(R.drawable.ic_close, "Hatao", v -> { UpdateJob.flipNight(this, p); render(); }), dp(48), dp(48));
            body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
    }

    private View card(Installer.Job j, int i, int n) {
        App a = j.app;
        int s = kind(Installer.state(a.pkg));
        LinearLayout c = column(), top = row();
        c.setBackground(box(R.color.surface, 20));
        c.setPadding(dp(14), dp(14), dp(14), dp(12));
        top.addView(icon(a, 48), dp(48), dp(48));
        LinearLayout m = column();
        m.addView(oneLine(text(a.name, 17, R.color.ink, true)));
        if (s == Installer.INSTALLING) m.addView(text("Installing…", 13, R.color.muted, false)); else m.addView(progressLine(a));
        top.addView(m, lp(0, WRAP, 1, 12, 0, 8, 0));
        if (s != Installer.INSTALLING) {
            top.addView(actionButton(a, false), dp(56), WRAP);
        }
        c.addView(top);
        Lively.Share bar = new Lively.Share(this, new long[] {j.percent(), 100 - j.percent()}, new int[] {col(R.color.accent), col(R.color.line)});
        c.addView(bar, lp(MATCH, dp(6), 0, 0, 12, 0, 4));
        live(() -> bar.set(new long[] {j.percent(), 100 - j.percent()}));
        if (s == Installer.INSTALLING) return c;
        LinearLayout low = row();
        if (n > 1 && s != 0) {
            if (i > 0) low.addView(tool(0, "↑", v -> { buzz(v); Installer.move(a.pkg, -1); render(); }), dp(48), dp(44));
            if (i < n - 1) low.addView(tool(0, "↓", v -> { buzz(v); Installer.move(a.pkg, 1); render(); }), dp(48), dp(44));
        }
        low.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 1));
        TextView x = text("Download hatao", 14, R.color.accent, true);
        x.setGravity(Gravity.CENTER);
        x.setMinHeight(dp(44));
        x.setPadding(dp(10), 0, dp(6), 0);
        x.setOnClickListener(v -> { buzz(v); Installer.cancel(this, a); });
        low.addView(x);
        c.addView(low);
        return c;
    }

    private View tool(int icon, String name, View.OnClickListener go) {
        View v;
        if (icon == 0) {
            TextView t = text(name, 20, R.color.accent, true);
            t.setGravity(Gravity.CENTER);
            t.setContentDescription(Lang.t(name.equals("↑") ? "Upar karo" : "Neeche karo"));
            v = t;
        } else {
            ImageView i = new ImageView(this);
            i.setImageResource(icon);
            i.setImageTintList(android.content.res.ColorStateList.valueOf(col(R.color.muted)));
            i.setPadding(dp(13), dp(13), dp(13), dp(13));
            i.setContentDescription(Lang.t(name));
            v = i;
        }
        v.setOnClickListener(go);
        return v;
    }
}
