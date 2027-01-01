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

    private View hero;

    /** Page ke upar apne rang ka bada card, kone me bag. Title isi me; upar khisakne par patti me aa jaata hai. */
    void hero(int icon, String title, String sub, int tone) {
        int n = tone % TINT.length, tint = getColor(TINT[n]), ink = getColor(INK[n]);
        LinearLayout c = row(), m = column();
        c.setBackground(Skin.back(this, tint, ink, 30, 168));
        c.setPadding(dp(20), dp(22), dp(20), dp(22));
        c.setMinimumHeight(dp(128));
        View b = Skin.badge(this, icon, ink, getColor(Skin.ON[n]), 58);
        c.addView(b, dp(58), dp(58));
        TextView t = text(title, 24, R.color.ink, true);
        t.setTextColor(ActionButton.blend(ink, col(R.color.ink), .35f));
        // lamba shabd beech se na toote: jagah kam ho to akshar thode chhote
        float room = Math.min(getResources().getDisplayMetrics().widthPixels, dp(720)) - dp(162), widest = 0;
        for (String w : t.getText().toString().split(" ")) widest = Math.max(widest, t.getPaint().measureText(w));
        if (widest > room) t.setTextSize(android.util.TypedValue.COMPLEX_UNIT_PX, t.getTextSize() * room / widest);
        m.addView(t);
        if (sub != null && !sub.isEmpty()) m.addView(text(sub, 14, R.color.ink, false), lp(MATCH, WRAP, 0, 0, 3, 0, 0));
        c.addView(m, lp(0, WRAP, 1, 16, 0, 12, 0));
        body.addView(c, lp(MATCH, WRAP, 0, 16, 2, 16, 8));
        morphIcon(b);
        if (hero == null) scroll.getViewTreeObserver().addOnScrollChangedListener(this::fade);
        hero = c;
        name.setAlpha(0);
        oneLine(name);
        scroll.post(this::fade);
    }

    private void fade() {
        if (hero == null || hero.getHeight() == 0) return;
        name.setAlpha(Math.max(0, Math.min(1, (scroll.getScrollY() - hero.getHeight() * .45f) / dp(40))));
    }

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
