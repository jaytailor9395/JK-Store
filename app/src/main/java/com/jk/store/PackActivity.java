package com.jk.store;

import android.content.ClipboardManager;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.text.InputFilter;
import android.view.Gravity;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Kai apps ek link me: banao aur bhejo, ya dost ka bheja hua kholo aur sab ek saath lagao. */
public final class PackActivity extends PageActivity {
    static final int MAX = 6;
    private final Set<String> pick = new LinkedHashSet<>();
    private String title = "";

    /** Dost ka pack khula hai? */
    private String got() { return getIntent().getStringExtra("ids"); }

    @Override String title() { return got() == null ? "App pack" : "Dost ka pack"; }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        body.setFocusableInTouchMode(true); // keyboard khud na khule, naam likhna zaroori nahi
        Compat.noShade(body);
        if (b != null) { pick.addAll(b.getStringArrayList("pick")); title = b.getString("title", ""); }
    }

    @Override protected void onSaveInstanceState(Bundle b) { super.onSaveInstanceState(b); b.putStringArrayList("pick", new ArrayList<>(pick)); b.putString("title", title); }

    static String clean(String name) { return name == null ? "" : name.replaceAll("[^\\p{L}\\p{M}\\p{N} ._-]", "").trim(); }

    static String link(Set<String> ids, String name) {
        String q = "pack=" + android.text.TextUtils.join(",", ids) + (name.isEmpty() ? "" : "&n=" + Uri.encode(name));
        return Catalog.site.isEmpty() ? "jkstore://app?" + q : Catalog.site + (Catalog.site.contains("?") ? "&" : "?") + q;
    }

    /** Link se "a,b,c|naam"; hamari list jaisa na ho to null. */
    static String read(Uri u) {
        String p = u == null || !u.isHierarchical() ? null : u.getQueryParameter("pack");
        if (p == null) return null;
        Set<String> ids = new LinkedHashSet<>();
        for (String s : p.split(",")) if (App.safe(s) && ids.size() < MAX) ids.add(s);
        String n = clean(u.getQueryParameter("n"));
        return ids.isEmpty() ? null : android.text.TextUtils.join(",", ids) + "|" + (n.length() > 30 ? n.substring(0, 30) : n);
    }

    static void show(BaseActivity a, String packed) {
        String[] x = packed.split("\\|", 2);
        a.startActivity(new Intent(a, PackActivity.class).putExtra("ids", x[0]).putExtra("name", x.length > 1 ? x[1] : ""));
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        if (got() != null) open(); else make();
        body.requestFocus();
    }

    private void open() {
        List<App> l = new ArrayList<>(), left = new ArrayList<>();
        for (String s : got().split(",")) { App a = Catalog.find(s); if (a != null) l.add(a); }
        String n = getIntent().getStringExtra("name");
        TextView t = text(n == null || n.isEmpty() ? "Tumhare liye apps" : n, 26, R.color.ink, true);
        body.addView(t, lp(MATCH, WRAP, 0, 20, 10, 20, 2));
        if (l.isEmpty()) { body.addView(text("Is pack ki koi app abhi store me nahi hai.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 4, 20, 0)); return; }
        long sum = 0;
        for (App a : l) if (a.supported() && (a.installed(this) < 0 || a.hasUpdate(this))) { left.add(a); sum += a.size; }
        body.addView(text(left.isEmpty() ? Lang.t("Sab tumhare phone me hain") : Lang.f("%d app baaki, %s download", left.size(), Shelf.size(sum)), 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 12));
        if (left.size() > 1) {
            TextView all = button("Sab install karo", true);
            all.setOnClickListener(v -> { buzz(v); every(left); });
            body.addView(all, lp(MATCH, WRAP, 0, 20, 0, 20, 8));
        }
        grid(l, a -> a.summary.isEmpty() ? a.category : a.summary);
    }

    private void every(List<App> l) {
        gate(() -> {
            if (!Compat.canInstall(this)) { tapInstall(l.get(0)); return; }
            Runnable go = () -> { for (App a : l) Installer.start(this, a); };
            if (savingData()) askData(go); else go.run();
        });
    }

    private void make() {
        body.addView(text("Apps chuno, ek link se dost ko bhejo. Wo ek baar me sab laga lega.", 15, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 8, 20, 12));
        EditText e = new EditText(this);
        e.setHint(Lang.t("Pack ka naam, jaise: Holiday games"));
        e.setText(title);
        e.setSingleLine(true);
        e.setTextSize(16);
        e.setTextColor(col(R.color.ink));
        e.setHintTextColor(col(R.color.muted));
        e.setBackground(box(R.color.surface, 14));
        e.setPadding(dp(16), 0, dp(16), 0);
        e.setFilters(new InputFilter[] {new InputFilter.LengthFilter(30)});
        e.addTextChangedListener(new android.text.TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(android.text.Editable x) { title = clean(x.toString()); }
        });
        body.addView(e, lp(MATCH, dp(52), 0, 20, 0, 20, 12));
        TextView send = button("", true);
        Runnable count = () -> {
            send.setText(pick.size() < 2 ? Lang.t("Kam se kam 2 apps chuno") : Lang.f("%d apps ka pack bhejo", pick.size()));
            send.setAlpha(pick.size() < 2 ? .5f : 1);
        };
        for (App a : Catalog.apps) {
            if (a.pkg.equals(getPackageName()) || a.pkg.equals("com.jk.store")) continue;
            LinearLayout r = row(), m = column();
            r.setBackground(box(R.color.bg, 0));
            r.setPadding(dp(20), dp(9), dp(20), dp(9));
            Lively.TickBox t = new Lively.TickBox(this, pick.contains(a.pkg));
            r.addView(t, dp(32), dp(32));
            r.addView(icon(a, 48), lp(dp(48), dp(48), 0, 12, 0, 0, 0));
            m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
            m.addView(oneLine(text(a.sizeText(), 13, R.color.muted, false)));
            r.addView(m, lp(0, WRAP, 1, 14, 0, 0, 0));
            r.setContentDescription(a.name);
            r.setOnClickListener(v -> {
                buzz(v);
                boolean on = !pick.remove(a.pkg);
                if (on && pick.size() >= MAX) { Installer.toast(getApplicationContext(), Lang.f("Ek pack me %d tak apps", MAX)); return; }
                if (on) pick.add(a.pkg);
                t.set(on);
                count.run();
            });
            body.addView(r);
        }
        count.run();
        send.setOnClickListener(v -> { if (pick.size() < 2) return; buzz(v); send(); });
        body.addView(send, lp(MATCH, WRAP, 0, 20, 14, 20, 0));
        TextView paste = button("Dost ka message paste karke kholo", false);
        paste.setOnClickListener(v -> { buzz(v); paste(); });
        body.addView(paste, lp(MATCH, WRAP, 0, 20, 10, 20, 0));
    }

    private void send() {
        String link = link(pick, title);
        Cover.sheet(this, c -> {
            TextView t = text(title.isEmpty() ? "App pack" : title, 21, R.color.ink, true), s = text("Dost ko ye QR scan karne do", 14, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            s.setGravity(Gravity.CENTER);
            c.panel.addView(t, lp(MATCH, WRAP, 0, 24, 4, 24, 2));
            c.panel.addView(s, lp(MATCH, WRAP, 0, 24, 0, 24, 14));
            View q = new Lively.Code(this, link);
            round(q, 20);
            c.panel.addView(q, lp(dp(232), dp(232), 0, 0, 0, 0, 14));
            ((LinearLayout.LayoutParams) q.getLayoutParams()).gravity = Gravity.CENTER_HORIZONTAL;
            TextView go = button("Link bhejo", true);
            go.setOnClickListener(v -> {
                buzz(v);
                c.close();
                Ledger.pack(this);
                Diary.note("SHARE", "pack " + pick.size());
                startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, message(link)), Lang.t("Share karo")));
            });
            c.panel.addView(go, lp(MATCH, WRAP, 0, 24, 0, 24, 0));
        });
    }

    /** Link dabta na ho tab bhi dost samajh jaaye. */
    private String message(String link) {
        StringBuilder s = new StringBuilder(title.isEmpty() ? Lang.t("JK Store par ye apps dekho") : title).append("\n");
        for (String p : pick) { App a = Catalog.find(p); if (a != null) s.append("• ").append(a.name).append("\n"); }
        s.append("\n").append(link).append("\n");
        if (Catalog.site.isEmpty()) s.append("\n").append(Lang.t("Link na khule to: message copy karo, JK Store > App pack > paste karo."));
        return s.toString();
    }

    private void paste() {
        android.content.ClipData d = ((ClipboardManager) getSystemService(CLIPBOARD_SERVICE)).getPrimaryClip();
        CharSequence s = d == null || d.getItemCount() == 0 ? null : d.getItemAt(0).coerceToText(this);
        Matcher m = Pattern.compile("(?:jkstore|https)://\\S*[?&]pack=\\S+").matcher(s == null ? "" : s);
        String p = m.find() ? read(Uri.parse(m.group())) : null;
        if (p == null) { Installer.toast(getApplicationContext(), Lang.t("Copy kiye hue message me koi pack nahi mila.")); return; }
        show(this, p);
    }
}
