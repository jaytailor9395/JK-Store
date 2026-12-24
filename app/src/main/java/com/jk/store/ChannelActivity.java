package com.jk.store;

import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.List;

/** JK Channel: JK ke saare message ek jagah. Reaction aur poll Firebase judne par chalu honge. */
public final class ChannelActivity extends PageActivity {
    @Override String title() { return "JK Channel"; }

    @Override protected void onCreate(android.os.Bundle b) {
        super.onCreate(b);
        View i = bubble(R.drawable.ic_channel, 0, 40);
        head.addView(i, 1, lp(dp(40), dp(40), 0, 4, 0, 4, 0));
        scroll.canPull = true;
        scroll.refresh = () -> Catalog.refresh(this, ok -> { if (!isDestroyed()) { scroll.done(); render(); } });
    }

    @Override void render() {
        body.removeAllViews();
        Notify.clear(this, "cast");
        List<Cast> all = Cast.channel(this);
        Cast.read(this);
        body.addView(text("JK ki taraf se khabar, seedha tumhare phone me.", 14, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 12));
        for (Cast x : all) {
            LinearLayout c = column();
            c.setBackground(box(R.color.surface, 24));
            c.setPadding(dp(14), dp(14), dp(14), dp(10));
            c.addView(CastView.inside(this, x, false, null));
            LinearLayout low = row();
            for (String e : new String[] {"👍", "❤️", "🔥"}) {
                TextView r = text(e, 17, R.color.ink, false);
                r.setGravity(Gravity.CENTER);
                r.setAlpha(.45f);
                r.setContentDescription("Reaction " + e);
                r.setOnClickListener(v -> soon());
                low.addView(r, dp(44), dp(44));
            }
            TextView when = text(Clock.text(x.from), 12, R.color.muted, false);
            when.setGravity(Gravity.END);
            low.addView(when, new LinearLayout.LayoutParams(0, WRAP, 1));
            c.addView(low, lp(MATCH, WRAP, 0, 0, 6, 0, 0));
            body.addView(c, lp(MATCH, WRAP, 0, 20, 0, 20, 12));
        }
        if (all.isEmpty()) {
            TextView t = text("Abhi koi message nahi. Naya aate hi yahan dikhega.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 48, 32, 48));
        }
        LinearLayout p = row();
        p.setBackground(box(R.color.surface, 20));
        p.setPadding(dp(16), dp(14), dp(16), dp(14));
        LinearLayout m = column();
        m.addView(text("Poll aur reaction", 16, R.color.ink, true));
        m.addView(text("Agli app kaunsi bane, tum vote karoge", 13, R.color.muted, false));
        p.addView(m, lp(0, WRAP, 1, 0, 0, 10, 0));
        p.addView(text("Coming soon", 13, R.color.muted, true));
        p.setOnClickListener(v -> soon());
        body.addView(p, lp(MATCH, WRAP, 0, 20, 0, 20, 0));
    }

    private void soon() { Installer.toast(getApplicationContext(), Lang.t("Reaction aur poll jaldi chalu honge")); }
}
