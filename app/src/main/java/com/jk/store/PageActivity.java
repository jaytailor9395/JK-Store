package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

/** Peeche ke teer aur title wala saada page (notifications, profile). */
abstract class PageActivity extends BaseActivity {
    LinearLayout body, head;

    abstract String title();

    @Override LinearLayout sheet() { return body; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout root = column();
        head = row();
        TextView back = text("←", 24, R.color.ink, false);
        back.setGravity(Gravity.CENTER);
        back.setContentDescription(Lang.t("Back"));
        back.setBackground(box(R.color.bg, 24));
        back.setOnClickListener(v -> finish());
        head.addView(back, dp(48), dp(48));
        head.addView(text(title(), 22, R.color.ink, true), lp(0, WRAP, 1, 8, 0, 0, 0));
        root.addView(head, lp(MATCH, WRAP, 0, 8, 8, 12, 4));
        ScrollView sc = new ScrollView(this);
        sc.setClipToPadding(false);
        body = column();
        sc.addView(body);
        root.addView(sc, new LinearLayout.LayoutParams(MATCH, 0, 1));
        setMorph(root, b);
        edgeToEdge(root, () -> {
            int spare = Math.max(0, (getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(720)) / 2);
            root.setPadding(edge[0] + spare, edge[1], edge[2] + spare, 0);
            sc.setPadding(0, 0, 0, edge[3] + dp(16));
        });
    }
}
