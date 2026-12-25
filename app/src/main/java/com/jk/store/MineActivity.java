package com.jk.store;

import android.content.Intent;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.text.DateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** My apps ke do page: update history, aur app list ka backup. */
public final class MineActivity extends PageActivity {
    static final String HISTORY = "Update history", BACKUP = "Backup aur restore", LISTS = "Meri list";
    private static final int SAVE = 81, READ = 82;
    private ArrayList<String> found; // backup file se mili apps
    private final Set<String> picked = new HashSet<>();

    @Override String title() {
        String s = getIntent().getStringExtra("page");
        return s == null ? HISTORY : s;
    }

    @Override protected void onCreate(Bundle b) {
        if (b != null) {
            found = b.getStringArrayList("found");
            if (b.getStringArrayList("picked") != null) picked.addAll(b.getStringArrayList("picked"));
        }
        super.onCreate(b);
    }

    @Override protected void onSaveInstanceState(Bundle b) {
        super.onSaveInstanceState(b);
        b.putStringArrayList("found", found);
        b.putStringArrayList("picked", new ArrayList<>(picked));
    }

    @Override void render() {
        body.removeAllViews();
        clearButtons();
        if (title().equals(LISTS)) Lists.show(this); else if (title().equals(BACKUP)) backup(); else history();
    }

