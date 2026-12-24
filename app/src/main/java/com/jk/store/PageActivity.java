package com.jk.store;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Peeche ke teer aur title wala saada page (notifications, profile). */
abstract class PageActivity extends BaseActivity {
    LinearLayout body, head;
    TextView name;
    Pull scroll;

    abstract String title();

    /** Title ke neeche tikne wali patti (jaise filter); zaroorat na ho to null. */
    View belowHead() { return null; }

    @Override LinearLayout sheet() { return body; }
    @Override int roomDp() { return Math.min(720, super.roomDp()); }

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
        head.addView(name = text(title(), 22, R.color.ink, true), lp(0, WRAP, 1, 8, 0, 0, 0));
        root.addView(head, lp(MATCH, WRAP, 0, 8, 8, 12, 4));
        View more = belowHead();
        if (more != null) root.addView(more, lp(MATCH, WRAP, 0, 0, 0, 0, 4));
        Pull sc = scroll = new Pull(this);
        sc.setClipToPadding(false);
        body = column();
        sc.addView(body);
        root.addView(sc, new LinearLayout.LayoutParams(MATCH, 0, 1));
        setMorph(root, b);
        edgeToEdge(root, () -> {
            int spare = Math.max(0, (getResources().getDisplayMetrics().widthPixels - edge[0] - edge[2] - dp(720)) / 2);
            root.setPadding(edge[0], edge[1], edge[2], 0);
            head.setPadding(spare, 0, spare, 0);
            if (more != null) more.setPadding(spare, 0, spare, 0);
            sc.setPadding(spare, 0, spare, edge[3] + dp(16)); // kinaron se bhi scroll aur khisak sake
        });
    }
}
