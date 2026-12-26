package com.jk.store;

import android.widget.HorizontalScrollView;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;

/** Update dabane se pehle: is version me kya badla, photo ke saath. */
final class Fresh {
    static void sheet(BaseActivity a, App app) {
        if (a.cover != null) return;
        List<String> pics = app.news.isEmpty() ? app.shots : app.news;
        Cover.sheet(a, c -> {
            LinearLayout r = a.row(), m = a.column();
            r.addView(a.icon(app, 52), a.dp(52), a.dp(52));
            m.addView(a.oneLine(a.text(app.name, 19, R.color.ink, true)));
            m.addView(new Lively.VersionFlow(a, app.installedName(a), app.versionName, false), BaseActivity.WRAP, BaseActivity.WRAP);
            r.addView(m, a.lp(0, BaseActivity.WRAP, 1, 14, 0, 0, 0));
            c.panel.addView(r, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 4, 24, 14));
            if (!app.before.isEmpty() && !app.after.isEmpty()) {
                c.panel.addView(a.text("Pehle aur baad me", 15, R.color.muted, true), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 0, 24, 8));
                c.panel.addView(new Peek(a, app.before, app.after), a.lp(BaseActivity.MATCH, a.dp(220), 0, 24, 0, 24, 14));
            }
            if (!pics.isEmpty()) {
                HorizontalScrollView hs = new HorizontalScrollView(a);
                hs.setHorizontalScrollBarEnabled(false);
                LinearLayout line = a.row();
                line.setPadding(a.dp(24), 0, a.dp(12), 0);
                for (int i = 0; i < Math.min(6, pics.size()); i++) {
                    ImageView v = new ImageView(a);
                    v.setAdjustViewBounds(true);
                    v.setMinimumWidth(a.dp(90));
                    v.setBackgroundColor(a.col(R.color.surface));
                    v.setContentDescription(Lang.f("Photo %d", i + 1));
                    a.round(v, 14);
                    Images.into(v, pics.get(i), a.dp(400), null);
                    line.addView(v, a.lp(BaseActivity.WRAP, a.dp(190), 0, 0, 0, 10, 0));
                }
                hs.addView(line);
                c.panel.addView(hs, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 0, 0, 0, 14));
            }
            c.panel.addView(a.text(app.whatsNew.isEmpty() ? "Chhote sudhaar" : app.whatsNew.replace("\r", "").trim(), 15, R.color.ink, false), a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 0, 24, 14));
            TextView go = a.button(app.hasUpdate(a) ? "Update karo" : "Theek hai", true);
            go.setOnClickListener(v -> { a.buzz(v); c.close(); if (app.hasUpdate(a)) a.tapInstall(app); });
            c.panel.addView(go, a.lp(BaseActivity.MATCH, BaseActivity.WRAP, 0, 24, 0, 24, 0));
        });
    }

    private Fresh() {}
}