    private void history() {
        List<Shelf.Entry> all = Shelf.log(this);
        if (all.isEmpty()) {
            TextView t = text("Abhi kuch nahi. JK Store se install ya update karoge to yahan dikhega.", 16, R.color.muted, false);
            t.setGravity(Gravity.CENTER);
            body.addView(t, lp(MATCH, WRAP, 0, 32, 96, 32, 0));
            return;
        }
        DateFormat f = DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT);
        for (int i = 0; i < all.size(); i++) {
            Shelf.Entry e = all.get(i);
            LinearLayout r = row(), m = column();
            r.setGravity(Gravity.TOP);
            r.addView(new Lively.Rail(this, i == 0, i == all.size() - 1), dp(28), MATCH);
            m.addView(text(e.name, 17, R.color.ink, true));
            if (e.from.isEmpty()) m.addView(text(Lang.f("Version %s install hui", e.to), 14, R.color.muted, false));
            else m.addView(new Lively.VersionFlow(this, e.from, e.to, true), lp(WRAP, WRAP, 0, 0, 4, 0, 4));
            m.addView(text(f.format(new Date(e.time)), 13, R.color.muted, false));
            r.addView(m, lp(0, WRAP, 1, 12, 0, 0, 22));
            App a = Catalog.find(e.pkg);
            if (a != null) {
                View ic = icon(a, 44);
                r.addView(ic, dp(44), dp(44));
                r.setOnClickListener(v -> openDetail(a, r, ic));
            }
            body.addView(r, lp(MATCH, WRAP, 0, 20, i == 0 ? 8 : 0, 20, 0));
        }
    }

    private void backup() {
        int have = 0;
        for (App a : Catalog.apps) if (a.installed(this) >= 0 && !a.pkg.equals(getPackageName())) have++;
        LinearLayout c = card();
        c.addView(text("Backup banao", 18, R.color.ink, true));
        c.addView(text(Lang.f(have == 1 ? "Tumhari %d app ki list ek chhoti file me save hogi. Drive ya WhatsApp par rakh lo." : "Tumhari %d apps ki list ek chhoti file me save hogi. Drive ya WhatsApp par rakh lo.", have), 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 4, 0, 14));
        TextView go = button("File save karo", true);
        go.setOnClickListener(v -> {
            buzz(v);
            open(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("application/json").putExtra(Intent.EXTRA_TITLE, "JK-Store-backup.json"), SAVE);
        });
        c.addView(go, MATCH, WRAP);

        c = card();
        c.addView(text("Naye phone me wapas laao", 18, R.color.ink, true));
        c.addView(text("Backup file chuno, phir ek tap me saari apps install.", 14, R.color.muted, false), lp(MATCH, WRAP, 0, 0, 4, 0, 14));
        TextView pick = button("Backup file chuno", false);
        pick.setOnClickListener(v -> { buzz(v); open(new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*"), READ); });
        c.addView(pick, MATCH, WRAP);
        if (found == null) return;

        List<App> need = new ArrayList<>();
        int gone = 0, here = 0;
        for (String p : found) {
            App a = Catalog.find(p);
            if (a == null || !a.supported()) gone++; else if (a.installed(this) >= 0) here++; else need.add(a);
        }
        heading("Backup me mili apps");
        if (here > 0) note(Lang.f("%d pehle se install hain", here));
        if (gone > 0) note(Lang.f("%d ab store me nahi hain", gone));
        if (need.isEmpty()) return;
        TextView all = button("", true);
        Map<String, Lively.TickBox> ticks = new HashMap<>();
        Runnable count = () -> { all.setText(Lang.f(picked.size() == 1 ? "%d app install karo" : "%d apps install karo", picked.size())); all.setAlpha(picked.isEmpty() ? .5f : 1); };
        for (App a : need) {
            LinearLayout r = row();
            r.setBackground(box(R.color.surface, 18));
            r.setPadding(dp(14), dp(12), dp(14), dp(12));
            Lively.TickBox t = new Lively.TickBox(this, picked.contains(a.pkg));
            ticks.put(a.pkg, t);
            r.addView(t, lp(dp(32), dp(32), 0, 0, 0, 8, 0));
            r.addView(icon(a, 44), dp(44), dp(44));
            LinearLayout m = column();
            m.addView(oneLine(text(a.name, 16, R.color.ink, true)));
            m.addView(oneLine(text(a.sizeText(), 13, R.color.muted, false)));
            r.addView(m, lp(0, WRAP, 1, 12, 0, 8, 0));
            r.addView(actionButton(a, false));
            r.setOnClickListener(v -> {
                buzz(v);
                boolean on = !picked.remove(a.pkg);
                if (on) picked.add(a.pkg);
                t.set(on);
                count.run();
            });
            body.addView(r, lp(MATCH, WRAP, 0, 20, 0, 20, 10));
        }
        count.run();
        all.setOnClickListener(v -> {
            if (picked.isEmpty()) return;
            buzz(v);
            List<App> which = new ArrayList<>();
            for (App a : need) if (picked.contains(a.pkg)) which.add(a);
            if (!Compat.canInstall(this)) { tapInstall(which.get(0)); return; }
            Runnable run = () -> gate(() -> { for (App a : which) Installer.start(this, a); });
            if (savingData()) askData(run); else run.run();
        });
        body.addView(all, lp(MATCH, WRAP, 0, 20, 6, 20, 0));
    }

    private void note(String s) { body.addView(text(s, 14, R.color.muted, false), lp(MATCH, WRAP, 0, 20, 0, 20, 10)); }

    private LinearLayout card() {
        LinearLayout c = column();
        c.setBackground(box(R.color.surface, 22));
        c.setPadding(dp(18), dp(18), dp(18), dp(18));
        body.addView(c, lp(MATCH, WRAP, 0, 20, 8, 20, 6));
        return c;
    }

    private void say(String s) { Installer.toast(getApplicationContext(), Lang.t(s)); }

    private void open(Intent i, int code) {
        try {
            startActivityForResult(i, code);
        } catch (android.content.ActivityNotFoundException e) {
            say("Is phone me file chunne wali app nahi hai.");
        }
    }

    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        if (result != RESULT_OK || data == null || data.getData() == null) return;
        try {
            if (request == SAVE) {
                try (java.io.OutputStream out = getContentResolver().openOutputStream(data.getData())) { out.write(Shelf.backup(this).getBytes("UTF-8")); }
                say("Backup save ho gaya");
                Diary.note("BACKUP", "banaya");
            } else if (request == READ) {
                try (java.io.InputStream in = getContentResolver().openInputStream(data.getData())) {
                    byte[] b = new byte[262144];
                    int n = 0;
                    for (int k; n < b.length && (k = in.read(b, n, b.length - n)) > 0; ) n += k;
                    found = new ArrayList<>(Shelf.restore(this, new String(b, 0, n, "UTF-8")));
                }
                picked.clear();
                for (String p : found) { App a = Catalog.find(p); if (a != null && a.supported() && a.installed(this) < 0) picked.add(p); }
                Diary.note("BACKUP", found.size() + " apps ki file kholi");
                render();
            }
        } catch (Exception e) {
            Diary.fail("backup", e);
            say(request == READ ? "Ye JK Store ka backup nahi hai." : "Save nahi ho paya. Dobara try karo.");
        }
    }
}
