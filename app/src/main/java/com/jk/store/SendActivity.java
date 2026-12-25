package com.jk.store;

import android.content.ClipData;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Bina internet app bhejne ke teen kadam. */
public final class SendActivity extends PageActivity {
    private boolean one, two; // kaunsa kadam ho gaya

    @Override String title() { return "Bina internet bhejo"; }

    @Override protected void onCreate(Bundle b) {
        if (b != null) { one = b.getBoolean("one"); two = b.getBoolean("two"); }
        super.onCreate(b);
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putBoolean("one", one); b.putBoolean("two", two); }

    /** Install poora hote hi "bhejo" button aa jaaye. */
    @Override void stateChanged() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a != null && had != (a.installed(this) >= 0) && Installer.state(a.pkg) == Installer.IDLE) body.postDelayed(() -> { if (!isDestroyed()) render(); }, 1400);
    }

    private boolean had;

    @Override void render() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        body.removeAllViews();
        clearButtons();
        boolean self = a == null || a.pkg.equals(getPackageName());
        TextView top = text(self ? "JK Store ki file seedhi dost ke phone me jaati hai." : Lang.f("%s seedhi dost ke phone me jaati hai.", a.name), 15, R.color.muted, false);
        body.addView(top, lp(MATCH, WRAP, 0, 20, 8, 20, 16));

        LinearLayout s = step(1, one, "Pehle JK Store bhejo", "Dost ke phone me JK Store pehle se hai to ye kadam chhodo.");
        TextView b = button("JK Store bhejo", !one && self);
        b.setOnClickListener(v -> { buzz(v); one = true; send(ApkProvider.uri(this), "JK Store"); });
        s.addView(b, lp(MATCH, WRAP, 0, 0, 12, 0, 0));

        int n = 2;
        if (!self) {
            had = a.installed(this) >= 0;
            s = step(n++, two, Lang.f("%s bhejo", a.name), had ? "Quick Share ya Bluetooth chuno. Dost ko paas me rakho." : "Ye app pehle tumhare phone me honi chahiye. Pehle install karo.");
            if (had) {
                b = button("App bhejo", true);
                b.setOnClickListener(v -> { buzz(v); two = true; Diary.note("SHARE", a.pkg + " file"); Ledger.points(this, 5); send(ApkProvider.app(this, a), a.name); });
                s.addView(b, lp(MATCH, WRAP, 0, 0, 12, 0, 0));
            } else s.addView(actionButton(a, true), lp(MATCH, dp(48), 0, 0, 12, 0, 0));
        }
        step(n, false, self ? "Dost file khole" : "Dost file JK Store se khole", self ? "File dabaye, Install kare, phir JK Store khole."
                : "File dabakar JK Store chune. Na dikhe to JK Store me Settings > Madad > \"Dost se aayi app lagao\". JK Store file jaanch kar install karega.");
    }

    private LinearLayout step(int n, boolean done, String title, String sub) {
        LinearLayout r = row(), m = column();
        r.setGravity(Gravity.TOP);
        r.setBackground(box(R.color.surface, 20));
        r.setPadding(dp(16), dp(16), dp(16), dp(16));
        TextView c = text(done ? "✓" : String.valueOf(n), 16, done ? R.color.on_accent : R.color.accent, true);
        c.setGravity(Gravity.CENTER);
        c.setBackground(circle(col(done ? R.color.accent : R.color.accent_soft)));
        r.addView(c, dp(34), dp(34));
        m.addView(text(title, 17, R.color.ink, true));
        m.addView(text(sub, 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 3, 0, 0));
        r.addView(m, lp(0, WRAP, 1, 14, 3, 0, 0));
        body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 12));
        return m;
    }

    private void send(Uri u, String name) {
        Intent i = new Intent(Intent.ACTION_SEND).setType(ApkProvider.TYPE).putExtra(Intent.EXTRA_STREAM, u).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        i.setClipData(ClipData.newRawUri(name, u));
        startActivity(Intent.createChooser(i, Lang.t("Quick Share ya Bluetooth chuno")).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                .putExtra(Intent.EXTRA_EXCLUDE_COMPONENTS, new android.content.ComponentName[] {new android.content.ComponentName(this, LinkActivity.class)}));
    }
}
