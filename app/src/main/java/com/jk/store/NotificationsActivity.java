package com.jk.store;

import android.content.Intent;
import android.os.Bundle;
import android.text.format.DateUtils;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;

public final class NotificationsActivity extends PageActivity {
    private List<History.Item> items;
    private TextView clear;

    @Override String title() { return "Notifications"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        clear = text("Sab hatao", 14, R.color.accent, true);
        clear.setGravity(Gravity.CENTER);
        clear.setPadding(dp(12), 0, dp(12), 0);
        clear.setMinHeight(dp(48));
        clear.setOnClickListener(v -> { History.clear(this); items = null; render(); });
        head.addView(clear);
    }

    @Override void render() {
        if (items == null) items = History.all(this); // khula rehne tak "naya" nishan dikhe
        History.markRead(this);
        body.removeAllViews();
        clear.setVisibility(items.isEmpty() ? View.GONE : View.VISIBLE);
        if (items.isEmpty()) {
            TextView t = text("Abhi kuch naya nahi. Nayi app ya naya version aate hi yahan dikhega.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 96, 32, 0));
            return;
        }
        for (History.Item x : items) {
            App a = Catalog.find(x.pkg);
            LinearLayout r = row();
            r.setPadding(dp(20), dp(12), dp(20), dp(12));
            r.setBackground(box(x.unread ? R.color.surface : R.color.bg, 0));
            if (a != null) r.addView(icon(a, 48), dp(48), dp(48));
            LinearLayout m = column();
            m.addView(text(x.title, 15, R.color.ink, true));
            m.addView(text(x.text, 13, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 2, 0, 0));
            long now = System.currentTimeMillis();
            String when = now - x.time < DateUtils.MINUTE_IN_MILLIS ? Lang.t("Abhi")
                    : DateUtils.getRelativeTimeSpanString(x.time, now, DateUtils.MINUTE_IN_MILLIS).toString();
            m.addView(text(when, 12, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 2, 0, 0));
            r.addView(m, lp(0, WRAP, 1, a == null ? 0 : 14, 0, 0, 0));
            if (a != null) r.setOnClickListener(v -> startActivity(new Intent(this, DetailActivity.class).putExtra("pkg", x.pkg)));
            body.addView(r);
        }
    }
}
