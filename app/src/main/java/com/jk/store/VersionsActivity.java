package com.jk.store;

import android.app.AlertDialog;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Ek app ke saare version. Har version ek chhoti patti; dabao to kya badla wo khulta hai. */
public final class VersionsActivity extends PageActivity {
    private App back;       // purana version jo uninstall ke baad lagega
    private long shown = -2; // abhi jis version par "Phone me yahi hai" likha hai
    private int open;       // khuli hui patti, -1 = koi nahi

    @Override String title() { return "Version history"; }

    @Override protected void onCreate(Bundle b) {
        open = b == null ? 0 : b.getInt("open");
        super.onCreate(b);
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putInt("open", open); }

    @Override void render() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null) { finish(); return; }
        clearButtons();
        body.removeAllViews();
        LinearLayout top = row();
        top.addView(icon(a, 52), dp(52), dp(52));
        LinearLayout t = column();
        t.addView(oneLine(text(a.name, 18, R.color.ink, true)));
        t.addView(text(Lang.f("%d version", a.history.size()), 14, R.color.muted, false));
        top.addView(t, lp(0, WRAP, 1, 14, 0, 0, 0));
        body.addView(top, lp(MATCH, WRAP, 0, 20, 8, 20, 16));
        long have = shown = a.installed(this);
        int n = a.history.size();
        for (int i = 0; i < n; i++) body.addView(line(a, i, n, have), lp(MATCH, WRAP, 0, 12, 0, 20, 0));
    }

    private View line(App a, int i, int n, long have) {
        String[] h = a.history.get(i);
        App old = i < a.older.size() ? a.older.get(i) : null;
        LinearLayout r = row(), c = column(), t = row();
        r.setGravity(Gravity.TOP);
        r.addView(new Lively.Rail(this, i == 0, i == n - 1), dp(28), MATCH);
        c.setBackground(box(R.color.surface, 16));
        c.setPadding(dp(16), dp(4), dp(12), dp(4));
        t.setGravity(Gravity.CENTER_VERTICAL);
        t.setMinimumHeight(dp(48));
        LinearLayout m = column();
        m.addView(text(Lang.f("Version %s", h[0]), 16, R.color.ink, true));
        String day = h[1].length() >= 10 ? h[1].substring(0, 10) : h[1];
        boolean mine = old != null ? old.versionCode == have : i == 0 && a.versionCode == have;
        String sub = mine ? Lang.t("Phone me yahi hai") : i == 0 ? Lang.t("Sabse naya") : "";
        m.addView(text(sub.isEmpty() ? day : day.isEmpty() ? sub : day + "  ·  " + sub, 13, mine ? R.color.accent : R.color.muted, mine));
        t.addView(m, new LinearLayout.LayoutParams(0, WRAP, 1));
        TextView more = text("›", 24, R.color.muted, false);
        more.setRotation(i == open ? -90 : 90);
        t.addView(more, lp(WRAP, WRAP, 0, 8, 0, 8, 0));
        c.addView(t);
        LinearLayout in = column();
        in.setPadding(0, 0, dp(4), dp(10));
        TextView w = text(h[2].isEmpty() ? "Is version ke baare me kuch likha nahi hai." : h[2], 14, R.color.muted, false);
        w.setLineSpacing(0, 1.2f);
        in.addView(w);
        if (old != null && old.versionCode < a.versionCode && old.versionCode != have && old.supported()) {
            TextView use = text("Ye version lagao", 14, R.color.accent, true);
            use.setGravity(Gravity.CENTER_VERTICAL);
            use.setMinHeight(dp(44));
            use.setOnClickListener(v -> { buzz(v); older(a, old); });
            in.addView(use);
        }
        in.setVisibility(i == open ? View.VISIBLE : View.GONE);
        c.addView(in);
        c.setOnClickListener(v -> {
            buzz(v);
            if (Compat.animationsOn()) android.transition.TransitionManager.beginDelayedTransition(body, new android.transition.AutoTransition().setDuration(220));
            open = open == i ? -1 : i;
            render();
        });
        r.addView(c, lp(0, WRAP, 1, 8, 0, 0, 10));
        return r;
    }

    /** Purana version: Android naya hataye bina nahi lagne deta. */
    private void older(App a, App old) {
        boolean newer = a.installed(this) > old.versionCode;
        new AlertDialog.Builder(this).setTitle(Lang.f("Version %s lagao", old.versionName))
                .setMessage(Lang.t(newer ? "Android iske liye pehle abhi wala version hatwata hai. App ke andar ka saara data (login, files, progress) mit jayega. Uske baad purana version apne aap lagega." : "Naya version apne aap nahi lagega. Jab chaho, Update button se wapas naya lagao."))
                .setNegativeButton(Lang.t("Cancel"), null)
                .setPositiveButton(Lang.t(newer ? "Data mitao aur lagao" : "Lagao"), (d, w) -> gate(() -> {
                    prefs().edit().putLong("old_" + a.pkg, a.versionCode).remove("skip_" + a.pkg).apply();
                    Diary.note("UPDATE", a.pkg + " purana version " + old.versionName);
                    if (!newer) { Installer.start(this, old); return; }
                    // Pehle purani file poori aur jaanchi hui phone me; tabhi abhi wali app hatao
                    Installer.toast(getApplicationContext(), Lang.t("Pehle purana version la raha hoon…"));
                    android.content.Context c = getApplicationContext();
                    new Thread(() -> {
                        boolean ok = Installer.runHold(c, old);
                        Catalog.UI.post(() -> {
                            if (!ok) { Installer.toast(c, Lang.f("%s: download nahi ho paya. Internet check karke dobara try karo.", a.name)); prefs().edit().remove("old_" + a.pkg).apply(); return; }
                            if (isDestroyed()) { Notify.kept(c, a, old); return; }
                            back = old;
                            Installer.uninstall(this, a);
                        });
                    }, "older").start();
                })).show();
    }

    private void comeBack(int tries) {
        if (back == null || isDestroyed()) return;
        if (back.installed(this) < 0) {
            App b = back;
            back = null;
            if (Compat.canInstall(this)) Installer.start(this, b); else startActivity(Compat.allowInstallScreen(this));
        } else if (tries > 0) body.postDelayed(() -> comeBack(tries - 1), 600);
        else back = null; // uninstall mana kar diya
    }

    @Override protected void onResume() { super.onResume(); comeBack(10); }

    /** Version lagte hi "Phone me yahi hai" sahi patti par aaye. */
    @Override void stateChanged() {
        App a = Catalog.find(getIntent().getStringExtra("pkg"));
        if (a == null || Installer.state(a.pkg) != Installer.IDLE || a.installed(this) == shown) return;
        body.postDelayed(() -> { if (!isDestroyed() && cover == null) render(); }, 500);
    }
}
